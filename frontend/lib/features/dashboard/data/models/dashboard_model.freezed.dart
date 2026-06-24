// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

ChartDataPointModel _$ChartDataPointModelFromJson(Map<String, dynamic> json) {
  return _ChartDataPointModel.fromJson(json);
}

/// @nodoc
mixin _$ChartDataPointModel {
  String get label => throw _privateConstructorUsedError;
  double get value => throw _privateConstructorUsedError;

  /// Serializes this ChartDataPointModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ChartDataPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ChartDataPointModelCopyWith<ChartDataPointModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ChartDataPointModelCopyWith<$Res> {
  factory $ChartDataPointModelCopyWith(
    ChartDataPointModel value,
    $Res Function(ChartDataPointModel) then,
  ) = _$ChartDataPointModelCopyWithImpl<$Res, ChartDataPointModel>;
  @useResult
  $Res call({String label, double value});
}

/// @nodoc
class _$ChartDataPointModelCopyWithImpl<$Res, $Val extends ChartDataPointModel>
    implements $ChartDataPointModelCopyWith<$Res> {
  _$ChartDataPointModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ChartDataPointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? label = null, Object? value = null}) {
    return _then(
      _value.copyWith(
            label: null == label
                ? _value.label
                : label // ignore: cast_nullable_to_non_nullable
                      as String,
            value: null == value
                ? _value.value
                : value // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ChartDataPointModelImplCopyWith<$Res>
    implements $ChartDataPointModelCopyWith<$Res> {
  factory _$$ChartDataPointModelImplCopyWith(
    _$ChartDataPointModelImpl value,
    $Res Function(_$ChartDataPointModelImpl) then,
  ) = __$$ChartDataPointModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String label, double value});
}

/// @nodoc
class __$$ChartDataPointModelImplCopyWithImpl<$Res>
    extends _$ChartDataPointModelCopyWithImpl<$Res, _$ChartDataPointModelImpl>
    implements _$$ChartDataPointModelImplCopyWith<$Res> {
  __$$ChartDataPointModelImplCopyWithImpl(
    _$ChartDataPointModelImpl _value,
    $Res Function(_$ChartDataPointModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ChartDataPointModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? label = null, Object? value = null}) {
    return _then(
      _$ChartDataPointModelImpl(
        label: null == label
            ? _value.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        value: null == value
            ? _value.value
            : value // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ChartDataPointModelImpl implements _ChartDataPointModel {
  const _$ChartDataPointModelImpl({required this.label, required this.value});

  factory _$ChartDataPointModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ChartDataPointModelImplFromJson(json);

  @override
  final String label;
  @override
  final double value;

  @override
  String toString() {
    return 'ChartDataPointModel(label: $label, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChartDataPointModelImpl &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, label, value);

  /// Create a copy of ChartDataPointModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ChartDataPointModelImplCopyWith<_$ChartDataPointModelImpl> get copyWith =>
      __$$ChartDataPointModelImplCopyWithImpl<_$ChartDataPointModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$ChartDataPointModelImplToJson(this);
  }
}

abstract class _ChartDataPointModel implements ChartDataPointModel {
  const factory _ChartDataPointModel({
    required final String label,
    required final double value,
  }) = _$ChartDataPointModelImpl;

  factory _ChartDataPointModel.fromJson(Map<String, dynamic> json) =
      _$ChartDataPointModelImpl.fromJson;

  @override
  String get label;
  @override
  double get value;

  /// Create a copy of ChartDataPointModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ChartDataPointModelImplCopyWith<_$ChartDataPointModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ExpenseCategoryStatModel _$ExpenseCategoryStatModelFromJson(
  Map<String, dynamic> json,
) {
  return _ExpenseCategoryStatModel.fromJson(json);
}

/// @nodoc
mixin _$ExpenseCategoryStatModel {
  @JsonKey(name: 'category_id')
  int get categoryID => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  double get nominal => throw _privateConstructorUsedError;
  double get percentage => throw _privateConstructorUsedError;
  String get color => throw _privateConstructorUsedError;

  /// Serializes this ExpenseCategoryStatModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of ExpenseCategoryStatModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ExpenseCategoryStatModelCopyWith<ExpenseCategoryStatModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ExpenseCategoryStatModelCopyWith<$Res> {
  factory $ExpenseCategoryStatModelCopyWith(
    ExpenseCategoryStatModel value,
    $Res Function(ExpenseCategoryStatModel) then,
  ) = _$ExpenseCategoryStatModelCopyWithImpl<$Res, ExpenseCategoryStatModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryID,
    String name,
    double nominal,
    double percentage,
    String color,
  });
}

/// @nodoc
class _$ExpenseCategoryStatModelCopyWithImpl<
  $Res,
  $Val extends ExpenseCategoryStatModel
>
    implements $ExpenseCategoryStatModelCopyWith<$Res> {
  _$ExpenseCategoryStatModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ExpenseCategoryStatModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryID = null,
    Object? name = null,
    Object? nominal = null,
    Object? percentage = null,
    Object? color = null,
  }) {
    return _then(
      _value.copyWith(
            categoryID: null == categoryID
                ? _value.categoryID
                : categoryID // ignore: cast_nullable_to_non_nullable
                      as int,
            name: null == name
                ? _value.name
                : name // ignore: cast_nullable_to_non_nullable
                      as String,
            nominal: null == nominal
                ? _value.nominal
                : nominal // ignore: cast_nullable_to_non_nullable
                      as double,
            percentage: null == percentage
                ? _value.percentage
                : percentage // ignore: cast_nullable_to_non_nullable
                      as double,
            color: null == color
                ? _value.color
                : color // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ExpenseCategoryStatModelImplCopyWith<$Res>
    implements $ExpenseCategoryStatModelCopyWith<$Res> {
  factory _$$ExpenseCategoryStatModelImplCopyWith(
    _$ExpenseCategoryStatModelImpl value,
    $Res Function(_$ExpenseCategoryStatModelImpl) then,
  ) = __$$ExpenseCategoryStatModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryID,
    String name,
    double nominal,
    double percentage,
    String color,
  });
}

/// @nodoc
class __$$ExpenseCategoryStatModelImplCopyWithImpl<$Res>
    extends
        _$ExpenseCategoryStatModelCopyWithImpl<
          $Res,
          _$ExpenseCategoryStatModelImpl
        >
    implements _$$ExpenseCategoryStatModelImplCopyWith<$Res> {
  __$$ExpenseCategoryStatModelImplCopyWithImpl(
    _$ExpenseCategoryStatModelImpl _value,
    $Res Function(_$ExpenseCategoryStatModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ExpenseCategoryStatModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryID = null,
    Object? name = null,
    Object? nominal = null,
    Object? percentage = null,
    Object? color = null,
  }) {
    return _then(
      _$ExpenseCategoryStatModelImpl(
        categoryID: null == categoryID
            ? _value.categoryID
            : categoryID // ignore: cast_nullable_to_non_nullable
                  as int,
        name: null == name
            ? _value.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        nominal: null == nominal
            ? _value.nominal
            : nominal // ignore: cast_nullable_to_non_nullable
                  as double,
        percentage: null == percentage
            ? _value.percentage
            : percentage // ignore: cast_nullable_to_non_nullable
                  as double,
        color: null == color
            ? _value.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$ExpenseCategoryStatModelImpl implements _ExpenseCategoryStatModel {
  const _$ExpenseCategoryStatModelImpl({
    @JsonKey(name: 'category_id') required this.categoryID,
    required this.name,
    required this.nominal,
    required this.percentage,
    required this.color,
  });

  factory _$ExpenseCategoryStatModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ExpenseCategoryStatModelImplFromJson(json);

  @override
  @JsonKey(name: 'category_id')
  final int categoryID;
  @override
  final String name;
  @override
  final double nominal;
  @override
  final double percentage;
  @override
  final String color;

  @override
  String toString() {
    return 'ExpenseCategoryStatModel(categoryID: $categoryID, name: $name, nominal: $nominal, percentage: $percentage, color: $color)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ExpenseCategoryStatModelImpl &&
            (identical(other.categoryID, categoryID) ||
                other.categoryID == categoryID) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nominal, nominal) || other.nominal == nominal) &&
            (identical(other.percentage, percentage) ||
                other.percentage == percentage) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, categoryID, name, nominal, percentage, color);

  /// Create a copy of ExpenseCategoryStatModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ExpenseCategoryStatModelImplCopyWith<_$ExpenseCategoryStatModelImpl>
  get copyWith =>
      __$$ExpenseCategoryStatModelImplCopyWithImpl<
        _$ExpenseCategoryStatModelImpl
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ExpenseCategoryStatModelImplToJson(this);
  }
}

abstract class _ExpenseCategoryStatModel implements ExpenseCategoryStatModel {
  const factory _ExpenseCategoryStatModel({
    @JsonKey(name: 'category_id') required final int categoryID,
    required final String name,
    required final double nominal,
    required final double percentage,
    required final String color,
  }) = _$ExpenseCategoryStatModelImpl;

  factory _ExpenseCategoryStatModel.fromJson(Map<String, dynamic> json) =
      _$ExpenseCategoryStatModelImpl.fromJson;

  @override
  @JsonKey(name: 'category_id')
  int get categoryID;
  @override
  String get name;
  @override
  double get nominal;
  @override
  double get percentage;
  @override
  String get color;

  /// Create a copy of ExpenseCategoryStatModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ExpenseCategoryStatModelImplCopyWith<_$ExpenseCategoryStatModelImpl>
  get copyWith => throw _privateConstructorUsedError;
}

RecentTransactionModel _$RecentTransactionModelFromJson(
  Map<String, dynamic> json,
) {
  return _RecentTransactionModel.fromJson(json);
}

/// @nodoc
mixin _$RecentTransactionModel {
  int get id => throw _privateConstructorUsedError;
  String get type =>
      throw _privateConstructorUsedError; // "income" or "expense"
  String get category => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_icon')
  String get categoryIcon => throw _privateConstructorUsedError;
  @JsonKey(name: 'category_color')
  String get categoryColor => throw _privateConstructorUsedError;
  double get nominal => throw _privateConstructorUsedError;
  DateTime get tanggal => throw _privateConstructorUsedError;
  String get catatan => throw _privateConstructorUsedError;

  /// Serializes this RecentTransactionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RecentTransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RecentTransactionModelCopyWith<RecentTransactionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecentTransactionModelCopyWith<$Res> {
  factory $RecentTransactionModelCopyWith(
    RecentTransactionModel value,
    $Res Function(RecentTransactionModel) then,
  ) = _$RecentTransactionModelCopyWithImpl<$Res, RecentTransactionModel>;
  @useResult
  $Res call({
    int id,
    String type,
    String category,
    @JsonKey(name: 'category_icon') String categoryIcon,
    @JsonKey(name: 'category_color') String categoryColor,
    double nominal,
    DateTime tanggal,
    String catatan,
  });
}

/// @nodoc
class _$RecentTransactionModelCopyWithImpl<
  $Res,
  $Val extends RecentTransactionModel
>
    implements $RecentTransactionModelCopyWith<$Res> {
  _$RecentTransactionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RecentTransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? category = null,
    Object? categoryIcon = null,
    Object? categoryColor = null,
    Object? nominal = null,
    Object? tanggal = null,
    Object? catatan = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            type: null == type
                ? _value.type
                : type // ignore: cast_nullable_to_non_nullable
                      as String,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as String,
            categoryIcon: null == categoryIcon
                ? _value.categoryIcon
                : categoryIcon // ignore: cast_nullable_to_non_nullable
                      as String,
            categoryColor: null == categoryColor
                ? _value.categoryColor
                : categoryColor // ignore: cast_nullable_to_non_nullable
                      as String,
            nominal: null == nominal
                ? _value.nominal
                : nominal // ignore: cast_nullable_to_non_nullable
                      as double,
            tanggal: null == tanggal
                ? _value.tanggal
                : tanggal // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            catatan: null == catatan
                ? _value.catatan
                : catatan // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RecentTransactionModelImplCopyWith<$Res>
    implements $RecentTransactionModelCopyWith<$Res> {
  factory _$$RecentTransactionModelImplCopyWith(
    _$RecentTransactionModelImpl value,
    $Res Function(_$RecentTransactionModelImpl) then,
  ) = __$$RecentTransactionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    String type,
    String category,
    @JsonKey(name: 'category_icon') String categoryIcon,
    @JsonKey(name: 'category_color') String categoryColor,
    double nominal,
    DateTime tanggal,
    String catatan,
  });
}

/// @nodoc
class __$$RecentTransactionModelImplCopyWithImpl<$Res>
    extends
        _$RecentTransactionModelCopyWithImpl<$Res, _$RecentTransactionModelImpl>
    implements _$$RecentTransactionModelImplCopyWith<$Res> {
  __$$RecentTransactionModelImplCopyWithImpl(
    _$RecentTransactionModelImpl _value,
    $Res Function(_$RecentTransactionModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RecentTransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? type = null,
    Object? category = null,
    Object? categoryIcon = null,
    Object? categoryColor = null,
    Object? nominal = null,
    Object? tanggal = null,
    Object? catatan = null,
  }) {
    return _then(
      _$RecentTransactionModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        type: null == type
            ? _value.type
            : type // ignore: cast_nullable_to_non_nullable
                  as String,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as String,
        categoryIcon: null == categoryIcon
            ? _value.categoryIcon
            : categoryIcon // ignore: cast_nullable_to_non_nullable
                  as String,
        categoryColor: null == categoryColor
            ? _value.categoryColor
            : categoryColor // ignore: cast_nullable_to_non_nullable
                  as String,
        nominal: null == nominal
            ? _value.nominal
            : nominal // ignore: cast_nullable_to_non_nullable
                  as double,
        tanggal: null == tanggal
            ? _value.tanggal
            : tanggal // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        catatan: null == catatan
            ? _value.catatan
            : catatan // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RecentTransactionModelImpl implements _RecentTransactionModel {
  const _$RecentTransactionModelImpl({
    required this.id,
    required this.type,
    required this.category,
    @JsonKey(name: 'category_icon') required this.categoryIcon,
    @JsonKey(name: 'category_color') required this.categoryColor,
    required this.nominal,
    required this.tanggal,
    required this.catatan,
  });

  factory _$RecentTransactionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RecentTransactionModelImplFromJson(json);

  @override
  final int id;
  @override
  final String type;
  // "income" or "expense"
  @override
  final String category;
  @override
  @JsonKey(name: 'category_icon')
  final String categoryIcon;
  @override
  @JsonKey(name: 'category_color')
  final String categoryColor;
  @override
  final double nominal;
  @override
  final DateTime tanggal;
  @override
  final String catatan;

  @override
  String toString() {
    return 'RecentTransactionModel(id: $id, type: $type, category: $category, categoryIcon: $categoryIcon, categoryColor: $categoryColor, nominal: $nominal, tanggal: $tanggal, catatan: $catatan)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecentTransactionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.categoryIcon, categoryIcon) ||
                other.categoryIcon == categoryIcon) &&
            (identical(other.categoryColor, categoryColor) ||
                other.categoryColor == categoryColor) &&
            (identical(other.nominal, nominal) || other.nominal == nominal) &&
            (identical(other.tanggal, tanggal) || other.tanggal == tanggal) &&
            (identical(other.catatan, catatan) || other.catatan == catatan));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    type,
    category,
    categoryIcon,
    categoryColor,
    nominal,
    tanggal,
    catatan,
  );

  /// Create a copy of RecentTransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RecentTransactionModelImplCopyWith<_$RecentTransactionModelImpl>
  get copyWith =>
      __$$RecentTransactionModelImplCopyWithImpl<_$RecentTransactionModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$RecentTransactionModelImplToJson(this);
  }
}

abstract class _RecentTransactionModel implements RecentTransactionModel {
  const factory _RecentTransactionModel({
    required final int id,
    required final String type,
    required final String category,
    @JsonKey(name: 'category_icon') required final String categoryIcon,
    @JsonKey(name: 'category_color') required final String categoryColor,
    required final double nominal,
    required final DateTime tanggal,
    required final String catatan,
  }) = _$RecentTransactionModelImpl;

  factory _RecentTransactionModel.fromJson(Map<String, dynamic> json) =
      _$RecentTransactionModelImpl.fromJson;

  @override
  int get id;
  @override
  String get type; // "income" or "expense"
  @override
  String get category;
  @override
  @JsonKey(name: 'category_icon')
  String get categoryIcon;
  @override
  @JsonKey(name: 'category_color')
  String get categoryColor;
  @override
  double get nominal;
  @override
  DateTime get tanggal;
  @override
  String get catatan;

  /// Create a copy of RecentTransactionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RecentTransactionModelImplCopyWith<_$RecentTransactionModelImpl>
  get copyWith => throw _privateConstructorUsedError;
}

DashboardModel _$DashboardModelFromJson(Map<String, dynamic> json) {
  return _DashboardModel.fromJson(json);
}

/// @nodoc
mixin _$DashboardModel {
  @JsonKey(name: 'total_saldo')
  double get totalSaldo => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_pemasukan')
  double get totalPemasukan => throw _privateConstructorUsedError;
  @JsonKey(name: 'total_pengeluaran')
  double get totalPengeluaran => throw _privateConstructorUsedError;
  @JsonKey(name: 'budget_bulan')
  double get budgetBulan => throw _privateConstructorUsedError;
  @JsonKey(name: 'sisa_budget')
  double get sisaBudget => throw _privateConstructorUsedError;
  @JsonKey(name: 'grafik_bulanan')
  List<ChartDataPointModel> get grafikBulanan =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'grafik_harian')
  List<ChartDataPointModel> get grafikHarian =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'statistik_pengeluaran')
  List<ExpenseCategoryStatModel> get statistikPengeluaran =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'ringkasan_transaksi')
  List<RecentTransactionModel> get ringkasanTransaksi =>
      throw _privateConstructorUsedError;

  /// Serializes this DashboardModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of DashboardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DashboardModelCopyWith<DashboardModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DashboardModelCopyWith<$Res> {
  factory $DashboardModelCopyWith(
    DashboardModel value,
    $Res Function(DashboardModel) then,
  ) = _$DashboardModelCopyWithImpl<$Res, DashboardModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'total_saldo') double totalSaldo,
    @JsonKey(name: 'total_pemasukan') double totalPemasukan,
    @JsonKey(name: 'total_pengeluaran') double totalPengeluaran,
    @JsonKey(name: 'budget_bulan') double budgetBulan,
    @JsonKey(name: 'sisa_budget') double sisaBudget,
    @JsonKey(name: 'grafik_bulanan') List<ChartDataPointModel> grafikBulanan,
    @JsonKey(name: 'grafik_harian') List<ChartDataPointModel> grafikHarian,
    @JsonKey(name: 'statistik_pengeluaran')
    List<ExpenseCategoryStatModel> statistikPengeluaran,
    @JsonKey(name: 'ringkasan_transaksi')
    List<RecentTransactionModel> ringkasanTransaksi,
  });
}

