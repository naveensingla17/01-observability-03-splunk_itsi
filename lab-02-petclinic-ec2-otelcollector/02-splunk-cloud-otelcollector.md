# Install the Splunk OpenTelemetry Collector

## 1. Set Up a Splunk Observability Cloud Free Trial

Sign up for a Splunk Observability Cloud free trial. From the trial account, note:

| Item         | Value in this lab |
|--------------|-------------------|
| Realm        | `au0`             |
| Access token | Ingest token from **Settings → Access Tokens** |

## 2. Install the Collector on the PetClinic Host

**On the PetClinic EC2 instance:**

```bash
curl -sSL https://dl.observability.splunkcloud.com/splunk-otel-collector.sh > /tmp/splunk-otel-collector.sh && \
sudo sh /tmp/splunk-otel-collector.sh --realm au0 -- ZNDVdmECzeiRNz7Ze_3l2w --mode agent --with-instrumentation --deployment-environment dev --discovery
```

| Option                          | What it does                                                        |
|---------------------------------|---------------------------------------------------------------------|
| `--realm au0`                   | Sends data to the `au0` Splunk Observability Cloud realm            |
| `-- <token>`                    | Access token (everything after `--`)                                |
| `--mode agent`                  | Runs the collector as a host agent                                  |
| `--with-instrumentation`        | Installs Java/.NET auto-instrumentation (picks up PetClinic)        |
| `--deployment-environment dev`  | Tags telemetry with `deployment.environment=dev`                    |
| `--discovery`                   | Automatically detects supported services on the host                |

Full installer output: [output/01-otelcollector-installation.md](output/01-otelcollector-installation.md).

## 3. Restart PetClinic

Auto-instrumentation only applies to processes started after the install:

```bash
sudo systemctl restart petclinic.service
```

## Reference

| Item                          | Path / Command                                       |
|-------------------------------|------------------------------------------------------|
| Collector environment file    | `/etc/otel/collector/splunk-otel-collector.conf`     |
| Collector config              | `/etc/otel/collector/agent_config.yaml`              |
| Instrumentation config        | `/etc/opentelemetry/injector/`                       |
| Restart the collector         | `sudo systemctl restart splunk-otel-collector`       |
| Collector status              | `sudo systemctl status splunk-otel-collector`        |
