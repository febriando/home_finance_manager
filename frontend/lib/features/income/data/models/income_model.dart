import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home_finance_manager/features/category/data/models/category_model.dart';

part 'income_model.freezed.dart';
part 'income_model.g.dart';

@freezed
class IncomeModel with _$IncomeModel {
  const factory IncomeModel({
    required int id,
    @JsonKey(name: 'user_id') required int userID,
    required CategoryModel category,
    required double nominal,
    required DateTime tanggal,
    required String catatan,
  }) = _IncomeModel;

  factory IncomeModel.fromJson(Map<String, dynamic> json) => _$IncomeModelFromJson(json);
}
