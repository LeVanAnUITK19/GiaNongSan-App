# Nông Sản Việt

Ứng dụng Flutter ưu tiên Android để tham khảo giá nông sản và quản lý mùa vụ. Giao diện theo bộ thiết kế đính kèm, dùng tiếng Việt, tông xanh rừng và vàng nông sản.

## Trạng thái hiện tại

- Mobile: Flutter Android/iOS; có đúng 5 tab chính theo thứ tự Trang chủ, Bảng giá, Biểu đồ, Mùa vụ, Tiện ích.
- Mùa vụ: SQLite cục bộ cho mùa vụ, nhật ký, ảnh đính kèm cục bộ, chi phí, thu hoạch, bán hàng và việc cần làm; có sửa mùa vụ và xuất/khôi phục tệp sao lưu JSON gồm ảnh.
- Giá: backend có API đọc danh mục và lịch sử; app lưu yêu thích/ngưỡng cảnh báo trên máy, chưa nối nguồn giá hoặc gửi thông báo. Bản production không sinh giá giả.
- Backend: Node.js + TypeScript + Express + Mongoose, có health check và cấu hình chờ MongoDB Atlas.
- Chưa có nguồn giá được cấp quyền phân phối, thông báo hệ điều hành, Firebase, AdMob, xác thực người dùng hoặc đồng bộ dữ liệu mùa vụ lên máy chủ.

## Chạy ứng dụng Android

```powershell
cd mobile
flutter pub get
flutter run --dart-define-from-file=config/preview.json
```

`config/preview.json` bật dữ liệu minh họa và không gọi backend để xem giao diện trên máy thật hoặc máy ảo. Giá minh họa có nhãn trong giao diện, không phải báo giá giao dịch. `config/development.json` dành cho phát triển có backend; `mobile/config/production.json` tắt dữ liệu demo.

## Chạy backend

```powershell
cd backend
npm ci
Copy-Item .env.example .env
npm run dev
```

Để kết nối Atlas, điền `MONGODB_URI` trong `backend/.env` hoặc secret của môi trường chạy backend. Không đưa URI vào Flutter, Git hoặc tệp cấu hình mobile. API `/health` là liveness; `/ready` chỉ thành công khi MongoDB đã kết nối.

## Kiểm tra

```powershell
cd mobile
flutter analyze
flutter test

cd ..\backend
npm run typecheck
npm test
npm run build
```

Tạo APK Android debug (cần Android SDK và dung lượng trống phù hợp):

```powershell
cd mobile
flutter build apk --debug --target-platform=android-arm64 --dart-define-from-file=config/preview.json
```

APK ARM64 dùng kiểm tra hiện tại nằm ở `build/app/outputs/flutter-apk/app-debug.apk`; đây là bản debug chưa ký phát hành.

## Cấu hình Atlas

1. Tạo database user với quyền tối thiểu trên database `nong_san_viet`.
2. Chỉ cho phép IP của máy phát triển hoặc dịch vụ backend trong Atlas Network Access.
3. Đặt connection string vào `MONGODB_URI` trên máy/backend, không commit `.env`.
4. Triển khai backend qua HTTPS rồi điền URL vào build define `API_BASE_URL`.
5. Chỉ bật nguồn giá sau khi xác minh tài liệu API, hạn mức, quyền dùng thương mại và quyền lưu/phân phối lại dữ liệu.

## Tài liệu

- [Kiến trúc](docs/ARCHITECTURE.md)
- [Định tuyến và điều hướng](docs/NAVIGATION.md)
- [Danh mục API](docs/API.md)
- [Cơ sở dữ liệu](docs/DATABASE.md)
- [SQLite cục bộ](docs/LOCAL_DATABASE.md)
- [Nhà cung cấp dữ liệu](docs/DATA_PROVIDERS.md)
- [Kết nối MongoDB Atlas](docs/MONGODB_ATLAS_SETUP.md)
- [Trạng thái triển khai](docs/IMPLEMENTATION_STATUS.md)
- [Tham chiếu thiết kế](design/references/)

## Phát triển

Trong cấu hình mặc định không có URI Atlas, API vẫn chạy health check và danh mục; endpoint giá trả trạng thái chưa khả dụng. Không nạp giá hoặc lịch sử tự tạo vào production.
