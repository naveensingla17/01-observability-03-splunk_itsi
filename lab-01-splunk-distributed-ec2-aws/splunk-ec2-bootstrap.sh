#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# splunk-ec2-bootstrap.sh
# Installs Splunk Enterprise on a fresh Amazon Linux 2023 / Ubuntu EC2 host
# and applies the OS tuning Splunk asks for. Run once per node.
#
# USAGE:
#   1. Get the download URL: splunk.com/en_us/download/splunk-enterprise.html
#      → Linux → .tgz → "Download via Command Line (wget)" → copy the URL.
#   2. sudo bash splunk-ec2-bootstrap.sh '<THAT_URL>' '<ADMIN_PASSWORD>' '<HOSTNAME>'
#
#   Example:
#   sudo bash splunk-ec2-bootstrap.sh 'https://download.splunk.com/...tgz' 'Chang3MeN0w!' idx1
#
# Leaves Splunk running, boot-start enabled, admin user seeded.
# Does NOT configure any cluster role — that is done per-node afterwards.
# ---------------------------------------------------------------------------
set -euo pipefail

SPLUNK_URL="${1:?Need the Splunk download URL as argument 1}"
SPLUNK_PASS="${2:?Need an admin password as argument 2}"
NODE_NAME="${3:?Need a hostname as argument 3, e.g. idx1}"

SPLUNK_HOME=/opt/splunk

echo "==> Setting hostname to ${NODE_NAME}"
hostnamectl set-hostname "${NODE_NAME}"

echo "==> Installing prerequisites"
if command -v dnf >/dev/null 2>&1; then
  dnf install -y wget tar procps-ng
else
  apt-get update -qq && apt-get install -y wget tar
fi

echo "==> Creating splunk user"
getent group splunk >/dev/null || groupadd splunk
getent passwd splunk >/dev/null || useradd -g splunk -d ${SPLUNK_HOME} -s /bin/bash splunk

echo "==> Raising ulimits (Splunk requirement)"
cat > /etc/security/limits.d/99-splunk.conf <<'EOF'
splunk hard core 0
splunk hard maxlogins 10
splunk soft nofile 64000
splunk hard nofile 64000
splunk soft nproc 16000
splunk hard nproc 16000
splunk soft fsize unlimited
splunk hard fsize unlimited
EOF

echo "==> Disabling Transparent Huge Pages (Splunk requirement)"
cat > /etc/systemd/system/disable-thp.service <<'EOF'
[Unit]
Description=Disable Transparent Huge Pages for Splunk
After=sysinit.target local-fs.target

[Service]
Type=oneshot
ExecStart=/bin/sh -c "echo never > /sys/kernel/mm/transparent_hugepage/enabled"
ExecStart=/bin/sh -c "echo never > /sys/kernel/mm/transparent_hugepage/defrag"
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now disable-thp.service

echo "==> Downloading Splunk"
cd /tmp
wget -q -O splunk.tgz "${SPLUNK_URL}"

echo "==> Extracting to ${SPLUNK_HOME}"
tar xzf splunk.tgz -C /opt
chown -R splunk:splunk ${SPLUNK_HOME}
rm -f /tmp/splunk.tgz

echo "==> First start (accepting licence, seeding admin)"
sudo -u splunk ${SPLUNK_HOME}/bin/splunk start \
    --accept-license --answer-yes --no-prompt \
    --seed-passwd "${SPLUNK_PASS}"

echo "==> Enabling boot-start"
${SPLUNK_HOME}/bin/splunk enable boot-start -user splunk -systemd-managed 1 --accept-license --answer-yes --no-prompt

echo
echo "============================================================"
echo " ${NODE_NAME} ready."
echo " Web UI : http://<this-host-public-ip>:8000   (admin / your password)"
echo " Version: $(sudo -u splunk ${SPLUNK_HOME}/bin/splunk version --accept-license --answer-yes --no-prompt 2>/dev/null | head -1)"
echo
echo " Private IP (use THIS in cluster config, not the public IP):"
echo "   $(hostname -I | awk '{print $1}')"
echo "============================================================"
