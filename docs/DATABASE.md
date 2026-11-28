# Mô hình MongoDB

MongoDB chỉ dành cho danh mục và dữ liệu giá công khai ở giai đoạn này. Không lưu hồ sơ vườn, ảnh nhật ký, chi phí cá nhân hoặc công nợ người dùng.

## `commodities`

- `commodityId`: mã ổn định, duy nhất.
- `name`, `category`, `unit`, `currency`, `isActive`.
- Mongoose timestamps; unique index trên `commodityId`.

## `priceobservations`

- `commodityId`, `price` (VND), `unit`, `currency`, `market`, `provinceCode`.
- `source`, `sourceRecordId`, `observedAt`, `fetchedAt`, `quality`, `notes`.
- Unique index `(source, sourceRecordId)` để chống nạp trùng.
- Compound index `(commodityId, market, observedAt desc)`.

Không có schema/URI thật thì endpoint giá trả trạng thái nguồn chưa khả dụng. Trước khi triển khai collector, bổ sung retention job và kiểm tra đơn vị/khoảng giá từ nguồn hợp pháp.
