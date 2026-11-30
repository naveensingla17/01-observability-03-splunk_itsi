# Splunk ITSI Labs

Hands-on lab notes for building a distributed Splunk Enterprise environment on AWS EC2, sending application telemetry to Splunk, and working with IT Essentials Work as groundwork for Splunk ITSI.

## Labs

### Lab 1: Distributed Splunk Enterprise on EC2

1. [Set up the distributed environment](lab-01-splunk-distributed-ec2-aws/01-setup-ec2-instance.md): EC2 instances, Splunk install, indexer cluster and search head
2. [Validation and operations commands](lab-01-splunk-distributed-ec2-aws/98-commands-urls.md): start/stop order, health checks, end-to-end searches, URLs
3. [Troubleshooting](lab-01-splunk-distributed-ec2-aws/99-troubleshooting.md): peers not joining the cluster

### Lab 2: PetClinic on EC2 with the Splunk OpenTelemetry Collector

1. [Install the PetClinic application](lab-02-petclinic-ec2-otelcollector/01-install-petclinic.md)
2. [Install the Splunk OpenTelemetry Collector](lab-02-petclinic-ec2-otelcollector/02-splunk-cloud-otelcollector.md)

### Lab 3: Apps and Add-ons

0. [OS dependencies](lab-03-apps-and-adds-on/00-os-dependencies.md)
1. [Install IT Essentials Work](lab-03-apps-and-adds-on/01-install-app-IT-Essentials-Work.md)
2. [Add the Splunk tutorial data](lab-03-apps-and-adds-on/02-add-tutorial-data.md)
3. [Splunk Add-on for Unix and Linux](lab-03-apps-and-adds-on/03-add-on-for-Unix-Linux.md)

### Lab 4: Splunk Universal Forwarder on EC2

1. [Install the Universal Forwarder on Linux](lab-04-splunkforwarder-ec2/01-splunkforwarder-linux.md)

## Default Splunk Ports (internal traffic)

| Port | Used for                                                        |
|------|-----------------------------------------------------------------|
| 8000 | Splunk Web                                                      |
| 8089 | Management port (REST API, deployment server, cluster manager) |
| 9997 | Forwarder → Indexer data receiving                              |
| 9887 | Indexer cluster replication                                     |
| 8191 | KV Store                                                        |
| 8080 | Search head cluster replication                                 |
