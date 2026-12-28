# HA Elastic IP Failover Benchmark Results

| Case | Scenario | Runs | Downtime (s) | Average | Median | Min | Max |
|---|---|---:|---|---:|---:|---:|---:|
| Case 1 | Stop Primary EC2 | 5 | 67, 35, 35, 84, 43 | 52.8 | 43.0 | 35 | 84 |
| Case 2 | Stop Nginx | 5 | 46, 62, 70, 71, 35 | 56.8 | 62.0 | 35 | 71 |
| Case 3 | Reboot Primary | 1 | 19 | 19.0 | 19.0 | 19 | 19 |

## Case 4 – EFS Persistence

- Wrote `CASE4-EFS-PERSISTENCE-20261228` on Primary.
- Moved Elastic IP to Standby.
- Verified the same note on Standby (`ip-10-0-2-144`, us-east-1b).
- Result: **PASS** – shared EFS data persisted across instances.

## Notes

- Case 3 recovered on Primary in 19 seconds; EIP did not move to Standby.
- Case 2 Run 4's earlier 36-second interrupted attempt was excluded; the valid rerun was 71 seconds.
