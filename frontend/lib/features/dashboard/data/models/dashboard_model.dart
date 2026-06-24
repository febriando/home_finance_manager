import 'package:freezed_annotation/freezed_annotation.dart';

part 'dashboard_model.freezed.dart';
part 'dashboard_model.g.dart';

@freezed
class ChartDataPointModel with _$ChartDataPointModel {
  const factory ChartDataPointModel({
    required String label,
    required double value,
  }) = _ChartDataPointModel;

  factory ChartDataPointModel.fromJson(Map<String, dynamic> json) => _$ChartDataPointModelFromJson(json);
}

@freezed
class ExpenseCategoryStatModel with _$ExpenseCategoryStatModel {
  const factory ExpenseCategoryStatModel({
    @JsonKey(name: 'category_id') required int categoryID,
    required String name,
    required double nominal,
    required double percentage,
    required String color,
  }) = _ExpenseCategoryStatModel;

  factory ExpenseCategoryStatModel.fromJson(Map<String, dynamic> json) => _$ExpenseCategoryStatModelFromJson(json);
}

@freezed
class RecentTransactionModel with _$RecentTransactionModel {
  const factory RecentTransactionModel({
    required int id,
    required String type, // "income" or "expense"
    required String category,
    @JsonKey(name: 'category_icon') required String categoryIcon,
    @JsonKey(name: 'category_color') required String categoryColor,
    required double nominal,
    required DateTime tanggal,
    required String catatan,
  }) = _RecentTransactionModel;

  factory RecentTransactionModel.fromJson(Map<String, dynamic> json) => _$RecentTransactionModelFromJson(json);
}

@freezed
class DashboardModel with _$DashboardModel {
  const factory DashboardModel({
    @JsonKey(name: 'total_saldo') required double totalSaldo,
    @JsonKey(name: 'total_pemasukan') required double totalPemasukan,
    @JsonKey(name: 'total_pengeluaran') required double totalPengeluaran,
    @JsonKey(name: 'budget_bulan') required double budgetBulan,
    @JsonKey(name: 'sisa_budget') required double sisaBudget,
    @JsonKey(name: 'grafik_bulanan') required List<ChartDataPointModel> grafikBulanan,
    @JsonKey(name: 'grafik_harian') required List<ChartDataPointModel> grafikHarian,
    @JsonKey(name: 'statistik_pengeluaran') required List<ExpenseCategoryStatModel> statistikPengeluaran,
    @JsonKey(name: 'ringkasan_transaksi') required List<RecentTransactionModel> ringkasanTransaksi,
  }) = _DashboardModel;

  factory DashboardModel.fromJson(Map<String, dynamic> json) => _$DashboardModelFromJson(json);
}
