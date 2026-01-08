import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'models/countdown_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  Hive.registerAdapter(CountdownEventAdapter());
  Hive.registerAdapter(ReminderTypeAdapter());
  await Hive.openBox<CountdownEvent>('events');
  
  runApp(
    const ProviderScope(
      child: CountdownApp(),
    ),
  );
}



