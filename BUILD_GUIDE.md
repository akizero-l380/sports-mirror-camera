# ビルドガイド - 詳細版

## 目次
1. [iOS App Store向けビルド](#ios-app-store向けビルド)
2. [Android Google Play向けビルド](#android-google-play向けビルド)
3. [Android Amazon Appstore向けビルド](#android-amazon-appstore向けビルド)

---

## iOS App Store向けビルド

### 事前準備

1. **Apple Developer Program に登録**
   - https://developer.apple.com/programs/
   - 年間 $99 必要
   - 登録完了まで1-2日かかる場合あり

2. **必要な環境**
   - Mac（macOS 12以上推奨）
   - Xcode 14以上
   - CocoaPods（`sudo gem install cocoapods`）

### ステップ1: プロジェクト設定

1. **Bundle Identifier を変更**

`ios/Runner.xcodeproj/project.pbxproj` または Xcode で：
```
com.yourcompany.videoeditor
```

2. **アプリ名を変更**

`ios/Runner/Info.plist`:
```xml
<key>CFBundleDisplayName</key>
<string>あなたのアプリ名</string>
```

3. **バージョン設定**

`pubspec.yaml`:
```yaml
version: 1.0.0+1  # 1.0.0 = バージョン名, 1 = ビルド番号
```

### ステップ2: Xcode設定

```bash
# Xcodeでプロジェクトを開く
open ios/Runner.xcworkspace
```

Xcode内で：
1. **Runner** を選択
2. **Signing & Capabilities** タブ
3. **Team** を選択（Apple Developer アカウント）
4. **Bundle Identifier** を確認
5. **Automatically manage signing** にチェック

### ステップ3: App Store Connect 設定

1. https://appstoreconnect.apple.com/ にアクセス
2. **マイApp** > **+** > **新規App**
3. 必要情報を入力：
   - プラットフォーム: iOS
   - 名前: アプリ名
   - 言語: 日本語
   - Bundle ID: 先ほど設定したもの
   - SKU: 任意の識別子

### ステップ4: ビルド

```bash
# リリースビルド
flutter build ios --release

# または IPAファイル作成
flutter build ipa
```

### ステップ5: アップロード

**方法1: Xcode から**
1. Xcode > Product > Archive
2. アーカイブ完了後、Organizer が開く
3. **Distribute App** をクリック
4. **App Store Connect** を選択
5. **Upload** を選択
6. 署名オプションを確認して **Upload**

**方法2: Transporter アプリ**
1. Mac App Store から Transporter をダウンロード
2. `build/ios/ipa/*.ipa` をドラッグ&ドロップ
3. **配信** をクリック

### ステップ6: App Store Connect で審査申請

1. App Store Connect でアプリを開く
2. スクリーンショット追加（必須）
   - iPhone: 6.7インチ、5.5インチ
   - iPad: 12.9インチ（iPad対応の場合）
3. 説明文、キーワード、カテゴリを入力
4. プライバシーポリシーURL（必須）
5. **審査に提出** をクリック

**審査期間:** 通常1-3日

---

## Android Google Play向けビルド

### 事前準備

1. **Google Play Console アカウント作成**
   - https://play.google.com/console
   - 初回登録料 $25（一度のみ）

2. **必要な環境**
   - Java JDK 8以上
   - Android Studio（推奨、必須ではない）

### ステップ1: 署名鍵の作成

```bash
# 署名鍵を生成
keytool -genkey -v -keystore ~/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias upload

# 質問に答える:
# - パスワード（2回）
# - 名前、組織名など
```

**重要:** この鍵とパスワードは絶対に失くさないこと！

### ステップ2: 鍵情報を設定

`android/key.properties` を作成：
```properties
storePassword=あなたのパスワード
keyPassword=あなたのパスワード
keyAlias=upload
storeFile=/Users/yourname/upload-keystore.jks
```

**注意:** `key.properties` は `.gitignore` に追加すること！

### ステップ3: build.gradle を更新

`android/app/build.gradle` を編集：

```gradle
// ファイルの先頭に追加
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    ...
    
    // defaultConfig の後に追加
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            // 難読化（オプション）
            minifyEnabled true
            shrinkResources true
        }
    }
}
```

### ステップ4: アプリ情報を更新

1. **Application ID を変更**

`android/app/build.gradle`:
```gradle
defaultConfig {
    applicationId "com.yourcompany.videoeditor"
    ...
}
```

2. **アプリ名を変更**

`android/app/src/main/AndroidManifest.xml`:
```xml
<application
    android:label="あなたのアプリ名"
    ...>
```

### ステップ5: App Bundle をビルド

```bash
# AAB（推奨形式）をビルド
flutter build appbundle --release

# 生成場所
# build/app/outputs/bundle/release/app-release.aab
```

**AAB vs APK:**
- AAB: Google Play推奨、サイズ最適化
- APK: 直接インストール可能

### ステップ6: Google Play Console にアップロード

1. https://play.google.com/console にアクセス
2. **アプリを作成** をクリック
3. 必要情報を入力：
   - アプリ名
   - デフォルト言語: 日本語
   - アプリまたはゲーム: アプリ
   - 無料または有料: 無料

4. **製品版** > **国/地域** を選択

5. **製品版** > **新しいリリースを作成**

6. **App Bundle をアップロード**
   - `app-release.aab` をドラッグ&ドロップ

7. **リリース情報を入力**
   - リリース名: 1.0.0
   - リリースノート

8. **ストアの設定** を完了：
   - アプリのカテゴリ
   - スクリーンショット（最低2枚）
   - アイコン（512x512px）
   - 説明文
   - プライバシーポリシー

9. **審査に提出**

**審査期間:** 通常数時間～数日

---

## Android Amazon Appstore向けビルド

### 事前準備

1. **Amazon Developer アカウント作成**
   - https://developer.amazon.com/
   - 無料

2. **Kindle Fire対応の確認**
   - Google Play Services を使用していないこと
   - 必要な権限が適切に設定されていること

### ステップ1: APKをビルド

```bash
# 単一APK（シンプル）
flutter build apk --release

# または分割APK（推奨、サイズ削減）
flutter build apk --split-per-abi --release
```

**分割APKの場合、以下が生成されます:**
- `app-armeabi-v7a-release.apk` (32bit ARM - 古いデバイス)
- `app-arm64-v8a-release.apk` (64bit ARM - 新しいデバイス)
- `app-x86_64-release.apk` (x86 - エミュレータ等)

### ステップ2: Kindle Fire特有の設定確認

`android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
    <!-- カメラ機能 -->
    <uses-feature 
        android:name="android.hardware.camera" 
        android:required="true" />
    
    <!-- タッチスクリーン（Kindle Fireは必須ではない） -->
    <uses-feature 
        android:name="android.hardware.touchscreen" 
        android:required="false" />
    
    <!-- Google Play Services を使用しない -->
    <!-- 以下のようなメタデータは削除 -->
    <!-- <meta-data android:name="com.google.android.gms.version" ... /> -->
    
    ...
</manifest>
```

### ステップ3: Amazon Developer Console にアップロード

1. https://developer.amazon.com/apps-and-games/console にアクセス

2. **Add a New App** をクリック

3. **Android** を選択

4. 基本情報を入力：
   - アプリタイトル
   - カテゴリ
   - 説明文

5. **Binary File(s)** タブ
   - APKファイルをアップロード
   - 分割APKの場合、すべてアップロード

6. **Images & Multimedia** タブ
   - アイコン（512x512px、1024x1024px）
   - スクリーンショット
     - Phone: 800x480 ~ 1920x1080
     - Tablet: 1280x800 ~ 2560x1600

7. **Content Rating** を選択

8. **Availability & Pricing**
   - 配信国を選択
   - 価格設定（無料/有料）

9. **Submit App** をクリック

### ステップ4: Kindle Fire実機テスト（推奨）

**テスト対象デバイス:**
- Fire HD 8 (2022)
- Fire HD 10 (2021)
- Fire 7 (2022)

**テスト方法:**
```bash
# デバイスを接続
adb devices

# APKをインストール
adb install build/app/outputs/flutter-apk/app-release.apk

# ログ確認
adb logcat | grep flutter
```

**よくある問題:**
- カメラ解像度の違い → `camera` パッケージが自動対応
- Google Play Services エラー → 依存パッケージを確認
- パフォーマンス問題 → 低スペックデバイスでテスト

### Amazon Appstore特有の注意点

1. **審査基準**
   - Google Playより厳しい場合あり
   - 特にプライバシー関連

2. **更新頻度**
   - Google Playと同時更新推奨
   - バージョン番号を統一

3. **収益化**
   - Amazon Coins対応
   - アプリ内課金はAmazon IAP SDK使用

---

## 共通: アイコン設定

### flutter_launcher_icons を使用（推奨）

1. **パッケージ追加**

`pubspec.yaml`:
```yaml
dev_dependencies:
  flutter_launcher_icons: ^0.13.1

flutter_launcher_icons:
  android: true
  ios: true
  image_path: "assets/icon/app_icon.png"  # 1024x1024px推奨
  adaptive_icon_background: "#FFFFFF"
  adaptive_icon_foreground: "assets/icon/app_icon_foreground.png"
```

2. **アイコン生成**
```bash
flutter pub get
flutter pub run flutter_launcher_icons
```

---

## トラブルシューティング

### iOS

**エラー: "No valid code signing certificates"**
- Xcode > Preferences > Accounts で Apple ID を追加
- Team を選択

**エラー: "The app bundle is invalid"**
- Info.plist の設定を確認
- カメラ権限の説明文が必須

### Android

**エラー: "Keystore was tampered with"**
- パスワードが間違っている
- `key.properties` のパスを確認

**エラー: "Execution failed for task ':app:lintVitalRelease'"**
```bash
# build.gradle に追加
android {
    lintOptions {
        checkReleaseBuilds false
    }
}
```

### 共通

**ビルドが遅い**
```bash
# キャッシュクリア
flutter clean
flutter pub get

# iOS
cd ios && pod install && cd ..
```

**パッケージの競合**
```bash
# 依存関係を確認
flutter pub deps

# 特定バージョンを指定
# pubspec.yaml で version を固定
```

---

## チェックリスト

### リリース前
- [ ] バージョン番号を更新
- [ ] アプリ名を確認
- [ ] Bundle ID / Application ID を確認
- [ ] アイコンを設定
- [ ] スクリーンショットを準備
- [ ] プライバシーポリシーを作成
- [ ] 実機でテスト
- [ ] 権限の説明文を確認

### iOS
- [ ] Apple Developer アカウント
- [ ] 署名設定完了
- [ ] App Store Connect でアプリ作成
- [ ] スクリーンショット（iPhone/iPad）

### Android (Google Play)
- [ ] Google Play Console アカウント
- [ ] 署名鍵を作成・保管
- [ ] AABをビルド
- [ ] ストア情報を入力

### Android (Amazon)
- [ ] Amazon Developer アカウント
- [ ] APKをビルド
- [ ] Kindle Fire対応確認
- [ ] 実機テスト（可能なら）

---

## 参考リンク

- [Flutter公式: iOS deployment](https://docs.flutter.dev/deployment/ios)
- [Flutter公式: Android deployment](https://docs.flutter.dev/deployment/android)
- [Apple Developer](https://developer.apple.com/)
- [Google Play Console](https://play.google.com/console)
- [Amazon Appstore](https://developer.amazon.com/apps-and-games)
