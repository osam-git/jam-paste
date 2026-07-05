// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'page_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PageModel _$PageModelFromJson(Map<String, dynamic> json) => _PageModel(
  id: json['id'] as String,
  folderId: json['folderId'] as String,
  title: json['title'] as String,
  order: (json['order'] as num).toInt(),
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PageModelToJson(_PageModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'folderId': instance.folderId,
      'title': instance.title,
      'order': instance.order,
      'createdAt': instance.createdAt.toIso8601String(),
    };
