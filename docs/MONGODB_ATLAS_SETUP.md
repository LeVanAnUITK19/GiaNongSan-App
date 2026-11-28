# Kết nối MongoDB Atlas

1. Tạo một database user riêng cho backend và cấp quyền tối thiểu trên database ứng dụng.
2. Trong Network Access, chỉ allowlist IP cần thiết; tránh `0.0.0.0/0` cho production.
3. Tạo database `nong_san_viet` và sao chép connection URI dạng `mongodb+srv://...`.
4. Đặt URI trong biến môi trường `MONGODB_URI` trên máy backend hoặc secret của Render. Không đặt trong tệp Flutter.
5. Khởi động backend. `/health` cho biết database connected/not_configured; `/ready` trả 200 khi kết nối.
6. Chưa có dữ liệu giá? API giá trả 503/empty, không tự seed giá.

Không gửi URI qua chat, issue công khai hoặc commit. Nếu URI bị lộ, rotate password trong Atlas.
