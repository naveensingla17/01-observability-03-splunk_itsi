# Distributed Splunk Enterprise Setup

## 1. Create the Security Group

Create a security group named **`splunk-lab-sg`** with the following inbound rules:

| Type       | Port Range | Source                 | Purpose                                 |
|------------|------------|------------------------|-----------------------------------------|
| SSH        | 22         | My IP                  | SSH access to the instances             |
| Custom TCP | 8000       | My IP                  | Splunk Web UI                           |
| All TCP    | 0 - 65535  | `splunk-lab-sg` (self) | Communication between Splunk components |

> **Note:** The self-referencing **All TCP** rule lets every instance in `splunk-lab-sg` reach the others on any port, which covers Splunk's internal ports (8089, 9997, 9887, 8191, 8080).

## 2. Launch the EC2 Instances

Launch **4** instances with these settings:

| Setting        | Value                    |
|----------------|--------------------------|
| AMI            | Amazon Linux 2023        |
| Instance type  | `t3.medium`              |
| Key pair       | `splunk-itsi-lab-key`    |
| Security group | `splunk-lab-sg`          |
| Storage        | 30 GB per instance       |

### Create the key pair

When you create the key pair `splunk-itsi-lab-key`, the browser downloads `splunk-itsi-lab-key.pem`. Restrict its permissions so SSH will accept it:

```bash
chmod 400 splunk-itsi-lab-key.pem
```

### Name the instances

After launch, rename the instances:

| Name   | Role                          |
|--------|-------------------------------|
| `cm1`  | Cluster Manager               |
| `idx1` | Indexer 1                     |
| `idx2` | Indexer 2                     |
| `sh1`  | Search Head                   |

### Instance inventory

| Name   | Public IP        | Private IP      | Instance ID           |
|--------|------------------|-----------------|-----------------------|
| `cm1`  | `13.250.37.219`  | `172.31.23.87`  | `i-069d5591a6e2a7d86` |
| `idx1` | `175.41.184.136` | `172.31.28.214` | `i-07d9737efbe4fcf6e` |
| `idx2` | `13.213.37.41`   | `172.31.24.70`  | `i-02b676dffa2c0deb9` |
| `sh1`  | `54.251.141.54`  | `172.31.21.88`  | `i-0ff0c2b6657b36149` |

> **Note:** Public IPs change when an instance is stopped and started. Update this table and the commands below if they do. The cluster configuration uses `cm1`'s **private** IP.

### Connect over SSH

```bash
ssh -i splunk-itsi-lab-key.pem ec2-user@13.250.37.219    # cm1
ssh -i splunk-itsi-lab-key.pem ec2-user@175.41.184.136   # idx1
ssh -i splunk-itsi-lab-key.pem ec2-user@13.213.37.41     # idx2
ssh -i splunk-itsi-lab-key.pem ec2-user@54.251.141.54    # sh1
```

## 3. Install Splunk Enterprise

The [`splunk-ec2-bootstrap.sh`](splunk-ec2-bootstrap.sh) script installs Splunk, applies the OS tuning Splunk needs, sets the hostname, creates the admin user and enables boot-start. It doesn't configure any cluster role.

### Copy the script to each instance

Run these from your local machine:

```bash
scp -i splunk-itsi-lab-key.pem splunk-ec2-bootstrap.sh ec2-user@13.250.37.219:/tmp/    # cm1
scp -i splunk-itsi-lab-key.pem splunk-ec2-bootstrap.sh ec2-user@175.41.184.136:/tmp/   # idx1
scp -i splunk-itsi-lab-key.pem splunk-ec2-bootstrap.sh ec2-user@13.213.37.41:/tmp/     # idx2
scp -i splunk-itsi-lab-key.pem splunk-ec2-bootstrap.sh ec2-user@54.251.141.54:/tmp/    # sh1
```

### Run the script on each instance

Usage: `sudo bash /tmp/splunk-ec2-bootstrap.sh '<download-url>' '<admin-password>' <hostname>`

**On `cm1`:**

```bash
sudo bash /tmp/splunk-ec2-bootstrap.sh 'https://download.splunk.com/products/splunk/releases/10.4.3/linux/splunk-10.4.3-4174a2deda5d-linux-amd64.tgz' 'Chang3MeN0w!' cm1
```

**On `idx1`:**

```bash
sudo bash /tmp/splunk-ec2-bootstrap.sh 'https://download.splunk.com/products/splunk/releases/10.4.3/linux/splunk-10.4.3-4174a2deda5d-linux-amd64.tgz' 'Chang3MeN0w!' idx1
```

**On `idx2`:**

```bash
sudo bash /tmp/splunk-ec2-bootstrap.sh 'https://download.splunk.com/products/splunk/releases/10.4.3/linux/splunk-10.4.3-4174a2deda5d-linux-amd64.tgz' 'Chang3MeN0w!' idx2
```

**On `sh1`:**

```bash
sudo bash /tmp/splunk-ec2-bootstrap.sh 'https://download.splunk.com/products/splunk/releases/10.4.3/linux/splunk-10.4.3-4174a2deda5d-linux-amd64.tgz' 'Chang3MeN0w!' sh1
```

