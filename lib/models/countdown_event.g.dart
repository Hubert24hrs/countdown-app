// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'countdown_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CountdownEventAdapter extends TypeAdapter<CountdownEvent> {
  @override
  final int typeId = 0;

  @override
  CountdownEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CountdownEvent(
      id: fields[0] as String,
      name: fields[1] as String,
      targetDate: fields[2] as DateTime,
      targetHour: fields[3] as int?,
      targetMinute: fields[4] as int?,
      iconName: fields[5] as String,
      colorValue: fields[6] as int,
      isYearlyRepeat: fields[7] as bool,
      reminders: (fields[8] as List).cast<ReminderType>(),
      createdAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CountdownEvent obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.targetDate)
      ..writeByte(3)
      ..write(obj.targetHour)
      ..writeByte(4)
      ..write(obj.targetMinute)
      ..writeByte(5)
      ..write(obj.iconName)
      ..writeByte(6)
      ..write(obj.colorValue)
      ..writeByte(7)
      ..write(obj.isYearlyRepeat)
      ..writeByte(8)
      ..write(obj.reminders)
      ..writeByte(9)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CountdownEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ReminderTypeAdapter extends TypeAdapter<ReminderType> {
  @override
  final int typeId = 1;

  @override
  ReminderType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderType.oneDay;
      case 1:
        return ReminderType.oneWeek;
      case 2:
        return ReminderType.custom;
      default:
        return ReminderType.oneDay;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderType obj) {
    switch (obj) {
      case ReminderType.oneDay:
        writer.writeByte(0);
        break;
      case ReminderType.oneWeek:
        writer.writeByte(1);
        break;
      case ReminderType.custom:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}



