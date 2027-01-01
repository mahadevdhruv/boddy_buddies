import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'billing.dart';

/// Google Play's billing, behind the [Billing] seam.
///
/// Only `main.dart` creates this, and only on Android. Every screen still
/// talks to [Billing], so widget tests keep their own fake and never open a
/// store sheet.
///
/// The unlock is a non-consumable product: Google Play remembers it for the
/// account, so a new phone can restore it and nothing is ever charged twice.
class PlayBilling implements Billing {
  PlayBilling({this.onUnlocked});

  /// Called the moment the store confirms the unlock, including at start-up
  /// and when a purchase arrives with no screen waiting. `main.dart` wires it
  /// to `Progress.instance.setOwnsFull(true)`, so the app is open even if the
  /// child closes it in the middle of a purchase.
  final Future<void> Function()? onUnlocked;

  final InAppPurchase _store = InAppPurchase.instance;

  /// Prices already fetched from the store, keyed by product id. Google sets
  /// the money in the grown-up's own currency, so it is never guessed here.
  final Map<String, String> _prices = {};

  StreamSubscription<List<PurchaseDetails>>? _updates;

  /// The screen waiting for an answer, if any. One store sheet at a time.
  Completer<PurchaseOutcome>? _waiting;

  bool _started = false;
  bool _available = true;

  /// How long the store sheet may stay open before the card says it is still
  /// waiting. A slow card or a bank check can take a while.
  static const Duration sheetTimeout = Duration(minutes: 5);

  /// How long a quiet restore may take before the card says nothing was found.
  static const Duration restoreTimeout = Duration(seconds: 15);

  /// Subscribes to the store's updates and reports whether this phone can pay.
  ///
  /// The subscription is made as early as possible, because Google Play sends
  /// a purchase that was paid for but never finished on the next start-up.
  Future<bool> _ensureStarted() async {
    if (_started) return _available;
    _started = true;
    try {
      _available = await _store.isAvailable();
    } catch (_) {
      // No Play Store, an old phone or a build without billing: the card
      // explains it gently instead of pretending the purchase failed.
      _available = false;
    }
    if (!_available) return false;
    _updates = _store.purchaseStream.listen(
      _onUpdates,
      onError: (Object _) => _settle(PurchaseOutcome.unavailable),
    );
    return true;
  }

  /// Handles every update the store sends, whether or not a screen is waiting.
  Future<void> _onUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          if (purchase.productID == UnlockProducts.everything) {
            await onUnlocked?.call();
            _settle(
              purchase.status == PurchaseStatus.restored
                  ? PurchaseOutcome.restored
                  : PurchaseOutcome.bought,
            );
          }
        case PurchaseStatus.pending:
          _settle(PurchaseOutcome.pending);
        case PurchaseStatus.error:
          _settle(PurchaseOutcome.unavailable);
        case PurchaseStatus.canceled:
          _settle(PurchaseOutcome.cancelled);
      }
      await _complete(purchase);
    }
  }

  /// Answers the waiting screen once, if there is one.
  void _settle(PurchaseOutcome outcome) {
    final waiter = _waiting;
    _waiting = null;
    if (waiter != null && !waiter.isCompleted) waiter.complete(outcome);
  }

  /// Tells the store the purchase has been delivered.
  ///
  /// Google Play only refunds a purchase it never hears about, so a bought
  /// unlock is acknowledged as soon as it is saved on the phone.
  Future<void> _complete(PurchaseDetails purchase) async {
    // A pending purchase cannot be acknowledged yet; the store sends it again
    // once the payment clears.
    if (purchase.status == PurchaseStatus.pending) return;
    if (!purchase.pendingCompletePurchase) return;
    try {
      await _store.completePurchase(purchase);
    } catch (_) {
      // The store retries on the next start-up and the unlock is already saved.
    }
  }

  /// Asks the store for the product so its localised price and title can be
  /// shown. Returns null when it is unknown or the phone is offline.
  Future<ProductDetails?> _details(String productId) async {
    try {
      final response = await _store.queryProductDetails({productId});
      if (response.error != null) return null;
      for (final details in response.productDetails) {
        if (details.id == productId) {
          _prices[productId] = details.price;
          return details;
        }
      }
    } catch (_) {
      // Offline, or the product is not set up in Play Console yet.
    }
    return null;
  }

  @override
  Future<String?> price(String productId) async {
    if (!await _ensureStarted()) return null;
    final known = _prices[productId];
    if (known != null) return known;
    await _details(productId);
    return _prices[productId];
  }

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    if (!await _ensureStarted()) return PurchaseOutcome.unavailable;
    final details = await _details(productId);
    if (details == null) return PurchaseOutcome.unavailable;
    if (_waiting != null) return PurchaseOutcome.pending;

    final waiter = Completer<PurchaseOutcome>();
    _waiting = waiter;
    final sent = await _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: details),
    );
    if (!sent) {
      if (identical(_waiting, waiter)) _waiting = null;
      return PurchaseOutcome.unavailable;
    }
    return waiter.future.timeout(
      sheetTimeout,
      onTimeout: () {
        if (identical(_waiting, waiter)) _waiting = null;
        return PurchaseOutcome.pending;
      },
    );
  }

  @override
  Future<PurchaseOutcome> restore() async {
    if (!await _ensureStarted()) return PurchaseOutcome.unavailable;
    if (_waiting != null) return PurchaseOutcome.pending;

    final waiter = Completer<PurchaseOutcome>();
    _waiting = waiter;
    try {
      await _store.restorePurchases();
    } catch (_) {
      if (identical(_waiting, waiter)) _waiting = null;
      return PurchaseOutcome.unavailable;
    }
    return waiter.future.timeout(
      restoreTimeout,
      onTimeout: () {
        if (identical(_waiting, waiter)) _waiting = null;
        return PurchaseOutcome.nothingToRestore;
      },
    );
  }

  @override
  Future<bool> sync() async {
    final outcome = await restore();
    return outcome == PurchaseOutcome.bought ||
        outcome == PurchaseOutcome.restored ||
        outcome == PurchaseOutcome.alreadyOpen;
  }

  /// Stops listening to the store. The app lives as long as the process, so
  /// this is only used by tests and by a clean shutdown.
  Future<void> dispose() async {
    await _updates?.cancel();
    _updates = null;
    _started = false;
  }
}
