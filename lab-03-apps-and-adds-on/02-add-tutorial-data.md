# Add the Splunk Tutorial Data

## 1. Download the Data Files

Download **`tutorialdata.zip`** and **`Prices.csv.zip`** from:

<https://docs.splunk.com/Documentation/Splunk/latest/SearchTutorial/Systemrequirements>

## 2. Start the Upload in Splunk Web

1. Open `http://<EC2-PUBLIC-IP>:8000` and log in with your admin credentials.
2. In the top navigation, go to **Settings** → **Add Data**.
3. Click **Upload** (one of three options: Upload / Monitor / Forward).

## 3. Upload `tutorialdata.zip`

1. Click **Select File**, browse to your `Downloads` folder, select `tutorialdata.zip` and click **Open**.
2. Splunk recognizes it's a compressed file and skips the **Set Source Type** step. Click **Next**.
3. On **Input Settings**, the defaults are fine. Click **Review**.
4. Click **Submit**.
5. When it finishes, click **Start Searching**.

## 4. Upload `Prices.csv.zip`

Repeat step 3, selecting `Prices.csv.zip` instead.

## 5. Verify Ingestion

In the **Search** app, run:

```spl
index=* sourcetype=access_* | head 20
```

You should see raw web-log events. Then run:

```spl
index=* | stats count by sourcetype
```

You should see several sourcetypes (`access_combined`, `secure` and a vendor-sales one) with non-zero counts. This confirms both files were ingested, and you're ready to write KPI-style searches.
