import 'package:hive/hive.dart';
import 'package:flutter/material.dart';

part 'countdown_event.g.dart';

@HiveType(typeId: 0)
class CountdownEvent extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime targetDate;

  @HiveField(3)
  int? targetHour;

  @HiveField(4)
  int? targetMinute;

  @HiveField(5)
  String iconName;

  @HiveField(6)
  int colorValue;

  @HiveField(7)
  bool isYearlyRepeat;

  @HiveField(8)
  List<ReminderType> reminders;

  @HiveField(9)
  DateTime createdAt;

  CountdownEvent({
    required this.id,
    required this.name,
    required this.targetDate,
    this.targetHour,
    this.targetMinute,
    this.iconName = 'event',
    this.colorValue = 0xFF6366F1,
    this.isYearlyRepeat = false,
    this.reminders = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Color get color => Color(colorValue);

  DateTime get targetDateTime {
    if (targetHour != null && targetMinute != null) {
      return DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
        targetHour!,
        targetMinute!,
      );
    }
    return DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
      23,
      59,
      59,
    );
  }

  Duration get remaining {
    final now = DateTime.now();
    final target = targetDateTime;
    
    if (isYearlyRepeat && target.isBefore(now)) {
      // Calculate next occurrence
      var nextTarget = DateTime(
        now.year,
        target.month,
        target.day,
        target.hour,
        target.minute,
      );
      if (nextTarget.isBefore(now)) {
        nextTarget = DateTime(
          now.year + 1,
          target.month,
          target.day,
          target.hour,
          target.minute,
        );
      }
      return nextTarget.difference(now);
    }
    
    return target.difference(now);
  }

  bool get isPast => remaining.isNegative;

  int get daysRemaining => remaining.inDays;
  int get hoursRemaining => remaining.inHours % 24;
  int get minutesRemaining => remaining.inMinutes % 60;
  int get secondsRemaining => remaining.inSeconds % 60;

  String formatRemaining({DisplayFormat format = DisplayFormat.daysOnly}) {
    if (isPast && !isYearlyRepeat) {
      return 'Event passed';
    }

    final days = daysRemaining;
    final hours = hoursRemaining;
    final minutes = minutesRemaining;

    switch (format) {
      case DisplayFormat.daysOnly:
        return '$days ${days == 1 ? 'day' : 'days'}';
      case DisplayFormat.daysHours:
        return '$days ${days == 1 ? 'day' : 'days'} $hours ${hours == 1 ? 'hour' : 'hours'}';
      case DisplayFormat.daysHoursMinutes:
        return '${days}d ${hours}h ${minutes}m';
    }
  }

  CountdownEvent copyWith({
    String? id,
    String? name,
    DateTime? targetDate,
    int? targetHour,
    int? targetMinute,
    String? iconName,
    int? colorValue,
    bool? isYearlyRepeat,
    List<ReminderType>? reminders,
    DateTime? createdAt,
  }) {
    return CountdownEvent(
      id: id ?? this.id,
      name: name ?? this.name,
      targetDate: targetDate ?? this.targetDate,
      targetHour: targetHour ?? this.targetHour,
      targetMinute: targetMinute ?? this.targetMinute,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isYearlyRepeat: isYearlyRepeat ?? this.isYearlyRepeat,
      reminders: reminders ?? this.reminders,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@HiveType(typeId: 1)
enum ReminderType {
  @HiveField(0)
  oneDay,
  @HiveField(1)
  oneWeek,
  @HiveField(2)
  custom,
}

enum DisplayFormat {
  daysOnly,
  daysHours,
  daysHoursMinutes,
}



