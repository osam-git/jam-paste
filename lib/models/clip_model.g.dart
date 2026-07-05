// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clip_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ClipModel _$ClipModelFromJson(Map<String, dynamic> json) => _ClipModel(
  id: json['id'] as String,
  pageId: json['pageId'] as String,
  title: json['title'] as String,
  comment: json['comment'] as String?,
  content: json['content'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ClipModelToJson(_ClipModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pageId': instance.pageId,
      'title': instance.title,
      'comment': instance.comment,
      'content': instance.content,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
