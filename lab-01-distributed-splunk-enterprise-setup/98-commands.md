# Validation and Operations Commands

## Start and Stop Order

| Action | Order                                   |
|--------|-----------------------------------------|
| Stop   | `sh1` → indexers (`idx1`, `idx2`) → `cm1` |
| Start  | `cm1` → indexers (`idx1`, `idx2`) → `sh1` |

## Final Validation

### `cm1`: cluster health

```bash
sudo -u splunk /opt/splunk/bin/splunk show cluster-status -auth admin:'Chang3MeN0w!'

sudo -u splunk /opt/splunk/bin/splunk list cluster-peers -auth admin | grep -E 'label|status|is_searchable|replication_port'

sudo -u splunk /opt/splunk/bin/splunk show cluster-bundle-status -auth admin
```

### `idx1` and `idx2`: peer status and listeners

```bash
# Splunk is running
sudo -u splunk /opt/splunk/bin/splunk status

# Peer mode and cluster manager address
sudo -u splunk /opt/splunk/bin/splunk btool server list clustering --debug | grep -E 'mode|manager_uri|master_uri|replication_port'

# Receiving port 9997 is enabled
sudo -u splunk /opt/splunk/bin/splunk display listen -auth admin:'Chang3MeN0w!'

# Ports 8089 (management), 9887 (replication) and 9997 (receiving) are listening
ss -tlnp | grep -E '8089|9887|9997'

# Free disk space
df -h /opt/splunk
```

### `sh1`: forwarding and search head join

```bash
sudo -u splunk /opt/splunk/bin/splunk list forward-server -auth admin:'Chang3MeN0w!'

sudo -u splunk /opt/splunk/bin/splunk btool server list clustering --debug | grep -E 'mode|manager_uri|master_uri'

cat /opt/splunk/etc/system/local/outputs.conf
```

> **Note:** Commands with `-auth admin` and no password will prompt for the password.

## End-to-End Searches on `sh1`

Open http://54.251.141.54:8000 and run these in **Search & Reporting**.

**a) Search reaches both indexers:**

```spl
| rest /services/search/distributed/peers | table title status
```

**b) `sh1` is no longer storing its own data** (time range: last 5 minutes):

```spl
index=_internal earliest=-5m | stats count by splunk_server
```

Only `idx1` and `idx2` should appear under `splunk_server`.

**c) Data from all four nodes reaches the cluster** (time range: last 15 minutes):

```spl
index=_internal earliest=-15m | stats count by host, splunk_server
```

**d) Replication check:**

```spl
| rest /services/cluster/manager/peers splunk_server=cm1 | table label status bucket_count
```

## Licensing

**On `cm1`:**

```bash
sudo -u splunk /opt/splunk/bin/splunk list licenses -auth admin
```

## Reboot Survival

**On all four nodes:**

```bash
sudo /opt/splunk/bin/splunk enable boot-start -user splunk
```
