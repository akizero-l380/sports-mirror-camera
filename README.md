# Video Editor App

Flutter製の動画編集・比較アプリ

## 機能

1. **動画撮影** - カメラで動画を撮影（音声なし）
2. **プレビュー** - 撮影した動画をすぐに再生
3. **クリップ** - タイムラインの一部を選択して別ファイルに書き出し
4. **2動画比較** - 2つの動画を横に並べて別々に再生（シークバー、再生範囲指定可能）
5. **再生速度変更** - 0.25～4倍まで調整可能
6. **オーバーレイモード** - 2つの動画を重ね合わせて再生（アルファブレンド対応）

## 対応デバイス

- iPhone
- iPad
- Androidスマホ
- Androidタブレット
- Kindle Fireタブレット

## セットアップ

```bash
# 依存関係のインストール
flutter pub get

# 実行
flutter run
```

## Android設定

`android/app/build.gradle` で以下を確認：
- minSdkVersion: 24以上
- compileSdkVersion: 33以上

## iOS設定

- iOS 12.0以上が必要
- Info.plistにカメラ権限の説明が追加済み

## 使用パッケージ

- `camera` - カメラ撮影
- `video_player` - 動画再生
- `ffmpeg_kit_flutter` - 動画編集（クリップ書き出し）
- `path_provider` - ファイル管理
- `permission_handler` - 権限管理