/// @nodoc
class _$DashboardModelCopyWithImpl<$Res, $Val extends DashboardModel>
    implements $DashboardModelCopyWith<$Res> {
  _$DashboardModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DashboardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalSaldo = null,
    Object? totalPemasukan = null,
    Object? totalPengeluaran = null,
    Object? budgetBulan = null,
    Object? sisaBudget = null,
    Object? grafikBulanan = null,
    Object? grafikHarian = null,
    Object? statistikPengeluaran = null,
    Object? ringkasanTransaksi = null,
  }) {
    return _then(
      _value.copyWith(
            totalSaldo: null == totalSaldo
                ? _value.totalSaldo
                : totalSaldo // ignore: cast_nullable_to_non_nullable
                      as double,
            totalPemasukan: null == totalPemasukan
                ? _value.totalPemasukan
                : totalPemasukan // ignore: cast_nullable_to_non_nullable
                      as double,
            totalPengeluaran: null == totalPengeluaran
                ? _value.totalPengeluaran
                : totalPengeluaran // ignore: cast_nullable_to_non_nullable
                      as double,
            budgetBulan: null == budgetBulan
                ? _value.budgetBulan
                : budgetBulan // ignore: cast_nullable_to_non_nullable
                      as double,
            sisaBudget: null == sisaBudget
                ? _value.sisaBudget
                : sisaBudget // ignore: cast_nullable_to_non_nullable
                      as double,
            grafikBulanan: null == grafikBulanan
                ? _value.grafikBulanan
                : grafikBulanan // ignore: cast_nullable_to_non_nullable
                      as List<ChartDataPointModel>,
            grafikHarian: null == grafikHarian
                ? _value.grafikHarian
                : grafikHarian // ignore: cast_nullable_to_non_nullable
                      as List<ChartDataPointModel>,
            statistikPengeluaran: null == statistikPengeluaran
                ? _value.statistikPengeluaran
                : statistikPengeluaran // ignore: cast_nullable_to_non_nullable
                      as List<ExpenseCategoryStatModel>,
            ringkasanTransaksi: null == ringkasanTransaksi
                ? _value.ringkasanTransaksi
                : ringkasanTransaksi // ignore: cast_nullable_to_non_nullable
                      as List<RecentTransactionModel>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DashboardModelImplCopyWith<$Res>
    implements $DashboardModelCopyWith<$Res> {
  factory _$$DashboardModelImplCopyWith(
    _$DashboardModelImpl value,
    $Res Function(_$DashboardModelImpl) then,
  ) = __$$DashboardModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'total_saldo') double totalSaldo,
    @JsonKey(name: 'total_pemasukan') double totalPemasukan,
    @JsonKey(name: 'total_pengeluaran') double totalPengeluaran,
    @JsonKey(name: 'budget_bulan') double budgetBulan,
    @JsonKey(name: 'sisa_budget') double sisaBudget,
    @JsonKey(name: 'grafik_bulanan') List<ChartDataPointModel> grafikBulanan,
    @JsonKey(name: 'grafik_harian') List<ChartDataPointModel> grafikHarian,
    @JsonKey(name: 'statistik_pengeluaran')
    List<ExpenseCategoryStatModel> statistikPengeluaran,
    @JsonKey(name: 'ringkasan_transaksi')
    List<RecentTransactionModel> ringkasanTransaksi,
  });
}

