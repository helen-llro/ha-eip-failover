import csv
from statistics import mean, median

with open("benchmark_results.csv", newline="") as f:
    rows = list(csv.DictReader(f))

cases = {
    "case1-stop-primary": ("Case 1", "Stop Primary EC2"),
    "case2-stop-nginx": ("Case 2", "Stop Nginx"),
    "case3-reboot-primary": ("Case 3", "Reboot Primary"),
}

data = {}
for key, (name, desc) in cases.items():
    values = [int(r["downtime_seconds"]) for r in rows if r["case"] == key]
    if values:
        data[key] = (name, desc, values)

with open("benchmark_summary.md", "w") as f:
    f.write("# HA Elastic IP Failover Benchmark Results\n\n")
    f.write("| Case | Scenario | Runs | Downtime (s) | Average | Median | Min | Max |\n")
    f.write("|---|---|---:|---|---:|---:|---:|---:|\n")
    for key, (name, desc, values) in data.items():
        f.write(f"| {name} | {desc} | {len(values)} | {', '.join(map(str, values))} | {mean(values):.1f} | {median(values):.1f} | {min(values)} | {max(values)} |\n")

    f.write("\n## Case 4 – EFS Persistence\n\n")
    f.write("- Wrote `CASE4-EFS-PERSISTENCE-20261228` on Primary.\n")
    f.write("- Moved Elastic IP to Standby.\n")
    f.write("- Verified the same note on Standby (`ip-10-0-2-144`, us-east-1b).\n")
    f.write("- Result: **PASS** – shared EFS data persisted across instances.\n\n")
    f.write("## Notes\n\n")
    f.write("- Case 3 recovered on Primary in 19 seconds; EIP did not move to Standby.\n")
    f.write("- Case 2 Run 4's earlier 36-second interrupted attempt was excluded; the valid rerun was 71 seconds.\n")

# Create SVG bar chart using Python standard library
bars = [
    ("Case 1: Stop Primary", mean(data["case1-stop-primary"][2])),
    ("Case 2: Stop Nginx", mean(data["case2-stop-nginx"][2])),
    ("Case 3: Reboot Primary", mean(data["case3-reboot-primary"][2])),
]
width, height = 760, 330
max_value = max(v for _, v in bars)
svg = [
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">',
    '<rect width="100%" height="100%" fill="white"/>',
    '<text x="30" y="32" font-size="20" font-family="Arial">Average recovery time (seconds)</text>'
]
for i, (label, value) in enumerate(bars):
    y = 75 + i * 78
    bar_width = value / max_value * 440
    svg.append(f'<text x="30" y="{y+20}" font-size="14" font-family="Arial">{label}</text>')
    svg.append(f'<rect x="260" y="{y}" width="{bar_width:.1f}" height="30" fill="#3978b8"/>')
    svg.append(f'<text x="{270+bar_width:.1f}" y="{y+21}" font-size="14" font-family="Arial">{value:.1f}s</text>')
svg.append('</svg>')

with open("benchmark_chart.svg", "w") as f:
    f.write("\n".join(svg))

print("Created benchmark_summary.md")
print("Created benchmark_chart.svg")
