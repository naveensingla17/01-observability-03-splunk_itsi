# Splunk Add-on for Unix and Linux

> **Before you start:** Install the [OS dependencies](00-os-dependencies.md) the add-on needs.

## 1. Install the Unix and Linux Add-on

1. In **Apps** → **Find More Apps**, search for **Splunk Add-on for Unix and Linux** (Splunkbase app 833) and click **Install**.
2. This add-on is what collects OS-level data from the host and creates the **entity** in ITE Work. ITE Work itself doesn't collect data; the add-on does.

## 2. Install the Prepackaged Dashboards

Install the **Splunk App for Content Packs** (Splunkbase app 5391) with **Option A** (from Splunk Web) or **Option B** (manual). It also installs the **Content Pack for Unix and Linux Dashboards and Reports**.

### Option A: Install from Splunk Web

In **Apps** → **Find More Apps**, search for **Splunk App for Content Packs** and click **Install**.

### Option B: Manual install

#### 1. Download the package

On your local machine, go to <https://splunkbase.splunk.com/app/5391>, log in and click **Download** (not Install). This saves a `.spl` file to your `Downloads` folder.

#### 2. Copy it to `sh1`

From your local machine:

```bash
scp -i splunk-lab-key.pem ~/Downloads/splunk-app-for-content-packs_*.spl ec2-user@18.141.197.250:/tmp/
```

> **Note:** Splunkbase file names vary slightly by version. Check the exact name in your `Downloads` folder and adjust the command if needed.

#### 3. Extract into `etc/apps`

```bash
ssh -i splunk-lab-key.pem ec2-user@18.141.197.250

sudo tar -xzf /tmp/splunk-app-for-content-packs_*.spl -C /opt/splunk/etc/apps/
```

#### 4. Fix ownership and restart

```bash
sudo chown -R splunk:splunk /opt/splunk/etc/apps/

sudo -u splunk /opt/splunk/bin/splunk restart
```

#### 5. Verify

Refresh Splunk Web and open the **Apps** dropdown. **Splunk App for Content Packs** should be in the list.

<!-- TODO: clean-up step (your notes ended at "Then:") -->

## 3. Open the Dashboards

In the ITE Work menu, open **Infrastructure Overview**, **Entity Overview** and **Entity Analytics**.

These prebuilt views show your entity's health. They're comparable to a Glass Table or Service Analyzer in full ITSI, without the drag-and-drop editor.
