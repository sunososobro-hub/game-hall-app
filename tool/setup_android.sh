#!/usr/bin/env bash
# 產生 android/ 專案並套用 App 名稱與網路權限。在倉庫根目錄執行一次。
set -euo pipefail
flutter create --platforms=android --org com.jovenven --project-name vengame .
rm -f test/widget_test.dart
manifest=android/app/src/main/AndroidManifest.xml
sed -i 's/android:label="vengame"/android:label="VenGame"/' "$manifest"
grep -q 'android.permission.INTERNET' "$manifest" ||
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$manifest"
grep -q 'android:label="VenGame"' "$manifest"
grep -q 'applicationId = "com.jovenven.vengame"' android/app/build.gradle.kts
