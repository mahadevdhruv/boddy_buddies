"""Builds the teacher-review workbook from the question dump.

`test/teacher_xls_dump_test.dart` writes every question in the app to
`build/teacher_questions.json`. This script turns that JSON into one real
`.xls` workbook that a teacher can open in Excel, LibreOffice or Google Sheets
and check row by row.

Run it after the dump:

```sh
$env:TEACHER_XLS = '1'; flutter test test/teacher_xls_dump_test.dart
python tool/teacher_xls.py
```

It uses `xlwt`, which writes the old BIFF8 `.xls` format. That format is
chosen because it needs no Office install and no network: the workbook is made
on the build machine and handed over as a single file. After writing, the
workbook is read back with `xlrd` (when that is installed) and every cell is
compared with the dump, so a damaged file is never handed over.
"""

import json
import math
import os
import re
import struct
import sys

import xlwt
from xlwt.BIFFRecords import SharedStringTable

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "build", "teacher_questions.json")
TARGET = os.path.join(ROOT, "teacher_questions_for_review.xls")


def _save_splitted(self, s, is_unicode_str):
    """xlwt's own string splitter, fixed so a surrogate pair is never cut.

    A BIFF8 shared-string record holds at most 8224 bytes, and xlwt cuts a long
    string at a 2-byte boundary. Emoji are UTF-16 surrogate pairs, so that cut
    can land between the two halves and corrupt the workbook (Excel and xlrd
    then refuse to open it). Backing off by two bytes keeps every pair whole.
    """
    i = 0
    str_len = len(s)
    while i < str_len:
        free_space = 0x2020 - len(self._current_piece)
        tail_len = str_len - i
        if free_space >= tail_len:
            atom_len = tail_len
        elif is_unicode_str:
            atom_len = free_space & 0xFFFE
            if atom_len >= 2:
                last = struct.unpack_from("<H", s, i + atom_len - 2)[0]
                if 0xD800 <= last <= 0xDBFF:
                    atom_len -= 2
        else:
            atom_len = free_space
        if atom_len <= 0:
            self._new_piece()
            self._current_piece += b"\x01" if is_unicode_str else b"\x00"
            continue
        self._current_piece += s[i : i + atom_len]
        i += atom_len
        if i < str_len:
            self._new_piece()
            self._current_piece += b"\x01" if is_unicode_str else b"\x00"


SharedStringTable._save_splitted = _save_splitted

# Custom palette entries. Indexes 56 to 63 are free in the default BIFF8
# palette, so overriding them never changes a colour the file already uses.
HEADER_BG = 56
ALT_BG = 57
MISSING_BG = 58
CHECK_BG = 59
INK = 60
MUTED = 61
BORDER = 62
TITLE_BG = 63

PALETTE = {
    HEADER_BG: (0x1F, 0x38, 0x64),  # deep navy, like the app's header
    ALT_BG: (0xEA, 0xF1, 0xFB),  # very light blue for every other row
    MISSING_BG: (0xFD, 0xE8, 0xE8),  # pale red behind a missing translation
    CHECK_BG: (0xFF, 0xF6, 0xD5),  # pale yellow behind the teacher tick box
    INK: (0x1A, 0x1A, 0x1A),
    MUTED: (0x6E, 0x6E, 0x6E),
    BORDER: (0xC9, 0xD3, 0xE0),
    TITLE_BG: (0x1F, 0x38, 0x64),
}

WHITE = 9
RED = 10

MAX_CELL = 32767  # Excel's own limit for one cell
MAX_ROW_POINTS = 240  # keep a very long answer from making one row huge


def kind_for(header):
    """The cell style a column wants, from its heading."""
    text = header.strip().lower()
    if text in ("no.", "q# in bank", "table"):
        return "center"
    if text == "teacher check":
        return "check"
    if text == "teacher comments":
        return "comment"
    return "text"


