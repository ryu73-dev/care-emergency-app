# care_emergency_app

Flutter + Firebase で構築する介護施設向け非常時連絡アプリの初期実装です。

## 実装済み機能
- 緊急連絡の一斉配信（優先度: 至急/重要/通常）
- 職員の安否確認（出勤可 / 出勤不可）
- 施設被害状況の投稿（写真添付）
- ライフライン状況共有
- 部署別連絡（厨房 / 介護 / 事務）
- 既読確認
- マニュアルや連絡先の固定表示

## Firestore コレクション
- users
- alerts
- safety_checks
- damage_reports
- manuals

すべてのデータに `facilityId` を持たせ、将来の複数施設対応を想定。
初期施設は `ケアハウス山科` (`carehouse_yamashina`)。

## セットアップ
1. Flutter SDK をインストール
2. Firebase プロジェクトを作成し、`flutterfire configure` を実行
3. `lib/firebase_options.dart` を生成
4. `flutter pub get`
5. `flutter run`
