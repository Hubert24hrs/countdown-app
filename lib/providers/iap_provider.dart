import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/iap_service.dart';
import 'events_provider.dart';

final iapServiceProvider = Provider<IAPService>((ref) {
  final proService = ref.watch(proServiceProvider);
  return IAPService(proService);
});
