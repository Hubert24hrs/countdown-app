import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/countdown_event.dart';
import '../services/storage_service.dart';
import '../services/pro_service.dart';
import '../services/widget_service.dart';

// Storage service provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Pro service provider
final proServiceProvider = Provider<ProService>((ref) {
  return ProService();
});

// Is Pro user provider
final isProProvider = FutureProvider<bool>((ref) async {
  final proService = ref.watch(proServiceProvider);
  return await proService.isPro;
});

// Events list provider
final eventsProvider = StateNotifierProvider<EventsNotifier, List<CountdownEvent>>((ref) {
  final storageService = ref.watch(storageServiceProvider);
  return EventsNotifier(storageService);
});

// Sorted events (by nearest date)
final sortedEventsProvider = Provider<List<CountdownEvent>>((ref) {
  final events = ref.watch(eventsProvider);
  final sortedEvents = List<CountdownEvent>.from(events);
  sortedEvents.sort((a, b) {
    // Put past events at the end
    if (a.isPast && !a.isYearlyRepeat && !b.isPast) return 1;
    if (b.isPast && !b.isYearlyRepeat && !a.isPast) return -1;
    return a.remaining.compareTo(b.remaining);
  });
  return sortedEvents;
});

// Can create event (free tier check)
final canCreateEventProvider = Provider<bool>((ref) {
  final events = ref.watch(eventsProvider);
  final proService = ref.watch(proServiceProvider);
  return proService.canCreateEventSync(events.length);
});

class EventsNotifier extends StateNotifier<List<CountdownEvent>> {
  final StorageService _storageService;
  final WidgetService _widgetService = WidgetService(); // Simple DI for now

  EventsNotifier(this._storageService) : super([]) {
    _loadEvents();
  }

  void _loadEvents() {
    final events = _storageService.getAllEvents();
    state = events;
    _updateWidget();
  }

  Future<void> addEvent(CountdownEvent event) async {
    await _storageService.saveEvent(event);
    state = [...state, event];
    _updateWidget();
  }

  Future<void> updateEvent(CountdownEvent event) async {
    await _storageService.saveEvent(event);
    state = [
      for (final e in state)
        if (e.id == event.id) event else e,
    ];
    _updateWidget();
  }

  Future<void> deleteEvent(String id) async {
    await _storageService.deleteEvent(id);
    state = state.where((e) => e.id != id).toList();
    _updateWidget();
  }

  void refresh() {
    state = [...state];
    _updateWidget();
  }

  void _updateWidget() {
    if (state.isEmpty) return; // Or clear widget
    
    // logic to find nearest event
    final futureEvents = state.where((e) => !e.isPast || e.isYearlyRepeat).toList();
    if (futureEvents.isEmpty) return;

    futureEvents.sort((a, b) => a.remaining.compareTo(b.remaining));
    _widgetService.updateWidget(futureEvents.first);
  }
}



