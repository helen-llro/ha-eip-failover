# W3: Danh sách lỗi (23/12/2026)

## 1. Log failover thiếu giờ, lý do, máy cũ

- **Hiện tượng:** log cũ chỉ ghi `Da chuyen EIP eipalloc-01c4691162c19bde6 sang i-0a98fa78c86f3733f` và response của API. Nội dung message không có giờ, lý do gọi và instance đang giữ EIP trước đó.
- **Bằng chứng:** `w3-failover-log-cu-23-12-2026.png`.
- **Cách sửa:** in một dòng `FAILOVER_EVENT time=... reason="..." old=... new=...`, giờ theo UTC+7.
- **Trạng thái:** đã sửa. Log lúc 22:05:30 giờ VN có đủ các trường (`w3-failover-event-23-12-2026.png`, code ở `w3-code-failover-23-12-2026.png`).

## 2. Chưa kiểm tra EIP đã ở standby

- **Hiện tượng:** hàm failover chưa kiểm tra EIP đã gắn vào standby hay chưa trước khi gắn.
- **Cách sửa:** gọi `describe_addresses`, nếu `InstanceId` trùng `STANDBY_ID` thì in `SKIP` và trả về `skipped`.
- **Trạng thái:** code đã có đoạn kiểm tra (`w3-code-failover-23-12-2026.png`). Chưa có ảnh log `SKIP` để xác nhận đã chạy thử.

## 3. Thư mục `lambda/` có file thừa

- **Hiện tượng:** trong `lambda/` có file không cần dùng.
- **Cách sửa:** xác định file thừa, kiểm tra không còn chỗ nào gọi tới rồi xoá.
- **Trạng thái:** chưa xác nhận đã sửa.

## 4. `manual_failover.sh` dùng ID cũ

- **Hiện tượng:** script còn dùng ID cũ.
- **Cách sửa:** cập nhật theo ID hiện tại, hoặc đọc ID từ biến môi trường.
  - Allocation ID: `eipalloc-01c4691162c19bde6`
  - Standby: `i-0a98fa78c86f3733f`
- **Trạng thái:** chưa xác nhận đã sửa.
