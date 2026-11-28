# Kiểm thử và xác minh

Mobile:

```powershell
cd mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=config/development.json
```

Backend:

```powershell
cd backend
npm ci
npm run typecheck
npm test
npm run build
```

Test API dùng server loopback và không kết nối/ghi MongoDB. Test mobile dùng Shared Preferences mock, không mở database thật. Bản build không cấu hình provider nên không được dùng như bằng chứng dữ liệu giá đã kết nối.
