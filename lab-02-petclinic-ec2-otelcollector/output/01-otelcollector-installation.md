# Collector Installation Output

Output of the [collector install](../02-splunk-cloud-otelcollector.md) on the PetClinic host (`ip-172-31-29-21`), 28 Nov 2026.

## Summary

| Item                         | Value                                                  |
|------------------------------|--------------------------------------------------------|
| Collector package            | `splunk-otel-collector-0.165.1-1`                      |
| Auto-instrumentation package | `splunk-otel-auto-instrumentation-0.165.1-1`           |
| Realm                        | `au0`                                                  |
| Ingest endpoint              | `https://ingest.au0.observability.splunkcloud.com`     |
| Deployment environment       | `dev`                                                  |
| Instrumented SDKs            | Java, .NET                                             |
| Collector config             | `/etc/otel/collector/agent_config.yaml`                |

> **Note:** Since collector 0.86.0, agent mode listens on `127.0.0.1` instead of `0.0.0.0` by default, so only apps on the same host can send to it.

## Full Output

```text
[root@ip-172-31-29-21 otelcollector]# curl -sSL https://dl.observability.splunkcloud.com/splunk-otel-collector.sh > /tmp/splunk-otel-collector.sh && \
sudo sh /tmp/splunk-otel-collector.sh --realm au0 -- ZNDVdmECzeiRNz7Ze_3l2w --mode agent --with-instrumentation  --deployment-environment dev --discovery
Splunk OpenTelemetry Collector Version: latest
Memory Size in MIB: 512
Realm: au0
Ingest Endpoint: https://ingest.au0.observability.splunkcloud.com
API Endpoint: https://api.au0.observability.splunkcloud.com
HEC Endpoint: https://ingest.au0.observability.splunkcloud.com/v1/log
GODEBUG: 
Splunk OpenTelemetry Auto Instrumentation Version: latest
  Supported Auto Instrumentation SDK(s) to activate: java dotnet
  Deployment environment: dev
  Service name: auto-generated
  AlwaysOn Profiling enabled: false
  AlwaysOn Memory Profiling enabled: false

Last metadata expiration check: 0:13:43 ago on Sat Nov 28 09:37:33 2026.
Package libcap-2.73-1.amzn2023.0.8.x86_64 is already installed.
Dependencies resolved.
Nothing to do.
Complete!
Splunk OpenTelemetry Collector Repository                                                                                                  704  B/s | 821  B     00:01    
Splunk OpenTelemetry Collector Repository                                                                                                   13 kB/s | 3.1 kB     00:00    
Importing GPG key 0xB3CD4420:
 Userid     : "Splunk, Inc. <release@splunk.com>"
 Fingerprint: 58C3 3310 B7A3 54C1 279D B669 5EFA 01ED B3CD 4420
 From       : https://splunk.jfrog.io/splunk/otel-collector-rpm/splunk-B3CD4420.pub
Splunk OpenTelemetry Collector Repository                                                                                                  1.0 MB/s | 8.0 MB     00:07    
Last metadata expiration check: 0:00:07 ago on Sat Nov 28 09:51:23 2026.
Dependencies resolved.
===========================================================================================================================================================================
 Package                                        Architecture                    Version                               Repository                                      Size
===========================================================================================================================================================================
Installing:
 splunk-otel-collector                          x86_64                          0.165.1-1                             splunk-otel-collector                          181 M

Transaction Summary
===========================================================================================================================================================================
Install  1 Package

Total download size: 181 M
Installed size: 491 M
Downloading Packages:
splunk-otel-collector-0.165.1-1.x86_64.rpm                                                                                                 5.0 MB/s | 181 MB     00:36    
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Total                                                                                                                                      4.9 MB/s | 181 MB     00:37     
Splunk OpenTelemetry Collector Repository                                                                                                   13 kB/s | 3.1 kB     00:00    
Importing GPG key 0xB3CD4420:
 Userid     : "Splunk, Inc. <release@splunk.com>"
 Fingerprint: 58C3 3310 B7A3 54C1 279D B669 5EFA 01ED B3CD 4420
 From       : https://splunk.jfrog.io/splunk/otel-collector-rpm/splunk-B3CD4420.pub
Key imported successfully
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                                                                                   1/1 
  Running scriptlet: splunk-otel-collector-0.165.1-1.x86_64                                                                                                            1/1 
  Installing       : splunk-otel-collector-0.165.1-1.x86_64                                                                                                            1/1 
  Running scriptlet: splunk-otel-collector-0.165.1-1.x86_64                                                                                                            1/1 
Created symlink /etc/systemd/system/multi-user.target.wants/splunk-otel-collector.service → /usr/lib/systemd/system/splunk-otel-collector.service.

  Verifying        : splunk-otel-collector-0.165.1-1.x86_64                                                                                                            1/1 

Installed:
  splunk-otel-collector-0.165.1-1.x86_64                                                                                                                                   

Complete!
Last metadata expiration check: 0:01:02 ago on Sat Nov 28 09:51:23 2026.
Dependencies resolved.
===========================================================================================================================================================================
 Package                                                 Architecture                  Version                          Repository                                    Size
===========================================================================================================================================================================
Installing:
 splunk-otel-auto-instrumentation                        x86_64                        0.165.1-1                        splunk-otel-collector                         46 M

Transaction Summary
===========================================================================================================================================================================
Install  1 Package

Total download size: 46 M
Installed size: 104 M
Downloading Packages:
splunk-otel-auto-instrumentation-0.165.1-1.x86_64.rpm                                                                                      4.1 MB/s |  46 MB     00:11    
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------
Total                                                                                                                                      3.9 MB/s |  46 MB     00:11     
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                                                                                   1/1 
  Running scriptlet: splunk-otel-auto-instrumentation-0.165.1-1.x86_64                                                                                                 1/1 
  Installing       : splunk-otel-auto-instrumentation-0.165.1-1.x86_64                                                                                                 1/1 
  Running scriptlet: splunk-otel-auto-instrumentation-0.165.1-1.x86_64                                                                                                 1/1 
  Verifying        : splunk-otel-auto-instrumentation-0.165.1-1.x86_64                                                                                                 1/1 

Installed:
  splunk-otel-auto-instrumentation-0.165.1-1.x86_64                                                                                                                        

Complete!
Backing up /etc/opentelemetry/injector/default_env.conf as /etc/opentelemetry/injector/default_env.conf.bak.20261128-095241
Creating /etc/opentelemetry/injector/default_env.conf
Backing up /etc/opentelemetry/injector/injector.conf as /etc/opentelemetry/injector/injector.conf.bak.20261128-095241
Adding /usr/lib/splunk-instrumentation/libotelinject.so to /etc/ld.so.preload

The Splunk OpenTelemetry Collector for Linux has been successfully installed.

Make sure that your system's time is relatively accurate or else datapoints may not be accepted.

Configuration files:
  Environment file: /etc/otel/collector/splunk-otel-collector.conf
  Collector config: /etc/otel/collector/agent_config.yaml
You can modify any of the above configuration files to customize the collector's behavior.
To apply changes, restart the collector:

  systemctl restart splunk-otel-collector

The Splunk OpenTelemetry Auto Instrumentation package has been installed.
/etc/ld.so.preload has been configured for the instrumentation library at /usr/lib/splunk-instrumentation/libotelinject.so.

The configuration file(s) are located in /etc/opentelemetry/injector/.

Reboot the system or restart the application(s) for auto instrumentation to take effect.

[NOTICE] Starting with version 0.86.0, the collector installer changed its default network listening interface from 0.0.0.0 to 127.0.0.1 for agent mode with default configuration. Please consult the release notes for more information and configuration options.
```
