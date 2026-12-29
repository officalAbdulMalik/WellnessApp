import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

/// A plan shown on the paywall.
class Plan {
  const Plan({required this.id, required this.title, required this.price, required this.period, this.note});

  final String id;
  final String title;
  final String price;
  final String period;
  final String? note;
}

enum PurchaseResult { unlocked, failed, cancelled, nothingToRestore }

/// Buying and restoring the subscription that unlocks every session.
abstract class PurchaseService {
  /// Plans to show. Prices come from the store when it answers.
  Future<List<Plan>> plans();

  Future<PurchaseResult> buy(String planId);

  Future<PurchaseResult> restore();
}

const yearlyId = 'tarn_plus_yearly';
const monthlyId = 'tarn_plus_monthly';

/// Shown until the store returns real prices. Replace with your prices.
const placeholderPlans = [
  Plan(id: yearlyId, title: 'Yearly', price: '[YEARLY PRICE]', period: 'per year', note: '7 days free'),
  Plan(id: monthlyId, title: 'Monthly', price: '[MONTHLY PRICE]', period: 'per month'),
];

/// App Store and Google Play purchases.
///
/// The products [yearlyId] and [monthlyId] must exist in App Store Connect and
/// Google Play Console. This checks purchases on the device only; add server
/// receipt checks before launch.
class StorePurchases implements PurchaseService {
  StorePurchases() {
    _sub = _iap.purchaseStream.listen(_onPurchases, onError: (Object _) => _finish(PurchaseResult.failed));
  }

  final InAppPurchase _iap = InAppPurchase.instance;
  late final StreamSubscription<List<PurchaseDetails>> _sub;
  final Map<String, ProductDetails> _products = {};
  Completer<PurchaseResult>? _pending;

  void dispose() => _sub.cancel();

  @override
  Future<List<Plan>> plans() async {
    try {
      if (!await _iap.isAvailable()) return placeholderPlans;
      final answer = await _iap.queryProductDetails({yearlyId, monthlyId});
      for (final p in answer.productDetails) {
        _products[p.id] = p;
      }
      return [
        for (final plan in placeholderPlans)
          if (_products[plan.id] case final p?)
            Plan(id: plan.id, title: plan.title, price: p.price, period: plan.period, note: plan.note)
          else
            plan,
      ];
    } on Object {
      return placeholderPlans;
    }
  }

  @override
  Future<PurchaseResult> buy(String planId) async {
    final product = _products[planId];
    if (product == null) return PurchaseResult.failed;
    final pending = _pending = Completer<PurchaseResult>();
    try {
      final started = await _iap.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
      if (!started) _finish(PurchaseResult.failed);
    } on Object {
      _finish(PurchaseResult.failed);
    }
    return pending.future;
  }

  @override
  Future<PurchaseResult> restore() async {
    final pending = _pending = Completer<PurchaseResult>();
    try {
      if (!await _iap.isAvailable()) return PurchaseResult.failed;
      await _iap.restorePurchases();
    } on Object {
      _finish(PurchaseResult.failed);
    }
    // The store sends nothing at all when there is nothing to restore.
    return pending.future.timeout(const Duration(seconds: 8), onTimeout: () => PurchaseResult.nothingToRestore);
  }

  void _finish(PurchaseResult result) {
    final pending = _pending;
    if (pending != null && !pending.isCompleted) pending.complete(result);
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          if (p.productID == yearlyId || p.productID == monthlyId) _finish(PurchaseResult.unlocked);
        case PurchaseStatus.error:
          _finish(PurchaseResult.failed);
        case PurchaseStatus.canceled:
          _finish(PurchaseResult.cancelled);
        case PurchaseStatus.pending:
          break;
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
    }
  }
}

/// Used in tests, and when no store is available (for example on the web).
class FakePurchases implements PurchaseService {
  FakePurchases({this.buyResult = PurchaseResult.failed, this.restoreResult = PurchaseResult.nothingToRestore});

  PurchaseResult buyResult;
  PurchaseResult restoreResult;

  @override
  Future<List<Plan>> plans() async => placeholderPlans;

  @override
  Future<PurchaseResult> buy(String planId) async => buyResult;

  @override
  Future<PurchaseResult> restore() async => restoreResult;
}
