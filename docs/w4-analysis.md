# Phân tích thời gian failover

Nguồn: `benchmark_results.csv` (đo ngày 27-28/12), `scripts/manual_failover_results.txt`, `scripts/failover_measurement_LanPhuong.csv` (đo ngày 18/12).

## 1. Số liệu tuần 4 (tự động)

| Kịch bản | Từng lần đo (giây) | Số lần | Nhanh nhất | Chậm nhất | Trung bình |
|---|---|---|---|---|---|
| Case 1: stop primary | 67, 35, 35, 84, 43 | 5 | 35s | 84s | 52,8s |
| Case 2: stop nginx | 46, 62, 70, 71, 35 | 5 | 35s | 71s | 56,8s |
| Gộp Case 1 và 2 | | 10 | 35s | 84s | 54,8s |

Case 3 (reboot primary, 1 lần): website gián đoạn 19s rồi trở lại trên chính primary, IP không chuyển. Không tính vào trung bình.

## 2. Đối chiếu với số đo tự động tuần 2

Ngày 18/12, một lần thử cho thời gian gián đoạn **66 giây**: 15 lần gọi thất bại liên tiếp từ 00:16:40 đến 00:17:42, thành công lại lúc 00:17:46 trên standby (commit `7601465`).

Con số này nằm trong khoảng 35-84s của tuần 4. Vì chỉ đo 1 lần, bằng script khác và trên lần triển khai khác, chưa thể kết luận hệ thống nhanh hay chậm hơn so với tuần 2.

## 3. Đối chiếu với chuyển tay

Ba lần chuyển tay ngày 17/12 đều cho 4 giây. Đây là thời gian gián đoạn khi chạy sẵn script `manual_failover.sh`, **chưa gồm thời gian con người phát hiện lỗi và bắt đầu thao tác**. Vì vậy không so trực tiếp với 54,8 giây của cách tự động. Ưu điểm của cách tự động là không cần người trực.

## 4. Thời gian nằm ở đâu

CSV chỉ có tổng thời gian gián đoạn. Ước lượng dưới đây dựa trên log Case 6 ngày 29/12 (không phải từ các lần đo ở mục 1):

- **Chờ đến lượt kiểm tra:** từ 0 đến khoảng 60 giây, vì healthcheck chạy mỗi phút.
- **Xác nhận lỗi:** khoảng 19 giây khi máy tắt (3 lần timeout 3 giây, cách nhau 5 giây).
- **Gọi failover và chuyển IP:** khoảng 3 giây.

Như vậy phần lớn thời gian là phát hiện lỗi, và thời điểm lỗi xảy ra so với lượt kiểm tra làm kết quả dao động lớn.

## 5. Hướng rút ngắn

Giảm thời gian chờ giữa các lần thử hoặc kiểm tra dày hơn 1 phút một lần. Đổi lại, nguy cơ chuyển IP oan và chi phí có thể tăng.
