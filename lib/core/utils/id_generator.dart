/// Mock Repository向けの簡易的な一意ID生成。
///
/// Firestore接続後はドキュメントIDの自動採番に置き換える想定。
String generateId(String prefix) {
  return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
}
