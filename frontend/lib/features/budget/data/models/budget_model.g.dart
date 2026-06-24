// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BudgetModelImpl _$$BudgetModelImplFromJson(Map<String, dynamic> json) =>
    _$BudgetModelImpl(
      id: (json['id'] as num).toInt(),
      userID: (json['user_id'] as num).toInt(),
      category: CategoryModel.fromJson(
        json['category'] as Map<String, dynamic>,
      ),
      nominal: (json['nominal'] as num).toDouble(),
      bulan: (json['bulan'] as num).toInt(),
      tahun: (json['tahun'] as num).toInt(),
    );

Map<String, dynamic> _$$BudgetModelImplToJson(_$BudgetModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userID,
      'category': instance.category,
      'nominal': instance.nominal,
      'bulan': instance.bulan,
      'tahun': instance.tahun,
    };

_$BudgetProgressModelImpl _$$BudgetProgressModelImplFromJson(
  Map<String, dynamic> json,
) => _$BudgetProgressModelImpl(
  categoryID: (json['category_id'] as num).toInt(),
  category: CategoryModel.fromJson(json['category'] as Map<String, dynamic>),
  limit: (json['limit'] as num).toDouble(),
  spent: (json['spent'] as num).toDouble(),
  remaining: (json['remaining'] as num).toDouble(),
  progress: (json['progress'] as num).toDouble(),
);

Map<String, dynamic> _$$BudgetProgressModelImplToJson(
  _$BudgetProgressModelImpl instance,
) => <String, dynamic>{
  'category_id': instance.categoryID,
  'category': instance.category,
  'limit': instance.limit,
  'spent': instance.spent,
  'remaining': instance.remaining,
  'progress': instance.progress,
};
