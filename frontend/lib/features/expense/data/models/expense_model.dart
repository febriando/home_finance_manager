import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:home_finance_manager/features/category/data/models/category_model.dart';

part 'expense_model.freezed.dart';
part 'expense_model.g.dart';

@freezed
class ExpenseModel with _$ExpenseModel {
  const factory ExpenseModel({
    required int id,
    @JsonKey(name: 'user_id') required int userID,
    required CategoryModel category,
    required double nominal,
    required DateTime tanggal,
    @JsonKey(name: 'metode_pembayaran') required String metodePembayaran,
    required String catatan,
  }) = _ExpenseModel;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) => _$ExpenseModelFromJson(json);
}
