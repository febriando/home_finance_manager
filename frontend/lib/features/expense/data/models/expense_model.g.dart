// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ExpenseModelImpl _$$ExpenseModelImplFromJson(Map<String, dynamic> json) =>
    _$ExpenseModelImpl(
      id: (json['id'] as num).toInt(),
      userID: (json['user_id'] as num).toInt(),
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      nominal: (json['nominal'] as num).toDouble(),
      tanggal: DateTime.parse(json['tanggal'] as String),
      metodePembayaran: json['metode_pembayaran'] as String,
      catatan: json['catatan'] as String,
    );

Map<String, dynamic> _$$ExpenseModelImplToJson(_$ExpenseModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userID,
      'category': instance.category,
      'nominal': instance.nominal,
      'tanggal': instance.tanggal.toIso8601String(),
      'metode_pembayaran': instance.metodePembayaran,
      'catatan': instance.catatan,
    };
