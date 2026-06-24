// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saving_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

SavingModel _$SavingModelFromJson(Map<String, dynamic> json) {
  return _SavingModel.fromJson(json);
}

/// @nodoc
mixin _$SavingModel {
  int get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'user_id')
  int get userID => throw _privateConstructorUsedError;
  @JsonKey(name: 'nama_target')
  String get namaTarget => throw _privateConstructorUsedError;
  @JsonKey(name: 'target_nominal')
  double get targetNominal => throw _privateConstructorUsedError;
  double get terkumpul => throw _privateConstructorUsedError;
  DateTime get deadline => throw _privateConstructorUsedError;
  double get progress => throw _privateConstructorUsedError;

  /// Serializes this SavingModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of SavingModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $SavingModelCopyWith<SavingModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SavingModelCopyWith<$Res> {
  factory $SavingModelCopyWith(
    SavingModel value,
    $Res Function(SavingModel) then,
  ) = _$SavingModelCopyWithImpl<$Res, SavingModel>;
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    @JsonKey(name: 'nama_target') String namaTarget,
    @JsonKey(name: 'target_nominal') double targetNominal,
    double terkumpul,
    DateTime deadline,
    double progress,
  });
}

/// @nodoc
class _$SavingModelCopyWithImpl<$Res, $Val extends SavingModel>
    implements $SavingModelCopyWith<$Res> {
  _$SavingModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of SavingModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? namaTarget = null,
    Object? targetNominal = null,
    Object? terkumpul = null,
    Object? deadline = null,
    Object? progress = null,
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
            namaTarget: null == namaTarget
                ? _value.namaTarget
                : namaTarget // ignore: cast_nullable_to_non_nullable
                      as String,
            targetNominal: null == targetNominal
                ? _value.targetNominal
                : targetNominal // ignore: cast_nullable_to_non_nullable
                      as double,
            terkumpul: null == terkumpul
                ? _value.terkumpul
                : terkumpul // ignore: cast_nullable_to_non_nullable
                      as double,
            deadline: null == deadline
                ? _value.deadline
                : deadline // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            progress: null == progress
                ? _value.progress
                : progress // ignore: cast_nullable_to_non_nullable
                      as double,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$SavingModelImplCopyWith<$Res>
    implements $SavingModelCopyWith<$Res> {
  factory _$$SavingModelImplCopyWith(
    _$SavingModelImpl value,
    $Res Function(_$SavingModelImpl) then,
  ) = __$$SavingModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int id,
    @JsonKey(name: 'user_id') int userID,
    @JsonKey(name: 'nama_target') String namaTarget,
    @JsonKey(name: 'target_nominal') double targetNominal,
    double terkumpul,
    DateTime deadline,
    double progress,
  });
}

/// @nodoc
class __$$SavingModelImplCopyWithImpl<$Res>
    extends _$SavingModelCopyWithImpl<$Res, _$SavingModelImpl>
    implements _$$SavingModelImplCopyWith<$Res> {
  __$$SavingModelImplCopyWithImpl(
    _$SavingModelImpl _value,
    $Res Function(_$SavingModelImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of SavingModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userID = null,
    Object? namaTarget = null,
    Object? targetNominal = null,
    Object? terkumpul = null,
    Object? deadline = null,
    Object? progress = null,
  }) {
    return _then(
      _$SavingModelImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as int,
        userID: null == userID
            ? _value.userID
            : userID // ignore: cast_nullable_to_non_nullable
                  as int,
        namaTarget: null == namaTarget
            ? _value.namaTarget
            : namaTarget // ignore: cast_nullable_to_non_nullable
                  as String,
        targetNominal: null == targetNominal
            ? _value.targetNominal
            : targetNominal // ignore: cast_nullable_to_non_nullable
                  as double,
        terkumpul: null == terkumpul
            ? _value.terkumpul
            : terkumpul // ignore: cast_nullable_to_non_nullable
                  as double,
        deadline: null == deadline
            ? _value.deadline
            : deadline // ignore: cast_nullable_to_non_nullable
                  as DateTime,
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
class _$SavingModelImpl implements _SavingModel {
  const _$SavingModelImpl({
    required this.id,
    @JsonKey(name: 'user_id') required this.userID,
    @JsonKey(name: 'nama_target') required this.namaTarget,
    @JsonKey(name: 'target_nominal') required this.targetNominal,
    required this.terkumpul,
    required this.deadline,
    required this.progress,
  });

  factory _$SavingModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$SavingModelImplFromJson(json);

  @override
  final int id;
  @override
  @JsonKey(name: 'user_id')
  final int userID;
  @override
  @JsonKey(name: 'nama_target')
  final String namaTarget;
  @override
  @JsonKey(name: 'target_nominal')
  final double targetNominal;
  @override
  final double terkumpul;
  @override
  final DateTime deadline;
  @override
  final double progress;

  @override
  String toString() {
    return 'SavingModel(id: $id, userID: $userID, namaTarget: $namaTarget, targetNominal: $targetNominal, terkumpul: $terkumpul, deadline: $deadline, progress: $progress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SavingModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userID, userID) || other.userID == userID) &&
            (identical(other.namaTarget, namaTarget) ||
                other.namaTarget == namaTarget) &&
            (identical(other.targetNominal, targetNominal) ||
                other.targetNominal == targetNominal) &&
            (identical(other.terkumpul, terkumpul) ||
                other.terkumpul == terkumpul) &&
            (identical(other.deadline, deadline) ||
                other.deadline == deadline) &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    userID,
    namaTarget,
    targetNominal,
    terkumpul,
    deadline,
    progress,
  );

  /// Create a copy of SavingModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SavingModelImplCopyWith<_$SavingModelImpl> get copyWith =>
      __$$SavingModelImplCopyWithImpl<_$SavingModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SavingModelImplToJson(this);
  }
}

abstract class _SavingModel implements SavingModel {
  const factory _SavingModel({
    required final int id,
    @JsonKey(name: 'user_id') required final int userID,
    @JsonKey(name: 'nama_target') required final String namaTarget,
    @JsonKey(name: 'target_nominal') required final double targetNominal,
    required final double terkumpul,
    required final DateTime deadline,
    required final double progress,
  }) = _$SavingModelImpl;

  factory _SavingModel.fromJson(Map<String, dynamic> json) =
      _$SavingModelImpl.fromJson;

  @override
  int get id;
  @override
  @JsonKey(name: 'user_id')
  int get userID;
  @override
  @JsonKey(name: 'nama_target')
  String get namaTarget;
  @override
  @JsonKey(name: 'target_nominal')
  double get targetNominal;
  @override
  double get terkumpul;
  @override
  DateTime get deadline;
  @override
  double get progress;

  /// Create a copy of SavingModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SavingModelImplCopyWith<_$SavingModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
