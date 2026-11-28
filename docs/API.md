# REST API

Base path: `/api/v1`. Backend lắng nghe `0.0.0.0:$PORT`.

| Phương thức | Đường dẫn | Ý nghĩa |
|---|---|---|
| GET | `/health` | Liveness; trả trạng thái kết nối Mongo |
| GET | `/ready` | Readiness; 503 nếu Mongo chưa kết nối |
| GET | `/api/v1/commodities?q=&category=` | Danh mục nông sản, không chứa giá |
| GET | `/api/v1/market/prices/latest?commodityId=&provinceCode=` | Quan sát mới nhất đã lưu |
| GET | `/api/v1/market/prices/history?commodityId=&market=&from=&to=&limit=` | Lịch sử tối đa 365 bản ghi |

Query được kiểm tra bằng Zod. Khi Atlas chưa cấu hình, endpoint giá trả 503 `PRICE_SOURCE_UNAVAILABLE` kèm `items: []`; API không dùng giá giả. Chưa triển khai xác thực cài đặt, cảnh báo, so sánh nhiều chuỗi, OpenAPI UI hoặc CRUD mùa vụ.