/// @nodoc
class __$$DashboardModelImplCopyWithImpl<$Res>
    extends _$DashboardModelCopyWithImpl<$Res, _$DashboardModelImpl>
    implements _$$DashboardModelImplCopyWith<$Res> {
  __$$DashboardModelImplCopyWithImpl(
    _$DashboardModelImpl _value,
    $Res Function(_$DashboardModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DashboardModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? totalSaldo = null,
    Object? totalPemasukan = null,
    Object? totalPengeluaran = null,
    Object? budgetBulan = null,
    Object? sisaBudget = null,
    Object? grafikBulanan = null,
    Object? grafikHarian = null,
    Object? statistikPengeluaran = null,
    Object? ringkasanTransaksi = null,
  }) {
    return _then(
      _$DashboardModelImpl(
        totalSaldo: null == totalSaldo
            ? _value.totalSaldo
            : totalSaldo // ignore: cast_nullable_to_non_nullable
                  as double,
        totalPemasukan: null == totalPemasukan
            ? _value.totalPemasukan
            : totalPemasukan // ignore: cast_nullable_to_non_nullable
                  as double,
        totalPengeluaran: null == totalPengeluaran
            ? _value.totalPengeluaran
            : totalPengeluaran // ignore: cast_nullable_to_non_nullable
                  as double,
        budgetBulan: null == budgetBulan
            ? _value.budgetBulan
            : budgetBulan // ignore: cast_nullable_to_non_nullable
                  as double,
        sisaBudget: null == sisaBudget
            ? _value.sisaBudget
            : sisaBudget // ignore: cast_nullable_to_non_nullable
                  as double,
        grafikBulanan: null == grafikBulanan
            ? _value._grafikBulanan
            : grafikBulanan // ignore: cast_nullable_to_non_nullable
                  as List<ChartDataPointModel>,
        grafikHarian: null == grafikHarian
            ? _value._grafikHarian
            : grafikHarian // ignore: cast_nullable_to_non_nullable
                  as List<ChartDataPointModel>,
        statistikPengeluaran: null == statistikPengeluaran
            ? _value._statistikPengeluaran
            : statistikPengeluaran // ignore: cast_nullable_to_non_nullable
                  as List<ExpenseCategoryStatModel>,
        ringkasanTransaksi: null == ringkasanTransaksi
            ? _value._ringkasanTransaksi
            : ringkasanTransaksi // ignore: cast_nullable_to_non_nullable
                  as List<RecentTransactionModel>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$DashboardModelImpl implements _DashboardModel {
  const _$DashboardModelImpl({
    @JsonKey(name: 'total_saldo') required this.totalSaldo,
    @JsonKey(name: 'total_pemasukan') required this.totalPemasukan,
    @JsonKey(name: 'total_pengeluaran') required this.totalPengeluaran,
    @JsonKey(name: 'budget_bulan') required this.budgetBulan,
    @JsonKey(name: 'sisa_budget') required this.sisaBudget,
    @JsonKey(name: 'grafik_bulanan')
    required final List<ChartDataPointModel> grafikBulanan,
    @JsonKey(name: 'grafik_harian')
    required final List<ChartDataPointModel> grafikHarian,
    @JsonKey(name: 'statistik_pengeluaran')
    required final List<ExpenseCategoryStatModel> statistikPengeluaran,
    @JsonKey(name: 'ringkasan_transaksi')
    required final List<RecentTransactionModel> ringkasanTransaksi,
  }) : _grafikBulanan = grafikBulanan,
       _grafikHarian = grafikHarian,
       _statistikPengeluaran = statistikPengeluaran,
       _ringkasanTransaksi = ringkasanTransaksi;

  factory _$DashboardModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$DashboardModelImplFromJson(json);

  @override
  @JsonKey(name: 'total_saldo')
  final double totalSaldo;
  @override
  @JsonKey(name: 'total_pemasukan')
  final double totalPemasukan;
  @override
  @JsonKey(name: 'total_pengeluaran')
  final double totalPengeluaran;
  @override
  @JsonKey(name: 'budget_bulan')
  final double budgetBulan;
  @override
  @JsonKey(name: 'sisa_budget')
  final double sisaBudget;
  final List<ChartDataPointModel> _grafikBulanan;
  @override
  @JsonKey(name: 'grafik_bulanan')
  List<ChartDataPointModel> get grafikBulanan {
    if (_grafikBulanan is EqualUnmodifiableListView) return _grafikBulanan;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_grafikBulanan);
  }

  final List<ChartDataPointModel> _grafikHarian;
  @override
  @JsonKey(name: 'grafik_harian')
  List<ChartDataPointModel> get grafikHarian {
    if (_grafikHarian is EqualUnmodifiableListView) return _grafikHarian;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_grafikHarian);
  }

  final List<ExpenseCategoryStatModel> _statistikPengeluaran;
  @override
  @JsonKey(name: 'statistik_pengeluaran')
  List<ExpenseCategoryStatModel> get statistikPengeluaran {
    if (_statistikPengeluaran is EqualUnmodifiableListView)
      return _statistikPengeluaran;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_statistikPengeluaran);
  }

  final List<RecentTransactionModel> _ringkasanTransaksi;
  @override
  @JsonKey(name: 'ringkasan_transaksi')
  List<RecentTransactionModel> get ringkasanTransaksi {
    if (_ringkasanTransaksi is EqualUnmodifiableListView)
      return _ringkasanTransaksi;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_ringkasanTransaksi);
  }

  @override
  String toString() {
    return 'DashboardModel(totalSaldo: $totalSaldo, totalPemasukan: $totalPemasukan, totalPengeluaran: $totalPengeluaran, budgetBulan: $budgetBulan, sisaBudget: $sisaBudget, grafikBulanan: $grafikBulanan, grafikHarian: $grafikHarian, statistikPengeluaran: $statistikPengeluaran, ringkasanTransaksi: $ringkasanTransaksi)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DashboardModelImpl &&
            (identical(other.totalSaldo, totalSaldo) ||
                other.totalSaldo == totalSaldo) &&
            (identical(other.totalPemasukan, totalPemasukan) ||
                other.totalPemasukan == totalPemasukan) &&
            (identical(other.totalPengeluaran, totalPengeluaran) ||
                other.totalPengeluaran == totalPengeluaran) &&
            (identical(other.budgetBulan, budgetBulan) ||
                other.budgetBulan == budgetBulan) &&
            (identical(other.sisaBudget, sisaBudget) ||
                other.sisaBudget == sisaBudget) &&
            const DeepCollectionEquality().equals(
              other._grafikBulanan,
              _grafikBulanan,
            ) &&
            const DeepCollectionEquality().equals(
              other._grafikHarian,
              _grafikHarian,
            ) &&
            const DeepCollectionEquality().equals(
              other._statistikPengeluaran,
              _statistikPengeluaran,
            ) &&
            const DeepCollectionEquality().equals(
              other._ringkasanTransaksi,
              _ringkasanTransaksi,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    totalSaldo,
    totalPemasukan,
    totalPengeluaran,
    budgetBulan,
    sisaBudget,
    const DeepCollectionEquality().hash(_grafikBulanan),
    const DeepCollectionEquality().hash(_grafikHarian),
    const DeepCollectionEquality().hash(_statistikPengeluaran),
    const DeepCollectionEquality().hash(_ringkasanTransaksi),
  );

  /// Create a copy of DashboardModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DashboardModelImplCopyWith<_$DashboardModelImpl> get copyWith =>
      __$$DashboardModelImplCopyWithImpl<_$DashboardModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$DashboardModelImplToJson(this);
  }
}

