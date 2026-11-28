# Triển khai backend lên Render

1. Đẩy repo lên GitHub sau khi kiểm tra không có `.env`, URI Atlas hoặc key.
2. Tạo Web Service từ `render.yaml` hoặc chọn Blueprint.
3. Đặt secret `MONGODB_URI` trong Render Environment; đặt `CORS_ALLOWED_ORIGINS` nếu có client web.
4. Allowlist outbound IP của Render theo gói dịch vụ hiện hành trong Atlas Network Access.
5. Chờ health check `/health` trả 200. `/ready` trả 503 cho đến khi Atlas kết nối.
6. Cấu hình mobile `API_BASE_URL=https://<service>.onrender.com/api/v1` khi build.

Render free-tier, IP egress, sleep/cold-start, giới hạn băng thông và giá thay đổi theo thời điểm; kiểm tra bảng giá hiện tại trước khi triển khai. Không cấu hình local filesystem làm nơi lưu dữ liệu lâu dài. Không bật collector cho đến khi nguồn giá và quyền sử dụng được xác minh.
