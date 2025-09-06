// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 0;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      isCompleted: fields[3] as bool,
      dueDate: fields[4] as DateTime?,
      position: fields[5] as int,
      priority: fields[6] as Priority,
      reminder: fields[7] as DateTime?,
      recurrence: fields[8] as Recurrence,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.dueDate)
      ..writeByte(5)
      ..write(obj.position)
      ..writeByte(6)
      ..write(obj.priority)
      ..writeByte(7)
      ..write(obj.reminder)
      ..writeByte(8)
      ..write(obj.recurrence);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TaskImpl _$$TaskImplFromJson(Map<String, dynamic> json) => _$TaskImpl(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      position: (json['position'] as num).toInt(),
      priority: $enumDecodeNullable(_$PriorityEnumMap, json['priority']) ??
          Priority.none,
      reminder: json['reminder'] == null
          ? null
          : DateTime.parse(json['reminder'] as String),
      recurrence:
          $enumDecodeNullable(_$RecurrenceEnumMap, json['recurrence']) ??
              Recurrence.none,
    );

Map<String, dynamic> _$$TaskImplToJson(_$TaskImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'isCompleted': instance.isCompleted,
      'dueDate': instance.dueDate?.toIso8601String(),
      'position': instance.position,
      'priority': _$PriorityEnumMap[instance.priority]!,
      'reminder': instance.reminder?.toIso8601String(),
      'recurrence': _$RecurrenceEnumMap[instance.recurrence]!,
    };

const _$PriorityEnumMap = {
  Priority.none: 'none',
  Priority.low: 'low',
  Priority.medium: 'medium',
  Priority.high: 'high',
};

const _$RecurrenceEnumMap = {
  Recurrence.none: 'none',
  Recurrence.daily: 'daily',
  Recurrence.weekly: 'weekly',
  Recurrence.monthly: 'monthly',
};