abstract class _DashboardModel implements DashboardModel {
  const factory _DashboardModel({
    @JsonKey(name: 'total_saldo') required final double totalSaldo,
    @JsonKey(name: 'total_pemasukan') required final double totalPemasukan,
    @JsonKey(name: 'total_pengeluaran') required final double totalPengeluaran,
    @JsonKey(name: 'budget_bulan') required final double budgetBulan,
    @JsonKey(name: 'sisa_budget') required final double sisaBudget,
    @JsonKey(name: 'grafik_bulanan')
    required final List<ChartDataPointModel> grafikBulanan,
    @JsonKey(name: 'grafik_harian')
    required final List<ChartDataPointModel> grafikHarian,
    @JsonKey(name: 'statistik_pengeluaran')
    required final List<ExpenseCategoryStatModel> statistikPengeluaran,
    @JsonKey(name: 'ringkasan_transaksi')
    required final List<RecentTransactionModel> ringkasanTransaksi,
  }) = _$DashboardModelImpl;

  factory _DashboardModel.fromJson(Map<String, dynamic> json) =
      _$DashboardModelImpl.fromJson;

  @override
  @JsonKey(name: 'total_saldo')
  double get totalSaldo;
  @override
  @JsonKey(name: 'total_pemasukan')
  double get totalPemasukan;
  @override
  @JsonKey(name: 'total_pengeluaran')
  double get totalPengeluaran;
  @override
  @JsonKey(name: 'budget_bulan')
  double get budgetBulan;
  @override
  @JsonKey(name: 'sisa_budget')
  double get sisaBudget;
  @override
  @JsonKey(name: 'grafik_bulanan')
  List<ChartDataPointModel> get grafikBulanan;
  @override
  @JsonKey(name: 'grafik_harian')
  List<ChartDataPointModel> get grafikHarian;
  @override
  @JsonKey(name: 'statistik_pengeluaran')
  List<ExpenseCategoryStatModel> get statistikPengeluaran;
  @override
  @JsonKey(name: 'ringkasan_transaksi')
  List<RecentTransactionModel> get ringkasanTransaksi;

  /// Create a copy of DashboardModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DashboardModelImplCopyWith<_$DashboardModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
