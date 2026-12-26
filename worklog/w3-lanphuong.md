# Worklog tuần 3 - Lan Phương

## Việc đã làm trong 3 ngày

| Ngày | Việc đã làm |
|---|---|
| 23/12/2026 | Test failover bản làm tay (EIP 44.196.64.179); sửa Lambda để log giờ, lý do, máy cũ, máy mới; tạo metric filter `FailoverCount`; test lại, metric = 1 |
| 24/12/2026 | Xác nhận nhánh `SKIP`; tạo metric filter `HealthcheckFail`; hoàn thiện dashboard; test chống failover oan; viết và validate phần đầu `failover.yaml` |
| 25-26/12/2026 | Bổ sung alarm, dashboard, 2 metric filter vào `failover.yaml`; chụp và xóa bản làm tay; chạy 2 stack; test failover bằng stack |

## Test chống failover oan (24/12/2026, giờ Việt Nam)

Cấu hình healthcheck: thử tối đa 3 lần, chờ 5 giây giữa các lần, timeout mỗi lần 3 giây. Test bằng cách tắt nginx trên primary rồi gọi Lambda healthcheck.

| Lần | Thời điểm | Thời gian tắt nginx | Kết quả |
|---|---|---|---|
| 1 | khoảng 23:23 | 5 giây | Lỗi 1 lần, OK ở lần 2, không failover |
| 2 | khoảng 23:24 | 8 giây | Lỗi 2 lần, OK ở lần 3, không failover |
| 3 | khoảng 23:26 | 30 giây | Lỗi cả 3 lần, gọi failover |

**Thông số chốt:** giữ 3 lần thử, chờ 5 giây. Sự cố ngắn (5-8 giây) không gây chuyển, sự cố 30 giây thì chuyển.

## Kết quả test failover bằng stack (giờ Việt Nam, 26/12/2026)

| Mốc | Kết quả |
|---|---|
| 01:11:59 | Lưu ghi chú "test truoc stack" trên primary (us-east-1a, ip-10-0-1-200) |
| Sau đó | Stop primary; healthcheck lỗi 3 lần liên tiếp |
| 01:13:02 | Log `FAILOVER_EVENT`: chuyển từ i-015cbbcf93116dea9 sang i-093b0ad4cb5092f0e |
| 01:13 | Web cùng IP 52.22.145.79 hiện us-east-1b (ip-10-0-2-247), ghi chú vẫn còn |

Dashboard: FailoverCount = 1, HealthcheckFail = 3, Lambda không có lỗi. Alarm `ha-eip-primary-status-check` được tạo, trạng thái OK khi primary đang chạy.

## Lỗi gặp và cách sửa

**Log failover thiếu thông tin**
- Log cũ không có giờ, lý do, máy cũ.
- Cách sửa: in một dòng `FAILOVER_EVENT time=... reason=... old=... new=...`.

**Hàm failover không kiểm tra EIP đã ở standby**
- Cách sửa: gọi `describe_addresses`, nếu EIP đã ở standby thì in `SKIP`. Đã xác nhận bằng log ngày 24/12.

**Stop primary nhưng không failover (23/12)**
- Nguyên nhân: EIP đang nằm ở standby từ trước, web vẫn chạy nên healthcheck báo OK.
- Cách xử lý: gắn EIP về primary rồi test lại.

**Web báo `ERR_CONNECTION_REFUSED` sau khi tạo stack mạng**
- Triệu chứng trong system log: `Failed to resolve "fs-....efs.us-east-1.amazonaws.com"`, sau đó `/mnt/efs is not a mountpoint`, script cài đặt dừng.
- Nguyên nhân (suy đoán từ log): DNS của EFS chưa cập nhật khi máy thử mount, kết quả "không tìm thấy" bị cache.
- Cách sửa: trong `network-compute.yaml`, tăng số lần thử mount từ 12 lên 60 và xóa cache DNS sau mỗi lần trượt; xóa stack rồi tạo lại. Sau đó web lên bình thường.

## Còn tồn đọng

- `lambda/` còn file thừa `failover2.py` và `healthcheck (2).py`.
- `scripts/manual_failover.sh` còn dùng ID cố định, không khớp tài nguyên do stack tạo ra.

## Review file của A (`network-compute.yaml`)

- SSH chỉ mở cho `MyIp` nên EC2 Instance Connect trên console có thể không vào được.
- Máy clone bản `main` mới nhất, chưa cố định phiên bản code.
- Vòng lặp mount EFS 12 lần (khoảng 2 phút) không đủ trong lần chạy đầu.

## Dọn dẹp

- [ ] Xóa `ha-eip-failover-stack`
- [ ] Xóa `ha-eip-network`
