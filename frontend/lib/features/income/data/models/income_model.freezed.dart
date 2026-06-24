// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'income_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

IncomeModel _$IncomeModelFromJson(Map<String, dynamic> json) {
  return _IncomeModel.fromJson(json);
}

/// @nodoc
mixin _$IncomeModel {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  int get userID => throw _privateConstructorUsedError;
  CategoryModel get category => throw _privateConstructorUsedError;
  double get nominal => throw _privateConstructorUsedError;
  DateTime get tanggal => throw _privateConstructorUsedError;
  String get catatan => throw _privateConstructorUsedError;

  /// Serializes this IncomeModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of IncomeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $IncomeModelCopyWith<IncomeModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $IncomeModelCopyWith<$Res> {
  factory $IncomeModelCopyWith(
    IncomeModel value,
    $Res Function(IncomeModel) then,
  ) = _$IncomeModelCopyWithImpl<$Res, IncomeModel>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    CategoryModel category,
    double nominal,
    DateTime tanggal,
    String catatan,
  });

  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class _$IncomeModelCopyWithImpl<$Res, $Val extends IncomeModel>
    implements $IncomeModelCopyWith<$Res> {
  _$IncomeModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of IncomeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? category = null,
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

  /// Create a copy of IncomeModel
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
abstract class _$$IncomeModelImplCopyWith<$Res>
    implements $IncomeModelCopyWith<$Res> {
  factory _$$IncomeModelImplCopyWith(
    _$IncomeModelImpl value,
    $Res Function(_$IncomeModelImpl) then,
  ) = __$$IncomeModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    CategoryModel category,
    double nominal,
    DateTime tanggal,
    String catatan,
  });

  @override
  $CategoryModelCopyWith<$Res> get category;
}

/// @nodoc
class __$$IncomeModelImplCopyWithImpl<$Res>
    extends _$IncomeModelCopyWithImpl<$Res, _$IncomeModelImpl>
    implements _$$IncomeModelImplCopyWith<$Res> {
  __$$IncomeModelImplCopyWithImpl(
    _$IncomeModelImpl _value,
    $Res Function(_$IncomeModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of IncomeModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? category = null,
    Object? nominal = null,
    Object? tanggal = null,
    Object? catatan = null,
  }) {
    return _then(
      _$IncomeModelImpl(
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
class _$IncomeModelImpl implements _IncomeModel {
  const _$IncomeModelImpl({
    required this.id,
    @JsonKey(name: 'user_id') required this.userID,
    required this.category,
    required this.nominal,
    required this.tanggal,
    required this.catatan,
  });

  factory _$IncomeModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$IncomeModelImplFromJson(json);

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
  final DateTime tanggal;
  @override
  final String catatan;

  @override
  String toString() {
    return 'IncomeModel(id: $id, userID: $userID, category: $category, nominal: $nominal, tanggal: $tanggal, catatan: $catatan)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$IncomeModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userID, userID) || other.userID == userID) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.nominal, nominal) || other.nominal == nominal) &&
            (identical(other.tanggal, tanggal) || other.tanggal == tanggal) &&
            (identical(other.catatan, catatan) || other.catatan == catatan));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, id, userID, category, nominal, tanggal, catatan);

  /// Create a copy of IncomeModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$IncomeModelImplCopyWith<_$IncomeModelImpl> get copyWith =>
      __$$IncomeModelImplCopyWithImpl<_$IncomeModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$IncomeModelImplToJson(this);
  }
}

abstract class _IncomeModel implements IncomeModel {
  const factory _IncomeModel({
    required final int id,
    @JsonKey(name: 'user_id') required final int userID,
    required final CategoryModel category,
    required final double nominal,
    required final DateTime tanggal,
    required final String catatan,
  }) = _$IncomeModelImpl;

  factory _IncomeModel.fromJson(Map<String, dynamic> json) =
      _$IncomeModelImpl.fromJson;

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
  DateTime get tanggal;
  @override
  String get catatan;

  /// Create a copy of IncomeModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$IncomeModelImplCopyWith<_$IncomeModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
