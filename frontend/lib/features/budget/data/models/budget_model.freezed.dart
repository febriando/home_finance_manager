// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

BudgetModel _$BudgetModelFromJson(Map<String, dynamic> json) {
  return _BudgetModel.fromJson(json);
}

/// @nodoc
mixin _$BudgetModel {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  int get userID => throw _privateConstructorUsedError;
  CategoryModel get category => throw _privateConstructorUsedError;
  double get nominal => throw _privateConstructorUsedError;
  int get bulan => throw _privateConstructorUsedError;
  int get tahun => throw _privateConstructorUsedError;

  /// Serializes this BudgetModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BudgetModelCopyWith<BudgetModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetModelCopyWith<$Res> {
  factory $BudgetModelCopyWith(
    BudgetModel value,
    $Res Function(BudgetModel) then,
  ) = _$BudgetModelCopyWithImpl<$Res, BudgetModel>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    CategoryModel category,
    double nominal,
    int bulan,
    int tahun,
  });

  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class _$BudgetModelCopyWithImpl<$Res, $Val extends BudgetModel>
    implements $BudgetModelCopyWith<$Res> {
  _$BudgetModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? category = null,
    Object? nominal = null,
    Object? bulan = null,
    Object? tahun = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as int,
            userID: null == userID
                ? _value.userID
                : userID // ignore: cast_nullable_to_non_nullable
                      as int,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as CategoryModel,
            nominal: null == nominal
                ? _value.nominal
                : nominal // ignore: cast_nullable_to_non_nullable
                      as double,
            bulan: null == bulan
                ? _value.bulan
                : bulan // ignore: cast_nullable_to_non_nullable
                      as int,
            tahun: null == tahun
                ? _value.tahun
                : tahun // ignore: cast_nullable_to_non_nullable
                      as int,
          )
          as $Val,
    );
  }

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryModelCopyWith<$Res> get category {
    return $CategoryModelCopyWith<$Res>(_value.category, (value) {
      return _then(_value.copyWith(category: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BudgetModelImplCopyWith<$Res>
    implements $BudgetModelCopyWith<$Res> {
  factory _$$BudgetModelImplCopyWith(
    _$BudgetModelImpl value,
    $Res Function(_$BudgetModelImpl) then,
  ) = __$$BudgetModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    CategoryModel category,
    double nominal,
    int bulan,
    int tahun,
  });

  @override
  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class __$$BudgetModelImplCopyWithImpl<$Res>
    extends _$BudgetModelCopyWithImpl<$Res, _$BudgetModelImpl>
    implements _$$BudgetModelImplCopyWith<$Res> {
  __$$BudgetModelImplCopyWithImpl(
    _$BudgetModelImpl _value,
    $Res Function(_$BudgetModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? category = null,
    Object? nominal = null,
    Object? bulan = null,
    Object? tahun = null,
  }) {
    return _then(
      _$BudgetModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        userID: null == userID
            ? _value.userID
            : userID // ignore: cast_nullable_to_non_nullable
                  as int,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as CategoryModel,
        nominal: null == nominal
            ? _value.nominal
            : nominal // ignore: cast_nullable_to_non_nullable
                  as double,
        bulan: null == bulan
            ? _value.bulan
            : bulan // ignore: cast_nullable_to_non_nullable
                  as int,
        tahun: null == tahun
            ? _value.tahun
            : tahun // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BudgetModelImpl implements _BudgetModel {
  const _$BudgetModelImpl({
    required this.id,
    @JsonKey(name: 'user_id') required this.userID,
    required this.category,
    required this.nominal,
    required this.bulan,
    required this.tahun,
  });

  factory _$BudgetModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BudgetModelImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'user_id')
  final int userID;
  @override
  final CategoryModel category;
  @override
  final double nominal;
  @override
  final int bulan;
  @override
  final int tahun;

  @override
  String toString() {
    return 'BudgetModel(id: $id, userID: $userID, category: $category, nominal: $nominal, bulan: $bulan, tahun: $tahun)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userID, userID) || other.userID == userID) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.nominal, nominal) || other.nominal == nominal) &&
            (identical(other.bulan, bulan) || other.bulan == bulan) &&
            (identical(other.tahun, tahun) || other.tahun == tahun));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, userID, category, nominal, bulan, tahun);

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetModelImplCopyWith<_$BudgetModelImpl> get copyWith =>
      __$$BudgetModelImplCopyWithImpl<_$BudgetModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$BudgetModelImplToJson(this);
  }
}

abstract class _BudgetModel implements BudgetModel {
  const factory _BudgetModel({
    required final int id,
    @JsonKey(name: 'user_id') required final int userID,
    required final CategoryModel category,
    required final double nominal,
    required final int bulan,
    required final int tahun,
  }) = _$BudgetModelImpl;

  factory _BudgetModel.fromJson(Map<String, dynamic> json) =
      _$BudgetModelImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'user_id')
  int get userID;
  @override
  CategoryModel get category;
  @override
  double get nominal;
  @override
  int get bulan;
  @override
  int get tahun;

  /// Create a copy of BudgetModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BudgetModelImplCopyWith<_$BudgetModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

BudgetProgressModel _$BudgetProgressModelFromJson(Map<String, dynamic> json) {
  return _BudgetProgressModel.fromJson(json);
}

/// @nodoc
mixin _$BudgetProgressModel {
  @JsonKey(name: 'category_id')
  int get categoryID => throw _privateConstructorUsedError;
  CategoryModel get category => throw _privateConstructorUsedError;
  double get limit => throw _privateConstructorUsedError;
  double get spent => throw _privateConstructorUsedError;
  double get remaining => throw _privateConstructorUsedError;
  double get progress => throw _privateConstructorUsedError;

  /// Serializes this BudgetProgressModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $BudgetProgressModelCopyWith<BudgetProgressModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $BudgetProgressModelCopyWith<$Res> {
  factory $BudgetProgressModelCopyWith(
    BudgetProgressModel value,
    $Res Function(BudgetProgressModel) then,
  ) = _$BudgetProgressModelCopyWithImpl<$Res, BudgetProgressModel>;
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryID,
    CategoryModel category,
    double limit,
    double spent,
    double remaining,
    double progress,
  });

  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class _$BudgetProgressModelCopyWithImpl<$Res, $Val extends BudgetProgressModel>
    implements $BudgetProgressModelCopyWith<$Res> {
  _$BudgetProgressModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryID = null,
    Object? category = null,
    Object? limit = null,
    Object? spent = null,
    Object? remaining = null,
    Object? progress = null,
  }) {
    return _then(
      _value.copyWith(
            categoryID: null == categoryID
                ? _value.categoryID
                : categoryID // ignore: cast_nullable_to_non_nullable
                      as int,
            category: null == category
                ? _value.category
                : category // ignore: cast_nullable_to_non_nullable
                      as CategoryModel,
            limit: null == limit
                ? _value.limit
                : limit // ignore: cast_nullable_to_non_nullable
                      as double,
            spent: null == spent
                ? _value.spent
                : spent // ignore: cast_nullable_to_non_nullable
                      as double,
            remaining: null == remaining
                ? _value.remaining
                : remaining // ignore: cast_nullable_to_non_nullable
                      as double,
            progress: null == progress
                ? _value.progress
                : progress // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CategoryModelCopyWith<$Res> get category {
    return $CategoryModelCopyWith<$Res>(_value.category, (value) {
      return _then(_value.copyWith(category: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$BudgetProgressModelImplCopyWith<$Res>
    implements $BudgetProgressModelCopyWith<$Res> {
  factory _$$BudgetProgressModelImplCopyWith(
    _$BudgetProgressModelImpl value,
    $Res Function(_$BudgetProgressModelImpl) then,
  ) = __$$BudgetProgressModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    @JsonKey(name: 'category_id') int categoryID,
    CategoryModel category,
    double limit,
    double spent,
    double remaining,
    double progress,
  });

  @override
  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class __$$BudgetProgressModelImplCopyWithImpl<$Res>
    extends _$BudgetProgressModelCopyWithImpl<$Res, _$BudgetProgressModelImpl>
    implements _$$BudgetProgressModelImplCopyWith<$Res> {
  __$$BudgetProgressModelImplCopyWithImpl(
    _$BudgetProgressModelImpl _value,
    $Res Function(_$BudgetProgressModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? categoryID = null,
    Object? category = null,
    Object? limit = null,
    Object? spent = null,
    Object? remaining = null,
    Object? progress = null,
  }) {
    return _then(
      _$BudgetProgressModelImpl(
        categoryID: null == categoryID
            ? _value.categoryID
            : categoryID // ignore: cast_nullable_to_non_nullable
                  as int,
        category: null == category
            ? _value.category
            : category // ignore: cast_nullable_to_non_nullable
                  as CategoryModel,
        limit: null == limit
            ? _value.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as double,
        spent: null == spent
            ? _value.spent
            : spent // ignore: cast_nullable_to_non_nullable
                  as double,
        remaining: null == remaining
            ? _value.remaining
            : remaining // ignore: cast_nullable_to_non_nullable
                  as double,
        progress: null == progress
            ? _value.progress
            : progress // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$BudgetProgressModelImpl implements _BudgetProgressModel {
  const _$BudgetProgressModelImpl({
    @JsonKey(name: 'category_id') required this.categoryID,
    required this.category,
    required this.limit,
    required this.spent,
    required this.remaining,
    required this.progress,
  });

  factory _$BudgetProgressModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$BudgetProgressModelImplFromJson(json);

  @override
  @JsonKey(name: 'category_id')
  final int categoryID;
  @override
  final CategoryModel category;
  @override
  final double limit;
  @override
  final double spent;
  @override
  final double remaining;
  @override
  final double progress;

  @override
  String toString() {
    return 'BudgetProgressModel(categoryID: $categoryID, category: $category, limit: $limit, spent: $spent, remaining: $remaining, progress: $progress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$BudgetProgressModelImpl &&
            (identical(other.categoryID, categoryID) ||
                other.categoryID == categoryID) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.limit, limit) || other.limit == limit) &&
            (identical(other.spent, spent) || other.spent == spent) &&
            (identical(other.remaining, remaining) ||
                other.remaining == remaining) &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    categoryID,
    category,
    limit,
    spent,
    remaining,
    progress,
  );

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$BudgetProgressModelImplCopyWith<_$BudgetProgressModelImpl> get copyWith =>
      __$$BudgetProgressModelImplCopyWithImpl<_$BudgetProgressModelImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$BudgetProgressModelImplToJson(this);
  }
}

abstract class _BudgetProgressModel implements BudgetProgressModel {
  const factory _BudgetProgressModel({
    @JsonKey(name: 'category_id') required final int categoryID,
    required final CategoryModel category,
    required final double limit,
    required final double spent,
    required final double remaining,
    required final double progress,
  }) = _$BudgetProgressModelImpl;

  factory _BudgetProgressModel.fromJson(Map<String, dynamic> json) =
      _$BudgetProgressModelImpl.fromJson;

  @override
  @JsonKey(name: 'category_id')
  int get categoryID;
  @override
  CategoryModel get category;
  @override
  double get limit;
  @override
  double get spent;
  @override
  double get remaining;
  @override
  double get progress;

  /// Create a copy of BudgetProgressModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$BudgetProgressModelImplCopyWith<_$BudgetProgressModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
