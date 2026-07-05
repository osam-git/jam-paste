import 'package:cloud_firestore/cloud_firestore.dart';

/// モデルのtoJson()/fromJson()とFirestoreのドキュメントデータとの間で、
/// DateTime⇄Timestampの相互変換を行うヘルパー。
///
/// freezed/json_serializableが生成するtoJson()/fromJson()は、DateTimeを
/// ISO8601文字列として扱う（例: `2026-01-01T00:00:00.000`）。Firestoreは
/// DateTime/文字列をそのまま保存することもできるが、範囲クエリや
/// ソートを正しく行うにはネイティブの[Timestamp]型で保存する必要がある。
/// そのため、書き込み前後でこのヘルパーを使い相互変換する。

/// toJson()の結果のうち、[dateTimeKeys] に指定したキー（ISO8601文字列）を
/// Firestore書き込み用の[Timestamp]に変換する。
Map<String, dynamic> convertDateTimesToTimestamps(
  Map<String, dynamic> json,
  List<String> dateTimeKeys,
) {
  final result = Map<String, dynamic>.from(json);
  for (final key in dateTimeKeys) {
    final value = result[key];
    if (value is String) {
      result[key] = Timestamp.fromDate(DateTime.parse(value));
    }
  }
  return result;
}

/// Firestoreから読み込んだドキュメントデータのうち、[dateTimeKeys] に
/// 指定したキー（[Timestamp]）を、fromJson()が期待するISO8601文字列に
/// 変換する。
Map<String, dynamic> convertTimestampsToDateTimes(
  Map<String, dynamic> json,
  List<String> dateTimeKeys,
) {
  final result = Map<String, dynamic>.from(json);
  for (final key in dateTimeKeys) {
    final value = result[key];
    if (value is Timestamp) {
      result[key] = value.toDate().toIso8601String();
    }
  }
  return result;
}
