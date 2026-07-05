# デプロイ手順（Firebase Hosting）

Jam PasteはFirebase Hostingにデプロイする。ハッシュなしのパス形式URL
（`/share/:shareId`など）を使うため、`firebase.json`の`hosting.rewrites`で
全パスを`index.html`にフォールバックさせている（`main.dart`の
`usePathUrlStrategy()`とセットで必要な設定）。

## 前提

- Firebase CLIがインストール済みで、`firebase login`でログイン済みであること
- このプロジェクト用のFirebaseプロジェクト（`jam-paste`）に対して
  `firebase use`でプロジェクトが選択されていること

## 手順

1. Web向けにリリースビルドする

   ```sh
   flutter build web --release
   ```

2. Firebase Hostingにデプロイする

   ```sh
   firebase deploy --only hosting
   ```

デプロイ対象は`firebase.json`の`hosting.public`（`build/web`）配下。
Firestoreのルール（`firestore.rules`）を一緒に反映したい場合は
`firebase deploy --only hosting,firestore:rules`を使う。
