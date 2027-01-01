/// The one-time unlock, behind a small seam.
///
/// The screens talk to [Billing] only, never to a store package, so widget
/// tests can drop in their own implementation and never touch Google Play.
/// The real Play Billing implementation lives here once the `in_app_purchase`
/// package is approved; until then [Billing.instance] is
/// [UnavailableBilling] and the grown-ups card explains that gently.
library;

/// The products the app sells. A product id must never change once it is live,
/// because Google Play keys purchases on it.
class UnlockProducts {
  const UnlockProducts._();

  /// Every subject, level, game, island, look and printable, for ever.
  static const String everything = 'unlock_all';

  /// One festival or seasonal pack, for a grown-up who does not want the lot.
  static const String seasonalPack = 'seasonal_pack';
}

/// What happened when the grown-up tapped buy or restore.
enum PurchaseOutcome {
  /// The purchase went through.
  bought,

  /// An earlier purchase was found and restored.
  restored,

  /// It was already owned, so nothing was charged.
  alreadyOpen,

  /// The store is still working on it, for example a slow card or a bank
  /// check. Nothing has failed and nothing is charged twice.
  pending,

  /// The restore found no earlier purchase on this Google account.
  nothingToRestore,

  /// The store could not be reached (usually offline).
  unavailable,

  /// The grown-up closed the store sheet.
  cancelled,
}

/// The seam between the app and Google Play's billing.
abstract class Billing {
  /// Replaced by the real implementation when billing is wired up, and by a
  /// fake in tests.
  static Billing instance = const UnavailableBilling();

  /// The price to show, already localised by the store, or null when unknown.
  Future<String?> price(String productId);

  /// Starts a purchase. [onOpen] is called once the purchase is confirmed.
  Future<PurchaseOutcome> buy(String productId);

  /// Asks the store for an earlier purchase on this Google account.
  Future<PurchaseOutcome> restore();

  /// Checks at start-up whether this Google account already owns the unlock,
  /// so a reinstalled phone opens fully without the grown-up doing anything.
  /// It never shows a store sheet and never asks for money.
  Future<bool> sync() async => false;
}

/// The default until Play Billing is added: nothing can be bought, and the
/// screen says so without pretending the purchase failed.
class UnavailableBilling implements Billing {
  const UnavailableBilling();

  @override
  Future<String?> price(String productId) async => null;

  @override
  Future<PurchaseOutcome> buy(String productId) async =>
      PurchaseOutcome.unavailable;

  @override
  Future<PurchaseOutcome> restore() async => PurchaseOutcome.unavailable;

  @override
  Future<bool> sync() async => false;
}
