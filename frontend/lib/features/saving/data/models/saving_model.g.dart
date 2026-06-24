// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saving_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$SavingModelImpl _$$SavingModelImplFromJson(Map<String, dynamic> json) =>
    _$SavingModelImpl(
      id: (json['id'] as num).toInt(),
      userID: (json['user_id'] as num).toInt(),
      namaTarget: json['nama_target'] as String,
      targetNominal: (json['target_nominal'] as num).toDouble(),
      terkumpul: (json['terkumpul'] as num).toDouble(),
      deadline: DateTime.parse(json['deadline'] as String),
      progress: (json['progress'] as num).toDouble(),
    );

Map<String, dynamic> _$$SavingModelImplToJson(_$SavingModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userID,
      'nama_target': instance.namaTarget,
      'target_nominal': instance.targetNominal,
      'terkumpul': instance.terkumpul,
      'deadline': instance.deadline.toIso8601String(),
      'progress': instance.progress,
    };
