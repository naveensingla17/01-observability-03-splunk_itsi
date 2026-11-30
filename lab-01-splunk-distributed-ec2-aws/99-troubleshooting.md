# Troubleshooting

## Peers not joining the cluster

### Symptom

On `cm1`, `show cluster-status` reports that nothing is met, and no peers are listed:

```bash
sudo -u splunk /opt/splunk/bin/splunk show cluster-status -auth admin:'Chang3MeN0w!'
```

```text
 Replication factor not met
 Search factor not met
 All data is not searchable
 Indexing Ready NO
 HA Mode: Disabled
```

### 1. Check whether any peers have joined

**On `cm1`:**

```bash
sudo -u splunk /opt/splunk/bin/splunk list cluster-peers -auth admin
```

Empty output means no indexer has registered with the cluster manager.

### 2. Confirm `cm1` is configured as the manager

**On `cm1`:**

```bash
grep -A6 '\[clustering\]' /opt/splunk/etc/system/local/server.conf
```

The output should show `mode = manager`:

```ini
[clustering]
cluster_label = lab-cluster
mode = manager
pass4SymmKey = $7$htjmmoRGsM9JqYFLag0UwTF8MWsCQ6Bf8DPFj5iAgD1WB/XRDxjSUWq2evM=
replication_factor = 2
```

> **Note:** Splunk encrypts `pass4SymmKey` (the `$7$...` value) after a restart, so you can't read the secret from this file.

### 3. Set the cluster secret explicitly

**On `cm1`:** overwrite `pass4SymmKey` with the plain-text secret, then restart. Splunk encrypts it again at startup.

```bash
sudo -u splunk sed -i 's/^pass4SymmKey = .*/pass4SymmKey = labsecret123/' /opt/splunk/etc/system/local/server.conf

sudo -u splunk /opt/splunk/bin/splunk restart
```

The secret must match the `-secret` used on the indexers and the search head.

### 4. Check that `cm1` is reachable from the indexers

**On `idx1` and `idx2`:**

```bash
sudo dnf install -y nmap-ncat

nc -zv 172.31.23.87 8089
```

A `Connected to 172.31.23.87:8089` message means the network path is open. If it fails, check that all instances use the `splunk-lab-sg` security group and that its self-referencing **All TCP** rule is in place.

### Result

After the secret was fixed, the peers registered with `cm1`. Output of `list cluster-peers` on `cm1` (shortened):

```text
D29F46D6-7C8F-43B0-A752-379960F5128C
        host_port_pair:172.31.28.214:8089
        is_searchable:1
        label:idx1
        replication_port:9887
        site:default
        splunk_version:10.4.3
        status:Up
```

Then run `show cluster-status` again. Both factors should show as **met**. See step 7 of the [setup guide](01-setup-ec2-instance.md#7-validate-the-cluster).

# Follow below steps if license break between sh1 and cm1
sudo mkdir -p /root/license-backup
sudo mv /opt/splunk/etc/licenses/fixed-sourcetype_*/*.lic /root/license-backup/
ls /root/license-backup
grep -A3 '^\[license\]' /opt/splunk/etc/system/local/server.conf

If the [license] stanza shows active_group = Enterprise, edit it to active_group = Trial.

## Validate
sudo grep "DistSearch" /opt/splunk/var/log/splunk/splunkd.log | tail -3 should show only old timestamps.
Settings → Indexer Clustering on sh1 should show Searchable and Status Up.
index=_internal | stats count by splunk_server (last 15 minutes) should return idx1 and idx2.