import 'package:hive_flutter/hive_flutter.dart';
import '../models/countdown_event.dart';

class StorageService {
  static const String _eventsBoxName = 'events';

  Box<CountdownEvent> get _eventsBox => Hive.box<CountdownEvent>(_eventsBoxName);

  List<CountdownEvent> getAllEvents() {
    return _eventsBox.values.toList();
  }

  CountdownEvent? getEvent(String id) {
    try {
      return _eventsBox.values.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> saveEvent(CountdownEvent event) async {
    await _eventsBox.put(event.id, event);
  }

  Future<void> deleteEvent(String id) async {
    await _eventsBox.delete(id);
  }

  Future<void> clearAllEvents() async {
    await _eventsBox.clear();
  }

  int get eventCount => _eventsBox.length;
}



