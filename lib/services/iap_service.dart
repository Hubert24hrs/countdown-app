import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'pro_service.dart';

class IAPService {
  static const String proProductId = 'countdown_pro_upgrade';
  static const Set<String> _kIds = {proProductId};

  final InAppPurchase _iap = InAppPurchase.instance;
  final ProService _proService;
  
  bool _isAvailable = false;
  List<ProductDetails> _products = [];
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  
  bool get isAvailable => _isAvailable;
  ProductDetails? get proProduct => _products.isEmpty ? null : _products.firstWhere((p) => p.id == proProductId, orElse: () => _products.first);

  IAPService(this._proService) {
    _initialize();
  }

  Future<void> _initialize() async {
    _isAvailable = await _iap.isAvailable();
    if (_isAvailable) {
      final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
      _subscription = purchaseUpdated.listen((purchaseDetailsList) {
        _listenToPurchaseUpdated(purchaseDetailsList);
      }, onDone: () {
        _subscription?.cancel();
      }, onError: (error) {
        // handle error
        if (kDebugMode) print('IAP Error: $error');
      });
      await _loadProducts();
    }
  }

  Future<void> _loadProducts() async {
    final ProductDetailsResponse response = await _iap.queryProductDetails(_kIds);
    if (response.notFoundIDs.isNotEmpty) {
      if (kDebugMode) print('Products not found: ${response.notFoundIDs}');
    }
    _products = response.productDetails;
  }

  Future<void> buyPro() async {
    if (!_isAvailable || proProduct == null) {
      // Logic for disconnected/simulated buy handled by UI if this fails or returns
       if (kDebugMode) print('IAP not available or product not found');
       return;
    }
    
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: proProduct!);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }

  void _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Create UI pending state if needed
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          // Handle error
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                   purchaseDetails.status == PurchaseStatus.restored) {
          
          _verifyPurchase(purchaseDetails);
        }
        
        if (purchaseDetails.pendingCompletePurchase) {
          _iap.completePurchase(purchaseDetails);
        }
      }
    }
  }

  Future<void> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // In a real app, verify with backend.
    // For this offline-first app, we accept the local transaction.
    if (purchaseDetails.productID == proProductId) {
      await _proService.upgradeToPro();
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}
