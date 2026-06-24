// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ChartDataPointModelImpl _$$ChartDataPointModelImplFromJson(
  Map<String, dynamic> json,
) => _$ChartDataPointModelImpl(
  label: json['label'] as String,
  value: (json['value'] as num).toDouble(),
);

Map<String, dynamic> _$$ChartDataPointModelImplToJson(
  _$ChartDataPointModelImpl instance,
) => <String, dynamic>{'label': instance.label, 'value': instance.value};

_$ExpenseCategoryStatModelImpl _$$ExpenseCategoryStatModelImplFromJson(
  Map<String, dynamic> json,
) => _$ExpenseCategoryStatModelImpl(
  categoryID: (json['category_id'] as num).toInt(),
  name: json['name'] as String,
  nominal: (json['nominal'] as num).toDouble(),
  percentage: (json['percentage'] as num).toDouble(),
  color: json['color'] as String,
);

Map<String, dynamic> _$$ExpenseCategoryStatModelImplToJson(
  _$ExpenseCategoryStatModelImpl instance,
) => <String, dynamic>{
  'category_id': instance.categoryID,
  'name': instance.name,
  'nominal': instance.nominal,
  'percentage': instance.percentage,
  'color': instance.color,
};

_$RecentTransactionModelImpl _$$RecentTransactionModelImplFromJson(
  Map<String, dynamic> json,
) => _$RecentTransactionModelImpl(
  id: (json['id'] as num).toInt(),
  type: json['type'] as String,
  category: json['category'] as String,
  categoryIcon: json['category_icon'] as String,
  categoryColor: json['category_color'] as String,
  nominal: (json['nominal'] as num).toDouble(),
  tanggal: DateTime.parse(json['tanggal'] as String),
  catatan: json['catatan'] as String,
);

Map<String, dynamic> _$$RecentTransactionModelImplToJson(
  _$RecentTransactionModelImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'category': instance.category,
  'category_icon': instance.categoryIcon,
  'category_color': instance.categoryColor,
  'nominal': instance.nominal,
  'tanggal': instance.tanggal.toIso8601String(),
  'catatan': instance.catatan,
};

_$DashboardModelImpl _$$DashboardModelImplFromJson(
  Map<String, dynamic> json,
) => _$DashboardModelImpl(
  totalSaldo: (json['total_saldo'] as num).toDouble(),
  totalPemasukan: (json['total_pemasukan'] as num).toDouble(),
  totalPengeluaran: (json['total_pengeluaran'] as num).toDouble(),
  budgetBulan: (json['budget_bulan'] as num).toDouble(),
  sisaBudget: (json['sisa_budget'] as num).toDouble(),
  grafikBulanan: (json['grafik_bulanan'] as List<dynamic>)
      .map((e) => ChartDataPointModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  grafikHarian: (json['grafik_harian'] as List<dynamic>)
      .map((e) => ChartDataPointModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  statistikPengeluaran: (json['statistik_pengeluaran'] as List<dynamic>)
      .map((e) => ExpenseCategoryStatModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  ringkasanTransaksi: (json['ringkasan_transaksi'] as List<dynamic>)
      .map((e) => RecentTransactionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$$DashboardModelImplToJson(
  _$DashboardModelImpl instance,
) => <String, dynamic>{
  'total_saldo': instance.totalSaldo,
  'total_pemasukan': instance.totalPemasukan,
  'total_pengeluaran': instance.totalPengeluaran,
  'budget_bulan': instance.budgetBulan,
  'sisa_budget': instance.sisaBudget,
  'grafik_bulanan': instance.grafikBulanan,
  'grafik_harian': instance.grafikHarian,
  'statistik_pengeluaran': instance.statistikPengeluaran,
  'ringkasan_transaksi': instance.ringkasanTransaksi,
};