### Check the Splunk Web UI

Log in as `admin` with the password above:

| Instance | URL                          |
|----------|------------------------------|
| `cm1`    | http://13.250.37.219:8000    |
| `idx1`   | http://175.41.184.136:8000   |
| `idx2`   | http://13.213.37.41:8000     |
| `sh1`    | http://54.251.141.54:8000    |

## 4. Configure the Cluster Manager

**On `cm1`:**

```bash
sudo -u splunk /opt/splunk/bin/splunk edit cluster-config -mode manager -replication_factor 2 -search_factor 2 -secret labsecret123 -cluster_label lab-cluster -auth admin:'Chang3MeN0w!'
```

Set the cluster secret explicitly in `server.conf`, then restart:

```bash
sudo -u splunk sed -i 's/^pass4SymmKey = .*/pass4SymmKey = labsecret123/' /opt/splunk/etc/system/local/server.conf

sudo -u splunk /opt/splunk/bin/splunk restart
```

> **Note:** Without this step the peers didn't join the cluster in this lab. See [Troubleshooting](99-troubleshooting.md#peers-not-joining-the-cluster).

## 5. Configure the Indexer Peers

**On `idx1` and `idx2`:**

```bash
sudo -u splunk /opt/splunk/bin/splunk edit cluster-config -mode peer -manager_uri https://172.31.23.87:8089 -replication_port 9887 -secret labsecret123 -auth admin:'Chang3MeN0w!'

sudo -u splunk /opt/splunk/bin/splunk restart

sudo -u splunk /opt/splunk/bin/splunk enable listen 9997 -auth admin:'Chang3MeN0w!'
```

> **Note:** `https://172.31.23.87:8089` is `cm1`'s private IP and management port. The `-secret` must match the one set on the cluster manager.

## 6. Configure the Search Head

**On `sh1`:**

### Join the search head to the cluster

```bash
sudo -u splunk /opt/splunk/bin/splunk edit cluster-config -mode searchhead -manager_uri https://172.31.23.87:8089 -secret labsecret123 -auth admin:'Chang3MeN0w!'
```

### Forward the search head's own data to the indexers

Point `sh1` at both indexers (`idx1` and `idx2` private IPs, receiving port 9997):

```bash
sudo -u splunk /opt/splunk/bin/splunk add forward-server 172.31.28.214:9997 -auth admin:'Chang3MeN0w!'
sudo -u splunk /opt/splunk/bin/splunk add forward-server 172.31.24.70:9997 -auth admin:'Chang3MeN0w!'
```

### Stop `sh1` from keeping a local copy

Edit `outputs.conf`:

```bash
sudo vi /opt/splunk/etc/system/local/outputs.conf
```

Make it look like this. `indexAndForward = false` stops `sh1` indexing its own data locally, and `useACK = true` makes the indexers confirm receipt:

```ini
[tcpout]
defaultGroup = default-autolb-group
forwardedindex.filter.disable = true
indexAndForward = false

[tcpout:default-autolb-group]
disabled = false
server = 172.31.28.214:9997,172.31.24.70:9997
useACK = true

[tcpout-server://172.31.28.214:9997]

[tcpout-server://172.31.24.70:9997]
```

Because the file was edited as root, give it back to the `splunk` user, then restart:

```bash
sudo chown splunk:splunk /opt/splunk/etc/system/local/outputs.conf

sudo -u splunk /opt/splunk/bin/splunk restart
```

### Verify forwarding

```bash
sudo -u splunk /opt/splunk/bin/splunk list forward-server -auth admin:'Chang3MeN0w!'
```

Both indexers should be listed under **Active forwards**:

```text
Active forwards:
    172.31.24.70:9997
    172.31.28.214:9997
Configured but inactive forwards:
    None
```

## 7. Validate the Cluster

**On `cm1`:**

```bash
sudo -u splunk /opt/splunk/bin/splunk list cluster-peers -auth admin:'Chang3MeN0w!'

sudo -u splunk /opt/splunk/bin/splunk show cluster-status -auth admin:'Chang3MeN0w!'
```

Both peers (`idx1`, `idx2`) should be listed as **Up**, and the replication and search factors should show as met.

**Expected output of `show cluster-status`:**

```text
 Replication factor met
 Search factor met
 All data is searchable
 Indexing Ready YES
 HA Mode: Disabled

 idx1    D29F46D6-7C8F-43B0-A752-379960F5128C    default
     Searchable YES
     Status  Up
     Bucket Count=10

 idx2    E7EADA8B-CDAC-4660-A884-960E4038614E    default
     Searchable YES
     Status  Up
     Bucket Count=13
```

> **Note:** The `WARNING: Server Certificate Hostname Validation is disabled` line at the top of the output is expected in this lab and can be ignored.

If the factors show **not met** or no peers are listed, see [Troubleshooting](99-troubleshooting.md).

## 8. Validate from the Search Head Web UI

Open http://54.251.141.54:8000 (`sh1`), log in as `admin`, and run this search in **Search & Reporting**:

```spl
index=_internal | stats count by splunk_server
```

Results should come from `idx1` and `idx2`. For more checks, see [Validation and Operations Commands](98-commands.md).
