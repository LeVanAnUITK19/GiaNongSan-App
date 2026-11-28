# Kiến trúc

## Thành phần

```text
Flutter (Android/iOS)
├─ Giao diện Material 3, năm tab, trạng thái offline
├─ SQLite: mùa vụ, nhật ký, hoạt động, ảnh giữ trên máy
└─ REST client (điểm nối sẽ hoàn thiện khi có URL backend)

Node.js + TypeScript + Express
├─ REST API /api/v1
├─ Zod validation, Helmet, CORS allowlist, rate limit, Pino
├─ Mongoose: danh mục và quan sát giá
└─ Provider interface: chưa bật adapter chưa xác minh

MongoDB Atlas (tùy chọn cho giá công khai)
```

Ảnh và sổ mùa vụ không tự gửi lên backend. API hiện không nhận hồ sơ mùa vụ. Atlas URI chỉ nằm trong môi trường backend.

## Hướng đi của dữ liệu

Nhà cung cấp được cấp phép → adapter theo nguồn → chuẩn hóa đơn vị/khu vực/thời điểm → kiểm tra hợp lệ và trùng → lưu PriceObservation → API đọc → cache cục bộ.

Đường collector chưa được bật vì chưa có nguồn chính thức kèm quyền truy cập và quyền phân phối được xác minh. Khi thiếu dữ liệu thật, API trả `503 PRICE_SOURCE_UNAVAILABLE` hoặc danh sách rỗng; không tạo giá dự phòng.

## Cấu hình bảo mật

- `MONGODB_URI` chỉ cấu hình ở backend.
- CORS production cần danh sách origin chính xác.
- `/health` là liveness; `/ready` yêu cầu kết nối Mongo.
- Rate limit và giới hạn JSON payload đã bật.
- Sổ mùa vụ dùng SQLite trên thiết bị, không đưa vào analytics.

Sơ đồ SVG gốc được giữ tại `design/system-architecture-reference.svg`; kiến trúc triển khai hiện tại được cập nhật theo phần trạng thái ở tài liệu này.
