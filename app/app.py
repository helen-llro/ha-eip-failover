from flask import Flask, request, redirect, render_template_string
import socket, os, datetime, urllib.request

app = Flask(__name__)
NOTES = "/mnt/efs/notes.txt"

def get_az():
    try:
        req = urllib.request.Request(
            "http://169.254.169.254/latest/api/token", method="PUT",
            headers={"X-aws-ec2-metadata-token-ttl-seconds": "60"})
        token = urllib.request.urlopen(req, timeout=2).read().decode()
        req2 = urllib.request.Request(
            "http://169.254.169.254/latest/meta-data/placement/availability-zone",
            headers={"X-aws-ec2-metadata-token": token})
        return urllib.request.urlopen(req2, timeout=2).read().decode()
    except Exception:
        return "unknown"

PAGE = """
<h2>HA Elastic IP demo</h2>
<p>Hostname: <b>{{ host }}</b> | AZ: <b>{{ az }}</b></p>
<form method="post" action="/save">
  <input name="note" placeholder="Nhập ghi chú" required>
  <button type="submit">Lưu</button>
</form>
<h3>Ghi chú (lưu trên EFS)</h3>
<ul>{% for n in notes %}<li>{{ n }}</li>{% endfor %}</ul>
"""


@app.route("/")
def index():
    notes = []
    if os.path.exists(NOTES):
        with open(NOTES, encoding="utf-8") as f:
            notes = [line.strip() for line in f if line.strip()]

    return render_template_string(
        PAGE,
        host=socket.gethostname(),
        az=get_az(),
        notes=notes
    )

@app.route("/save", methods=["POST"])
def save():
    note = request.form.get("note", "").strip()
    if note:
        stamp = datetime.datetime.now().strftime("%H:%M:%S")
        with open(NOTES, "a", encoding="utf-8") as f:
            f.write(f"[{stamp}] [{socket.gethostname()}] {note}\n")
    return redirect("/")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)