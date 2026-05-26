import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  // Private constructor for singleton
  AnalyticsService._internal();

  // Singleton instance
  static final AnalyticsService instance = AnalyticsService._internal();

  // Reference to Firebase Analytics
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Logs click on a packing list item
  Future<void> logItemClicked({
    required String itemId,
    required String itemName,
  }) async {
    debugPrint('Analytics: Item clicked - ID: $itemId, Name: $itemName');
    await _analytics.logEvent(
      name: 'item_clicked',
      parameters: {
        'item_id': itemId,
        'item_name': itemName,
      },
    );
  }

  /// Logs creation of a new packing list (pack)
  Future<void> logPackCreated({
    required String packId,
  }) async {
    debugPrint('Analytics: Pack created - ID: $packId');
    await _analytics.logEvent(
      name: 'pack_created',
      parameters: {
        'pack_id': packId,
      },
    );
  }

  /// Logs manual screen view transitions
  Future<void> logScreenView({
    required String screenName,
  }) async {
    debugPrint('Analytics: Screen view - $screenName');
    await _analytics.logScreenView(
      screenName: screenName,
    );
  }
}
