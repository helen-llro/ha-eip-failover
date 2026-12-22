
#!/bin/bash
set -euxo pipefail

exec > >(tee -a /var/log/user-data.log) 2>&1

echo "===== START EC2 BOOTSTRAP ====="

# 1. Install required packages
dnf update -y
dnf install -y amazon-efs-utils git python3 python3-pip nginx

# 2. Mount EFS with TLS
mkdir -p /mnt/efs

EFS_ID="fs-049e545e1affb6768"

if ! mountpoint -q /mnt/efs; then
    mount -t efs -o tls "${EFS_ID}:/" /mnt/efs
fi

# Persist EFS mount after reboot
if ! grep -q "${EFS_ID}" /etc/fstab; then
    echo "${EFS_ID}:/ /mnt/efs efs _netdev,tls 0 0" >> /etc/fstab
fi

echo "===== EFS MOUNTED ====="
mountpoint /mnt/efs

# 3. Clone application repository
REPO_URL="https://github.com/helen-llro/ha-eip-failover.git"
APP_DIR="/home/ec2-user/ha-eip-failover"

if [ ! -d "${APP_DIR}/.git" ]; then
    sudo -u ec2-user git clone "${REPO_URL}" "${APP_DIR}"
fi

# 4. Create Python virtual environment and install Flask
cd "${APP_DIR}/app"

sudo -u ec2-user python3 -m venv venv
sudo -u ec2-user ./venv/bin/pip install --upgrade pip
sudo -u ec2-user ./venv/bin/pip install -r requirements.txt

# Validate Python syntax before starting the service
sudo -u ec2-user ./venv/bin/python -m py_compile app.py

# 5. Configure systemd service
cat > /etc/systemd/system/ha-eip-app.service <<'EOF'
[Unit]
Description=HA EIP Flask notes app
After=network-online.target
Wants=network-online.target
RequiresMountsFor=/mnt/efs

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/ha-eip-failover/app
ExecStart=/home/ec2-user/ha-eip-failover/app/venv/bin/python app.py
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF

# 6. Configure Nginx reverse proxy
cat > /etc/nginx/conf.d/ha-eip-app.conf <<'EOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }
}
EOF

# 7. Validate and start services
nginx -t

systemctl daemon-reload
systemctl enable ha-eip-app
systemctl enable nginx

systemctl restart ha-eip-app
systemctl restart nginx

echo "===== EC2 BOOTSTRAP COMPLETED ====="
systemctl status ha-eip-app --no-pager
systemctl status nginx --no-pager
