// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:countdown_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:countdown_app/providers/events_provider.dart';
import 'package:countdown_app/services/storage_service.dart';
import 'package:countdown_app/services/pro_service.dart';
import 'package:countdown_app/models/countdown_event.dart';
import 'package:shared_preferences/shared_preferences.dart';


// Fake Storage Service to avoid Hive dependency in tests
class FakeStorageService extends StorageService {
  final List<CountdownEvent> _events = [];

  @override
  List<CountdownEvent> getAllEvents() {
    return _events;
  }

  @override
  Future<void> saveEvent(CountdownEvent event) async {
    _events.add(event);
  }
}

// Fake Pro Service to avoid SharedPreferences dependency in tests
class FakeProService extends ProService {
  @override
  Future<bool> get isPro async => false;

  @override
  bool canCreateEventSync(int currentCount) {
    return true; // Always allow for basic smoke test
  }
}

void main() {
  testWidgets('Countdown app smoke test', (WidgetTester tester) async {
    // Set up Shared Preferences mock
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    // Override providers with fakes
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(FakeStorageService()),
          proServiceProvider.overrideWithValue(FakeProService()),
        ],
        child: const CountdownApp(),
      ),
    );

    // Verify main title exists
    expect(find.text('Countdown'), findsOneWidget);

    // Verify empty state is shown initially (since hive box is empty/mocked)
    expect(find.byIcon(Icons.add_rounded), findsNWidgets(2)); // FAB + Empty State button
    expect(find.byIcon(Icons.settings_rounded), findsOneWidget); // Settings icon
  });
}