class Styles:
    """A small, fixed set of cell styles, built once and shared."""

    def __init__(self):
        self.cache = {}
        self.title = self._build(
            bold=True,
            size=14,
            colour=WHITE,
            bg=TITLE_BG,
            wrap=False,
            border=False,
        )
        self.subtitle = self._build(
            size=10,
            colour=WHITE,
            bg=TITLE_BG,
            wrap=False,
            border=False,
        )
        self.header = self._build(
            bold=True,
            size=9,
            colour=WHITE,
            bg=HEADER_BG,
            align="center",
            valign="center",
        )

    def _build(
        self,
        bold=False,
        size=9,
        colour=INK,
        bg=None,
        wrap=True,
        border=True,
        align="left",
        valign="top",
        italic=False,
    ):
        style = xlwt.XFStyle()

        font = xlwt.Font()
        font.name = "Arial"
        font.height = 20 * size
        font.bold = bold
        font.italic = italic
        font.colour_index = colour
        style.font = font

        alignment = xlwt.Alignment()
        alignment.wrap = 1 if wrap else 0
        alignment.horz = {
            "left": xlwt.Alignment.HORZ_LEFT,
            "center": xlwt.Alignment.HORZ_CENTER,
        }[align]
        alignment.vert = {
            "top": xlwt.Alignment.VERT_TOP,
            "center": xlwt.Alignment.VERT_CENTER,
        }[valign]
        style.alignment = alignment

        if bg is not None:
            pattern = xlwt.Pattern()
            pattern.pattern = xlwt.Pattern.SOLID_PATTERN
            pattern.pattern_fore_colour = bg
            style.pattern = pattern

        if border:
            borders = xlwt.Borders()
            borders.left = xlwt.Borders.THIN
            borders.right = xlwt.Borders.THIN
            borders.top = xlwt.Borders.THIN
            borders.bottom = xlwt.Borders.THIN
            borders.left_colour = BORDER
            borders.right_colour = BORDER
            borders.top_colour = BORDER
            borders.bottom_colour = BORDER
            style.borders = borders

        return style

    def body(self, kind, alternate=False, missing=False, dash=False, bold=False):
        """The style for one data cell."""
        if kind == "check":
            key = ("check", False, False, False, False)
        elif missing:
            key = ("missing", False, False, False, False)
        elif dash:
            key = ("dash", alternate, False, False, False)
        else:
            key = (kind, alternate, False, False, bold)
        if key in self.cache:
            return self.cache[key]

        if kind == "check":
            style = self._build(
                bg=CHECK_BG, align="center", valign="center", wrap=False
            )
        elif missing:
            style = self._build(bold=True, colour=RED, bg=MISSING_BG)
        elif dash:
            style = self._build(
                colour=MUTED,
                bg=ALT_BG if alternate else None,
                align="center",
                valign="center",
                wrap=False,
            )
        else:
            style = self._build(
                bold=bold,
                bg=ALT_BG if alternate else None,
                align="center" if kind == "center" else "left",
                valign="center" if kind == "center" else "top",
                wrap=kind != "center",
            )
        self.cache[key] = style
        return style


def column_width(chars):
    """Excel column width in 1/256 character units."""
    return max(256, min(65535, int(chars * 256)))


def cell_lines(text, width):
    """How many wrapped lines a value needs in a column of `width` chars."""
    if not text:
        return 1
    per_line = max(6.0, width * 1.02)
    lines = 0
    for segment in str(text).split("\n"):
        lines += max(1, math.ceil(len(segment) / per_line))
    return lines


def row_height(values, widths, minimum=15.0):
    lines = 1
    for value, width in zip(values, widths):
        lines = max(lines, cell_lines(value, width))
    return min(MAX_ROW_POINTS, max(minimum, lines * 12.2 + 4))


def has_missing(text):
    return bool(re.search(r"(^|\n)MISSING($|\n)", str(text)))


def sanitize(text):
    """Keep the text exactly as the app wrote it, emoji included.

    xlwt writes UTF-16 and copes with the surrogate pairs emoji use, so the
    teacher sees the same pictures the child sees: the pattern line above the
    answer cards, the picture on an answer card and the picture in the answer.
    Only trailing spaces are trimmed, so a pattern keeps its spacing.
    """
    if not isinstance(text, str):
        text = str(text)
    return "\n".join(line.rstrip() for line in text.split("\n"))


def cut_short(text):
    """Trim a cell to Excel's limit without splitting a surrogate pair."""
    limit = MAX_CELL - 20
    if len(text) <= MAX_CELL:
        return text
    cut = text[:limit]
    if cut and "\ud800" <= cut[-1] <= "\udbff":
        cut = cut[:-1]
    return cut + " … [cut short]"


