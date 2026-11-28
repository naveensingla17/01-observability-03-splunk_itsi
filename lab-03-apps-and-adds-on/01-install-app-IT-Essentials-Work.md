# Install IT Essentials Work

IT Essentials Work (ITE Work) is a free app based on Splunk IT Service Intelligence.

| Resource                       | Link |
|--------------------------------|------|
| Download (Splunkbase app 5403) | <https://splunkbase.splunk.com/app/5403> |
| Administering ITE Work         | <https://docs.splunk.com/Documentation/ITEWork/latest/Admin/> |
| Introduction to ITE Work       | <https://docs.splunk.com/Documentation/ITEWork/latest/Overview/Intro> |
| ITE Work vs ITSI comparison    | <https://help.splunk.com/en/splunk-observability-cloud/splunk-it-service-intelligence> |

Install it with **Option A** (from Splunk Web) or **Option B** (manual).

## Option A: Install from Splunk Web

1. In Splunk Web, open **Apps** (top-left) → **Find More Apps**.
2. Search for **IT Essentials Work**, click **Install**, log in with your splunk.com account when prompted, and accept the license.
3. This also installs the Splunk App for Infrastructure (SAI) in the background. It's required, and no action is needed from you.

## Option B: Manual Install

### 1. Download the package

On your local machine:

1. Go to <https://splunkbase.splunk.com/app/5403> and log in with your splunk.com account.
2. Click **Download** (not Install). This saves the package to your `Downloads` folder, either as `.spl` (e.g. `it-essentials-work_503.spl`) or `.tgz` (e.g. `splunk-it-essentials-work_4XX.tgz`).

### 2. Copy it to `sh1`

From your local machine, in the folder containing your key:

```bash
# .spl package
scp -i splunk-lab-key.pem ~/Downloads/it-essentials-work_*.spl ec2-user@18.141.197.250:/tmp/

# or .tgz package
scp -i splunk-lab-key.pem ~/Downloads/splunk-it-essentials-work_*.tgz ec2-user@18.141.197.250:/tmp/
```

### 3. Extract into `etc/apps`

```bash
ssh -i splunk-lab-key.pem ec2-user@18.141.197.250
```

Extract the package you copied (a `.spl` file is a `.tgz` archive, so `tar` handles both):

```bash
# .spl package (version 503 used in this lab)
sudo tar -xzf /tmp/it-essentials-work_503.spl -C /opt/splunk/etc/apps/

# or .tgz package
sudo tar -xzf /tmp/splunk-it-essentials-work_*.tgz -C /opt/splunk/etc/apps/
```

> **Note:** The archive has two top-level folders, so this extracts both as separate apps under `etc/apps/`. That's what this multi-app bundle needs; you don't have to pick one.

### 4. Fix ownership and restart

```bash
sudo chown -R splunk:splunk /opt/splunk/etc/apps/

sudo -u splunk /opt/splunk/bin/splunk restart
```

### 5. Verify

Refresh Splunk Web and open the **Apps** dropdown (top-left). **IT Essentials Work** should be in the list.
