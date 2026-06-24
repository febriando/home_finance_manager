// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$IncomeModelImpl _$$IncomeModelImplFromJson(Map<String, dynamic> json) =>
    _$IncomeModelImpl(
      id: (json['id'] as num).toInt(),
      userID: (json['user_id'] as num).toInt(),
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      nominal: (json['nominal'] as num).toDouble(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      catatan: json['catatan'] as String,
    );

Map<String, dynamic> _$$IncomeModelImplToJson(_$IncomeModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userID,
      'category': instance.category,
      'nominal': instance.nominal,
      'tanggal': instance.tanggal.toIso8601String(),
      'catatan': instance.catatan,
    };
