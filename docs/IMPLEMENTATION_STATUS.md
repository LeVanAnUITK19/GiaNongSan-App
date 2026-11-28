# Tình trạng triển khai

## Đã tạo trong repo

- Khung Flutter Android/iOS, onboarding lần đầu dùng ảnh nền và logo được cung cấp, theme sáng/tối/hệ thống, năm tab đúng thứ tự.
- Trang chủ, danh sách giá, lọc/tìm kiếm, so sánh, chi tiết, biểu đồ từ API lịch sử và giao diện cảnh báo.
- Quản lý mùa vụ có tạo/sửa, SQLite, nhật ký kèm ảnh giữ cục bộ, chi phí, thu hoạch, bán, lịch việc, tồn kho và báo cáo tính từ bản ghi.
- Xuất/khôi phục JSON mùa vụ qua trình chọn tệp; ảnh nhật ký được nhúng trong tệp sao lưu và khôi phục vào vùng riêng của ứng dụng.
- Yêu thích và ngưỡng cảnh báo được lưu cục bộ; có thể mở chi tiết, bỏ yêu thích, sửa mức cảnh báo, xem/xóa ngưỡng. Chưa có tiến trình kiểm tra giá và gửi thông báo.
- Máy tính tiền/lợi nhuận/hòa vốn/năng suất, chuyển đổi đơn vị, kế hoạch, kiến thức, cài đặt.
- Node.js/TypeScript/Express/Mongoose, kiểm tra cấu hình, schema `Commodity`/`PriceObservation`, API danh mục/giá.
- Tài sản PNG và SVG tham chiếu; tài liệu Atlas, API, kiến trúc, dữ liệu và trạng thái.
- Test Flutter: 7 trường hợp pass; `flutter analyze`: sạch.
- Backend `typecheck`, 3 API tests và `build`: pass.

## Có thể cấu hình nhưng chưa bật

- MongoDB Atlas: backend dùng `MONGODB_URI` khi được điền.
- `ENABLE_DEMO_DATA` bật fixtures gắn nhãn trong dev; mặc định production tắt.
- Model quan sát giá và route lịch sử sẵn, nhưng chưa nạp dữ liệu thật.

## Chưa hoàn thành

- Chưa kết nối nguồn giá vì cần quyền phân phối lại dữ liệu và thông tin xác thực; collector/scheduler/backfill cũng chưa có. API và app client đã sẵn, cache giá gần nhất hoạt động khi backend có dữ liệu.
- Ghi chép có thể xóa nhưng chưa sửa; thu hồi công nợ/thanh toán và đối soát đầy đủ chưa có.
- Chưa có thông báo hệ điều hành, cảnh báo giá thật, đồng bộ tài khoản/Firebase hoặc AdMob.
- Icon launcher Android/iOS dùng logo đã cung cấp; native splash screen và UI QA trên thiết bị/emulator chưa hoàn thiện.
- Android APK debug ARM64 đã build thành công tại `mobile/build/app/outputs/flutter-apk/app-debug.apk`; đây là bản debug, chưa ký phát hành.
- CI workflow và cấu hình Render mẫu đã có; chưa triển khai dịch vụ.

Chưa coi đây là bản production-ready hoặc giấy phép dùng giá thương mại. iOS chưa được build trên macOS.
