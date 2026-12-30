# Hướng phát triển

## Cải tiến cần làm trước: kiểm tra standby trước khi chuyển IP

Test Case 6 ngày 29/12 cho thấy khi cả hai máy đều tắt, hệ thống vẫn chuyển Elastic IP sang standby.

Đề xuất: hàm failover kiểm tra standby trước, nếu standby không khỏe thì giữ nguyên IP và gửi cảnh báo cho quản trị viên.

## Phase 2: bổ sung database active-standby

Hiện tại hệ thống chuyển được Elastic IP và dùng chung dữ liệu qua EFS. Ứng dụng chưa có database, ghi chú được lưu trong một file trên EFS.

Ở Phase 2, nhóm đề xuất thêm database theo mô hình active-standby: database chính nhận ghi và sao chép sang database dự phòng. Khi failover, bản dự phòng được nâng lên làm chính trước khi phục vụ. Có hai cách:

- **Tự cài trên 2 máy EC2:** nhóm phải tự cấu hình sao chép và bước nâng database dự phòng lên làm chính.
- **Amazon RDS Multi-AZ:** AWS lo phần sao chép và chuyển đổi database, độc lập với việc chuyển Elastic IP; ứng dụng kết nối qua endpoint của RDS.

Các vấn đề cần xử lý:

- **Độ trễ sao chép:** nếu sao chép bất đồng bộ, có thể mất dữ liệu mới nhất.
- **Split-brain:** không được để hai database cùng nhận ghi.
- **Chi phí và độ phức tạp:** tăng so với bản hiện tại.

## Phase 3: stack CloudFormation dùng lại được

Hệ thống đã có 2 template là `network-compute.yaml` và `failover.yaml`. Template thứ hai đang phải nhập tay Allocation ID, địa chỉ EIP, ID của 2 máy và ARN của LabRole.

Hướng cải tiến:

- Cho stack mạng xuất các giá trị này (`Outputs`/`Export`) để stack failover tự lấy (`ImportValue`), hoặc gộp bằng nested stack.
- Đưa đường dẫn kiểm tra, cổng và thông số thử lại thành tham số để dùng cho ứng dụng khác.
- Cố định phiên bản mã nguồn mà máy tải về khi khởi động.

## So sánh với viết lại ứng dụng thành stateless

| Tiêu chí | Giữ kiến trúc, đóng gói thành stack | Viết lại thành stateless |
|---|---|---|
| Thay đổi mã nguồn | Ít | Nhiều: đưa dữ liệu ra database hoặc dịch vụ lưu trữ ngoài |
| Cách chịu lỗi | 1 máy phục vụ, 1 máy chờ | Nhiều máy cùng phục vụ sau Load Balancer, có Auto Scaling |
| Gián đoạn khi một máy lỗi | Phải chờ phát hiện và chuyển IP | Thường ngắn hơn, lưu lượng chuyển sang máy khỏe |
| Chi phí | Thấp hơn | Cao hơn (Load Balancer, database) |
| Phù hợp | Ứng dụng cũ, khó sửa | Ứng dụng cần sẵn sàng cao và mở rộng |

Trong phạm vi đồ án, nhóm chọn giữ kiến trúc hiện tại vì đơn giản và chi phí thấp. Viết lại thành stateless là hướng dài hạn.
