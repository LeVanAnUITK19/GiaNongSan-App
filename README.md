# Nông Sản Việt

Ứng dụng Flutter ưu tiên Android, hỗ trợ người trồng theo dõi giá nông sản và quản lý mùa vụ bằng giao diện tiếng Việt, đơn vị tiền tệ VND.

## Tính năng

- Năm tab chính theo thứ tự **Trang chủ**, **Bảng giá**, **Biểu đồ**, **Mùa vụ**, **Tiện ích**.
- Tra cứu, lọc và xem chi tiết giá; biểu đồ dùng lịch sử từ API khi backend có dữ liệu.
- Quản lý mùa vụ, nhật ký kèm ảnh, chi phí, thu hoạch, bán hàng và công việc. Cơ sở dữ liệu SQLite cùng ảnh nhật ký được giữ trên thiết bị; ứng dụng không đồng bộ dữ liệu mùa vụ lên backend.
- Công cụ tính toán nông nghiệp, danh sách yêu thích, ngưỡng cảnh báo và sao lưu/khôi phục dữ liệu mùa vụ.
- Backend REST API dùng Node.js, TypeScript, Express và MongoDB/Mongoose tùy cấu hình.

> Bản production tắt dữ liệu minh họa. Chỉ bật fixture trong môi trường phát triển và các giá này luôn được gắn nhãn minh họa. Nguồn giá thật chỉ được bật sau khi cấu hình backend và xác minh điều khoản sử dụng phù hợp.

## Cấu trúc

```text
mobile/   Ứng dụng Flutter Android/iOS
backend/  REST API Node.js/TypeScript
docs/     Tài liệu kiến trúc, API, dữ liệu và phát hành
design/   Tài liệu tham chiếu giao diện
```

## Chạy ứng dụng Flutter

Cần cài Flutter SDK phù hợp với ràng buộc SDK trong `mobile/pubspec.yaml` và Android SDK nếu chạy trên Android.

```powershell
cd mobile
flutter pub get
flutter run --dart-define-from-file=config/preview.json
```

`config/preview.json` bật dữ liệu minh họa để xem giao diện. Cấu hình này không phải dữ liệu giá giao dịch. `config/production.json` tắt dữ liệu minh họa và trỏ tới API production hiện được cấu hình trong repo. `config/development.json` dùng cho môi trường phát triển.

Để đổi backend, đặt `API_BASE_URL` bằng build define hoặc trong tệp cấu hình phù hợp. Không đưa URI MongoDB hay khóa nhà cung cấp giá vào ứng dụng Flutter.

## Chạy backend

Cần Node.js 22. MongoDB là tùy chọn cho các chức năng cần lưu trữ; cấu hình kết nối nằm ở backend.

```powershell
cd backend
npm ci
Copy-Item .env.example .env
npm run dev
```

Đặt `MONGODB_URI` và các khóa nhà cung cấp giá trong `backend/.env` cục bộ hoặc secrets của môi trường triển khai. Tệp `.env` không được commit. API mặc định chạy cổng `3000`; `/health` kiểm tra tiến trình và `/ready` kiểm tra trạng thái sẵn sàng của MongoDB. Xem [hướng dẫn triển khai Render](docs/DEPLOY_RENDER.md) để cấu hình dịch vụ.

## Kiểm tra và build

Các lệnh kiểm tra được cấu hình trong CI:

```powershell
# Flutter
cd mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=config/development.json

# Backend
cd ..\backend
npm ci
npm run typecheck
npm test
npm run build
```

APK debug không phải bản phát hành. Muốn build release Android cần tạo upload key riêng và lưu cấu hình ký ngoài repo theo hướng dẫn trong `mobile/android/app/build.gradle.kts`.

## Dữ liệu và quyền riêng tư

- Mùa vụ, bản ghi canh tác và ảnh được lưu trong vùng dữ liệu riêng của ứng dụng trên thiết bị. Tệp sao lưu do người dùng tự chọn nơi lưu.
- Backend chỉ xử lý dữ liệu giá và cấu hình dịch vụ; không gửi dữ liệu mùa vụ riêng tư lên máy chủ.
- Không commit `.env`, khóa API, URI Atlas, Firebase Admin key, keystore hoặc mật khẩu ký.
- Trước khi phát hành dữ liệu giá, xác minh điều khoản, quota và quyền sử dụng/phân phối của từng nhà cung cấp.

## Tài liệu

- [Trạng thái triển khai](docs/IMPLEMENTATION_STATUS.md)
- [Kiến trúc](docs/ARCHITECTURE.md)
- [Điều hướng](docs/NAVIGATION.md)
- [API](docs/API.md)
- [Cơ sở dữ liệu](docs/DATABASE.md)
- [SQLite cục bộ](docs/LOCAL_DATABASE.md)
- [Nhà cung cấp dữ liệu](docs/DATA_PROVIDERS.md)
- [Kết nối MongoDB Atlas](docs/MONGODB_ATLAS_SETUP.md)
- [Chính sách quyền riêng tư](docs/PRIVACY_POLICY.md)
- [Nội dung cửa hàng ứng dụng](docs/app-store-copy.md)
