import 'package:freezed_annotation/freezed_annotation.dart';

part 'clip_model.freezed.dart';
part 'clip_model.g.dart';

@freezed
abstract class ClipModel with _$ClipModel {
  const factory ClipModel({
    required String id,
    required String pageId,
    required String title,
    String? comment,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ClipModel;

  factory ClipModel.fromJson(Map<String, dynamic> json) =>
      _$ClipModelFromJson(json);
}
