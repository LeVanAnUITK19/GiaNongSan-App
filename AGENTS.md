# Hướng dẫn repo

## Nguyên tắc sản phẩm

- Giao diện tiếng Việt, VND, ưu tiên dùng trên Android.
- Duy trì đúng năm tab theo thứ tự: Trang chủ, Bảng giá, Biểu đồ, Mùa vụ, Tiện ích.
- Nhật ký canh tác là chức năng con bên trong Mùa vụ.
- Dữ liệu mùa vụ và ảnh riêng tư được lưu trên thiết bị; không tự đồng bộ lên backend.
- Không hiển thị giá mẫu như dữ liệu thật. `ENABLE_DEMO_DATA` mặc định tắt; chỉ dùng fixture ở bản phát triển có nhãn minh họa.
- Không lưu URI Atlas, khóa API, khóa Firebase Admin hoặc secret trong mã nguồn/mobile.
- Không khẳng định quyền dùng dữ liệu thương mại khi chưa xác minh điều khoản nguồn.

## Cấu trúc

- `mobile/lib/core`: theme, mô hình và SQLite cục bộ.
- `mobile/lib/features`: màn theo tính năng.
- `backend/src`: API modular, cấu hình, mô hình MongoDB và adapter giá.
- `docs`: quyết định kiến trúc, thiết lập và tình trạng triển khai.

## Checklist triển khai bền vững

- [x] Khởi tạo Android/iOS Flutter và sao chép tài sản nhận diện người dùng cung cấp.
- [x] Dựng onboarding và năm tab điều hướng.
- [x] Dựng bảng giá, biểu đồ, công cụ tính và luồng mùa vụ/nhật ký/chi phí/thu hoạch/bán hàng.
- [x] Tạo SQLite cục bộ và tính tồn kho, doanh thu, chi phí từ bản ghi.
- [x] Khởi tạo REST API, schema giá và cấu hình MongoDB tùy chọn.
- [ ] Thêm CRUD chỉnh sửa mùa vụ và nghiệp vụ công nợ/thanh toán đầy đủ.
- [ ] Hoàn thiện nhắc việc hệ điều hành, cảnh báo giá chạy thực, và nhập/xuất backup.
- [ ] Xác minh nhà cung cấp giá cùng quyền thương mại; triển khai adapter và collector.
- [ ] Tích hợp Firebase, AdMob, CI/CD và tài liệu xuất bản Play Store.
- [ ] Hoàn tất kiểm thử, static analysis, APK và QA bố cục trên thiết bị.

## Quy ước backend

- Node.js/TypeScript strict; validate query và body bằng Zod.
- Không biến lỗi nguồn giá thành giá rỗng giả hoặc giá mặc định.
- Mọi dữ liệu giá lưu cần source, observedAt, fetchedAt, unit, currency và market.
- Private farm data không đi lên backend trong giai đoạn hiện tại.
