# Worklog tuần 4 - Lan Phương

## Test ngày 29/12/2026

Cấu hình: healthcheck chạy mỗi 1 phút, thử tối đa 3 lần, chờ 5 giây giữa các lần, timeout mỗi lần 3 giây.

## Case 5: dừng nginx trong thời gian ngắn

Dừng nginx trên primary khoảng 5-6 giây, lặp lại 3 lần. Lệnh dừng được canh ngay trước lượt chạy của healthcheck để chắc chắn lỗi được nhìn thấy.

| Lần | Dừng nginx | Bật lại | Kiểm tra lần 1 | Kiểm tra lần 2 | Failover |
|---|---|---|---|---|---|
| 1 | 22:37:41 | 22:37:46 | Lỗi (Connection refused) | OK | Không |
| 2 | 22:40:41 | 22:40:47 | Lỗi (Connection refused) | OK | Không |
| 3 | 22:43:41 | 22:43:47 | Lỗi (Connection refused) | OK | Không |

**Kết quả: đạt.** Cơ chế thử lại giúp không chuyển IP khi dịch vụ chỉ gián đoạn ngắn.

## Case 6: tắt cả primary và standby

| Giờ | Diễn biến |
|---|---|
| 22:49:43 | Healthcheck bắt đầu lượt kiểm tra lỗi đầu tiên |
| 22:50:02 | Lỗi cả 3 lần (timed out), gọi Lambda failover |
| 22:50:05 | `FAILOVER_EVENT`: EIP chuyển từ i-015cbbcf93116dea9 sang i-093b0ad4cb5092f0e (đang tắt) |
| Từ 22:51 | Mỗi phút healthcheck gọi lại, failover ghi `SKIP` |

Từ lúc bắt đầu lượt kiểm tra đến lúc chuyển IP mất khoảng 22 giây (chưa tính thời gian chờ đến lượt kiểm tra).

## Hạn chế

- Hàm failover không kiểm tra tình trạng standby trước khi chuyển IP.
- Khi cả hai máy đều tắt, hệ thống chỉ ghi log, chưa gửi cảnh báo riêng cho tình huống này.

**Đề xuất:** kiểm tra standby trước khi chuyển; nếu standby không khỏe thì giữ nguyên IP và gửi cảnh báo cho quản trị viên.

## Bằng chứng

Trong `evidence/week-04/failover-test/`:

- `w4-case5-commands-2026-12-29.png`
- `w4-case5-healthcheck-log-1-2026-12-29.png`
- `w4-case5-healthcheck-log-2-2026-12-29.png`
- `w4-case6-instances-stopped-2026-12-29.png`
- `w4-case6-healthcheck-log-2026-12-29.png`
- `w4-case6-failover-log-2026-12-29.png`
- `w4-case6-eip-on-standby-2026-12-29.png`
