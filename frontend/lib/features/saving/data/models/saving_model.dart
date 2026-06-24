import 'package:freezed_annotation/freezed_annotation.dart';

part 'saving_model.freezed.dart';
part 'saving_model.g.dart';

@freezed
class SavingModel with _$SavingModel {
  const factory SavingModel({
    required int id,
    @JsonKey(name: 'user_id') required int userID,
    @JsonKey(name: 'nama_target') required String namaTarget,
    @JsonKey(name: 'target_nominal') required double targetNominal,
    required double terkumpul,
    required DateTime deadline,
    required double progress,
  }) = _SavingModel;

  factory SavingModel.fromJson(Map<String, dynamic> json) => _$SavingModelFromJson(json);
}
