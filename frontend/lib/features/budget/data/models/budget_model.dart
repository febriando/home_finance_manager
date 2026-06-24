import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home_finance_manager/features/category/data/models/category_model.dart';

part 'budget_model.freezed.dart';
part 'budget_model.g.dart';

@freezed
class BudgetModel with _$BudgetModel {
  const factory BudgetModel({
    required int id,
    @JsonKey(name: 'user_id') required int userID,
    required CategoryModel category,
    required double nominal,
    required int bulan,
    required int tahun,
  }) = _BudgetModel;

  factory BudgetModel.fromJson(Map<String, dynamic> json) => _$BudgetModelFromJson(json);
}

@freezed
class BudgetProgressModel with _$BudgetProgressModel {
  const factory BudgetProgressModel({
    @JsonKey(name: 'category_id') required int categoryID,
    required CategoryModel category,
    required double limit,
    required double spent,
    required double remaining,
    required double progress,
  }) = _BudgetProgressModel;

  factory BudgetProgressModel.fromJson(Map<String, dynamic> json) => _$BudgetProgressModelFromJson(json);
}
