# Triển khai backend lên Render

1. Đẩy repo lên GitHub sau khi kiểm tra không có `.env`, URI Atlas hoặc key.
2. Tạo Web Service từ `render.yaml` hoặc chọn Blueprint. Build command cài dev dependencies để biên dịch TypeScript, sau đó gỡ chúng khỏi môi trường chạy.
3. Đặt secret `MONGODB_URI` trong Render Environment; đặt `CORS_ALLOWED_ORIGINS` nếu có client web.
4. Allowlist các outbound CIDR của service trong Atlas Network Access. Render hiện dùng Node.js 22.x như cấu hình `engines` ở backend; không mở Atlas cho `0.0.0.0/0` trong production.
5. Chờ health check `/health` trả 200. `/ready` trả 503 cho đến khi Atlas kết nối.
6. Cấu hình mobile `API_BASE_URL=https://<service>.onrender.com/api/v1` khi build.

Render free-tier, IP egress, sleep/cold-start, giới hạn băng thông và giá thay đổi theo thời điểm; kiểm tra bảng giá hiện tại trước khi triển khai. Không cấu hình local filesystem làm nơi lưu dữ liệu lâu dài. Không bật collector cho đến khi nguồn giá và quyền sử dụng được xác minh.
