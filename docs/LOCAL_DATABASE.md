# SQLite trên thiết bị

Tệp database tên `nong_san_viet.db`, tạo bởi `sqflite` trong thư mục database riêng của ứng dụng.

## Bảng `seasons`

Tên vụ, loại nông sản, khu vực, diện tích/đơn vị, ngày bắt đầu, ngày dự kiến thu hoạch, giai đoạn và sản lượng dự kiến.

## Bảng `records`

Liên kết `seasonId` có cascade delete; lưu loại hoạt động (`diary`, `task`, `expense`, `harvest`, `sale`), tiêu đề, danh mục, ghi chú, số tiền, số lượng, đơn vị, ngày ghi nhận và đường dẫn ảnh cục bộ. Index theo mùa vụ và ngày.

## Bảng `metadata`

Cờ seed dữ liệu demo một lần trong bản development. Tạo bản release với `ENABLE_DEMO_DATA=false` sẽ không seed dữ liệu này.

Hiện đã tính chi phí, doanh thu ghi nhận và tồn kho từ các record. Chưa có migrations cho các phiên bản tương lai; trước khi phát hành cần thêm schema version, export/import đã kiểm chứng và xóa dữ liệu có xác nhận.
