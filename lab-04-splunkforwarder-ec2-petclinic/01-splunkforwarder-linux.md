# Install the Splunk Universal Forwarder on Linux

Install the Universal Forwarder (UF) on the EC2 host you want to monitor, and send its logs to the indexers from [Lab 1](../lab-01-splunk-distributed-ec2-aws/01-setup-ec2-instance.md).

## 1. Download the Forwarder

Download page: <https://www.splunk.com/en_us/download/universal-forwarder.html>

**On the host**, download the RPM package (used in this lab):

```bash
wget -O splunkforwarder-10.6.2.5-b07ce3b48d58.x86_64.rpm "https://download.splunk.com/products/universalforwarder/releases/10.6.2.5/linux/splunkforwarder-10.6.2.5-b07ce3b48d58.x86_64.rpm"
```

Or the `.tgz` package:

```bash
wget -O splunkforwarder-10.6.2.5-b07ce3b48d58-linux-amd64.tgz "https://download.splunk.com/products/universalforwarder/releases/10.6.2.5/linux/splunkforwarder-10.6.2.5-b07ce3b48d58-linux-amd64.tgz"
```

## 2. Install and Start the Forwarder

```bash
sudo dnf install -y splunkforwarder-10.6.2.5-b07ce3b48d58.x86_64.rpm

sudo /opt/splunkforwarder/bin/splunk start --accept-license
```

On first start you're asked to create the admin user. This lab used `admin` / `changeme`.

### Reset the admin password with `user-seed.conf`

To change the admin password (here to `Chang3MeN0w!`, the password used in the rest of this lab), seed new credentials and make Splunk re-read them.

Create the seed file:

```bash
sudo nano /opt/splunkforwarder/etc/system/local/user-seed.conf
```

```ini
[user_info]
USERNAME = admin
PASSWORD = Chang3MeN0w!
```

Give it to the forwarder's service user:

```bash
sudo chown splunkfwd:splunkfwd /opt/splunkforwarder/etc/system/local/user-seed.conf
```

Splunk only reads `user-seed.conf` when there's no `etc/passwd` file, so move the existing one aside and restart:

```bash
sudo /opt/splunkforwarder/bin/splunk stop
sudo mv /opt/splunkforwarder/etc/passwd /opt/splunkforwarder/etc/passwd.bak
sudo /opt/splunkforwarder/bin/splunk start
```

Check the new login works:

```bash
sudo /opt/splunkforwarder/bin/splunk list forward-server -auth admin:'Chang3MeN0w!'
```

> **Tip:** On a fresh install, create `user-seed.conf` **before** the first start to skip the admin prompt entirely.

### Enable start at boot

```bash
sudo /opt/splunkforwarder/bin/splunk enable boot-start
```

## 3. Point the Forwarder at the Indexers

Use the private IPs of `idx1` and `idx2`, receiving port 9997.

First check that both indexers are reachable on port 9997:

```bash
sudo dnf install -y nmap-ncat

nc -zv 172.31.28.214 9997
nc -zv 172.31.24.70 9997
```

Each should report `Connected`. If not, check that this host is in the `splunk-lab-sg` security group and that `enable listen 9997` was run on the indexers.

Then add the indexers:

```bash
sudo /opt/splunkforwarder/bin/splunk add forward-server 172.31.28.214:9997 -auth admin:'Chang3MeN0w!'
sudo /opt/splunkforwarder/bin/splunk add forward-server 172.31.24.70:9997 -auth admin:'Chang3MeN0w!'

sudo /opt/splunkforwarder/bin/splunk restart

sudo /opt/splunkforwarder/bin/splunk list forward-server -auth admin:'Chang3MeN0w!'
```

Both indexers should be listed under **Active forwards**.

## 4. Monitor System Logs

Amazon Linux 2023 logs to the systemd journal by default, so `/var/log/messages` and `/var/log/secure` don't exist until `rsyslog` is installed:

```bash
sudo dnf install -y rsyslog
sudo systemctl enable --now rsyslog

ls -l /var/log/messages /var/log/secure
```

Add `/var/log/messages` as a monitored input, sending it to the `main` index:

```bash
sudo /opt/splunkforwarder/bin/splunk add monitor /var/log/messages -index main

sudo /opt/splunkforwarder/bin/splunk restart

sudo /opt/splunkforwarder/bin/splunk status
```

## 5. Validate in Splunk Web

On `sh1`, run this search:

```spl
index=* | stats count by index, splunk_server
```

Events in `main` from `idx1` and `idx2` confirm the forwarder's data is reaching the cluster.

## Change the Admin Password (optional)

If you know the current password, you can change it directly instead of using `user-seed.conf`:

```bash
sudo /opt/splunkforwarder/bin/splunk edit user admin -password 'YourNewPassword123!' -auth admin:changeme
```