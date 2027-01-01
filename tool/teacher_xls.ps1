# Builds teacher_questions_for_review.xls in the project folder.
#
#   powershell -ExecutionPolicy Bypass -File tool/teacher_xls.ps1
#
# Step 1 dumps every question to build/teacher_questions.json with a Flutter
# test. Step 2 turns that JSON into one Excel workbook with xlwt. Both steps
# run offline; nothing is uploaded.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
  $env:TEACHER_XLS = '1'
  flutter test test/teacher_xls_dump_test.dart --concurrency=1
  if ($LASTEXITCODE -ne 0) { throw 'The question dump test failed.' }

  python tool/teacher_xls.py
  if ($LASTEXITCODE -ne 0) { throw 'The workbook build failed.' }
}
finally {
  Remove-Item Env:TEACHER_XLS -ErrorAction SilentlyContinue
  Pop-Location
}
