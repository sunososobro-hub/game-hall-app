# game-hall-app

VenGame 玩家 App（Flutter，目前只做 Android）。套件名稱 `com.jovenven.vengame`。

功能：遊戲清單、分類篩選、依點擊數排序、遊戲介紹與分級、全螢幕遊玩、檢舉、隱藏。訪客直接玩。

## 執行與測試

```bash
tool/setup_android.sh
flutter test
flutter run --dart-define=API_BASE_URL=https://你的網址
```

## 打包與安裝

推到 `main` 後 GitHub Actions 會打包，APK 放在本倉庫的 Releases（試裝版，用臨時簽章，更新前要先移除舊版）。

## 簽章金鑰

keystore 與密碼不提交、放在倉庫外並另外備份。上架使用 Play App Signing。

上架版（AAB）：在倉庫 Settings → Secrets and variables → Actions 加兩個 secret，再到 Actions 手動執行 `aab`。

- `ANDROID_KEYSTORE_BASE64`：PKCS12 keystore（別名 `upload`）的 base64
- `ANDROID_KEYSTORE_PASSWORD`：keystore 密碼

## 授權

程式碼採 MIT 授權。「VenGame」、「jovenven」名稱與 Logo 不在授權範圍內，未經同意不得使用。
