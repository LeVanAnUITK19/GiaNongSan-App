# Nhà cung cấp dữ liệu giá

Kiểm tra tài liệu/API chính thức ngày 28/11/2026. Các trang xác nhận có endpoint hoặc cơ chế key không đồng nghĩa đã cấp quyền lưu trữ/phân phối lại giá trong sản phẩm này. Chưa có key, hợp đồng thương mại, quyền lưu lịch sử và quyền hiển thị lại được xác nhận; vì vậy chưa bật adapter nào.

| Nguồn | API/chứng thực | Sản phẩm/khu vực | Hạn mức công bố | Quyền dùng trong ứng dụng này | Trạng thái |
|---|---|---|---|---|---|
| [Nông Sản 360 API](https://nongsan360.com/tai-lieu-api) | GET `/api/v1/products`, `/provinces`, `/prices`, `/prices/history`; Bearer hoặc `x-api-key` | Giá theo nông sản/tỉnh/loại giá; lịch sử tối đa 365 ngày | Mặc định 500 request/ngày/key | Tài liệu API đã mở không nêu quyền thương mại/phân phối lại; cần hỏi nhà cung cấp | Có tài liệu; chưa có key/permission; chưa tích hợp |
| [DuLieu.dev API](https://dulieu.dev/api/docs) | Bearer API key; `/api/coffee`, dữ liệu theo vùng và ngày; `/api/coffee-intl` cho kỳ hạn | Giá cà phê nội địa và kỳ hạn quốc tế | Trang docs nêu 100 call/ngày Free; gói khác theo báo giá | Gói Unlimited được mô tả “for internal use and partners”; quyền phân phối trong app công khai chưa rõ, cần văn bản chấp thuận | Có tài liệu; chưa có key/permission; chưa tích hợp |
| [DLPL commodity prices](https://api.dulieuphapluat.vn/tai-lieu/bo-du-lieu/commodity-prices) | GET `/v1/commodity-prices`; Bearer hoặc `X-Api-Key`; key ở backend | Cà phê, hồ tiêu và nông sản theo tỉnh/vùng, theo ngày, VND/kg | Bộ dữ liệu được ghi Free; quota tổng cần xem dashboard | [Điều khoản](https://api.dulieuphapluat.vn/dieu-khoan) cấm tải/sao chép phần lớn bộ dữ liệu và bán lại/cấp phép lại hoặc xây kho/sản phẩm cạnh tranh; gói Free yêu cầu ghi nguồn và link `source_url`. Chưa đủ quyền cho luồng giá trong ứng dụng này | Chưa tích hợp; không bulk import/re-distribute |
| Crawler bổ sung | Không cấu hình | Không cấu hình | Không cấu hình | Cần rà điều khoản, robots.txt và quyền dữ liệu riêng cho từng nguồn | Tắt |

Nguồn: [Nông Sản 360 API docs](https://nongsan360.com/tai-lieu-api), [DuLieu.dev API docs](https://dulieu.dev/api/docs), [DLPL API docs](https://api.dulieuphapluat.vn/tai-lieu/bo-du-lieu/commodity-prices) và [DLPL terms](https://api.dulieuphapluat.vn/dieu-khoan). Đây là tình trạng tài liệu tại ngày kiểm tra; xác nhận lại quota/terms trước khi cấp key hoặc phát hành. Không nhúng key vào ứng dụng mobile.