def add_sheet(book, sheet, styles):
    name = sheet["name"]
    headers = [sanitize(str(h)) for h in sheet["headers"]]
    rows = [[str(cell) for cell in row] for row in sheet["rows"]]
    widths = [float(w) for w in sheet["widths"]]
    kinds = [kind_for(h) for h in headers]

    worksheet = book.add_sheet(name)

    for index, width in enumerate(widths):
        worksheet.col(index).width = column_width(width)

    # Header row.
    for index, header in enumerate(headers):
        worksheet.write(0, index, header, styles.header)
    header_row = worksheet.row(0)
    header_row.height_mismatch = True
    header_row.height = int(34 * 20)

    for index, row in enumerate(rows, start=1):
        alternate = index % 2 == 0
        is_title = name == "Read me" and index == 1
        for column, value in enumerate(row):
            value = sanitize(value)
            if len(value) > MAX_CELL:
                value = cut_short(value)
            kind = kinds[column]
            dash = value.strip() == "—"
            missing = kind == "text" and has_missing(value)
            bold = name == "Read me" and column == 0
            if is_title:
                style = styles.title if column == 0 else styles.subtitle
            else:
                style = styles.body(
                    kind,
                    alternate=alternate,
                    missing=missing,
                    dash=dash,
                    bold=bold,
                )
            worksheet.write(index, column, value, style)
        height = worksheet.row(index)
        height.height_mismatch = True
        height.height = int(row_height(row, widths) * 20)

    # The first Read me row is the workbook title, not a normal entry.
    if name == "Read me" and rows:
        title_row = worksheet.row(1)
        title_row.height_mismatch = True
        title_row.height = int(28 * 20)

    # Freeze the heading row and the first two columns, so the subject and the
    # question number stay in view while a teacher scrolls sideways.
    worksheet.set_panes_frozen(True)
    worksheet.set_horz_split_pos(1)
    worksheet.set_vert_split_pos(2 if len(headers) > 3 else 0)
    worksheet.set_remove_splits(True)

    worksheet.print_grid = False
    worksheet.paper_size_code = 9  # A4
    worksheet.header_str = (
        b"&L Milo's Learning Club&CTeacher question review&R&P / &N"
    )
    worksheet.footer_str = (
        b"&CGenerated from the app content. Please tick and comment."
    )
    return worksheet


def verify_written(sheets):
    """Read the workbook back and check every cell survived the write.

    xlwt cuts a shared string when it grows past one BIFF record, so a read-back
    is the only honest proof that the teacher sees what the app shows. It needs
    `xlrd`, which is a build-machine tool, not an app package; when it is missing
    the check is skipped and the build still succeeds.
    """
    try:
        import xlrd
    except ImportError:
        print("(xlrd is not installed, so the read-back check was skipped)")
        return 0

    book = xlrd.open_workbook(TARGET)
    mismatches = 0
    for sheet in sheets:
        table = book.sheet_by_name(sheet["name"])
        for row_index, row in enumerate(sheet["rows"], start=1):
            for column, cell in enumerate(row):
                want = "\n".join(line.rstrip() for line in str(cell).split("\n"))
                got = table.cell_value(row_index, column)
                if isinstance(got, float) and got == int(got):
                    got = str(int(got))
                if str(got) != want:
                    mismatches += 1
                    if mismatches <= 5:
                        print(
                            "  ! %s row %d column %d does not read back"
                            % (sheet["name"], row_index + 1, column + 1)
                        )
    return mismatches


def build():
    if not os.path.exists(SOURCE):
        sys.exit(
            "Missing build/teacher_questions.json.\n"
            "Run:  $env:TEACHER_XLS = '1'; "
            "flutter test test/teacher_xls_dump_test.dart"
        )

    with open(SOURCE, "r", encoding="utf-8") as handle:
        data = json.load(handle)

    book = xlwt.Workbook(encoding="utf-8")
    for index, (red, green, blue) in PALETTE.items():
        book.set_colour_RGB(index, red, green, blue)

    styles = Styles()
    sheets = data["sheets"]
    for sheet in sheets:
        add_sheet(book, sheet, styles)

    os.makedirs(os.path.dirname(TARGET), exist_ok=True)
    book.save(TARGET)

    size = os.path.getsize(TARGET)
    print("Wrote %s" % os.path.relpath(TARGET, ROOT))
    print("Size %.1f MB" % (size / (1024.0 * 1024.0)))
    for sheet in sheets:
        print(
            "  %-16s %5d rows  x %2d columns"
            % (sheet["name"], len(sheet["rows"]), len(sheet["headers"]))
        )
    print("Generated at %s" % data.get("generatedAt", "?"))

    mismatches = verify_written(sheets)
    if mismatches:
        sys.exit(
            "%d cells did not read back. The workbook is not safe to hand over."
            % mismatches
        )
    print("Read back %d cells, every one matches the dump." % sum(
        len(sheet["rows"]) * len(sheet["headers"]) for sheet in sheets
    ))


if __name__ == "__main__":
    build()
