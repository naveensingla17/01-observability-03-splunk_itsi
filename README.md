# Splunk Distributed Setup (Lab)

Hands-on lab notes for building a distributed Splunk Enterprise environment on AWS EC2, as groundwork for Splunk ITSI.

## Lab Steps

1. [Distributed Splunk Enterprise setup](01-distributed-splunk-enterprise-setup/01-setup-ec2-instance.md): EC2 instances, Splunk install, indexer cluster and search head
2. [Validation and operations commands](01-distributed-splunk-enterprise-setup/98-commands.md): start/stop order, health checks, end-to-end searches
3. [Troubleshooting](01-distributed-splunk-enterprise-setup/99-troubleshooting.md): peers not joining the cluster

### Default Splunk ports (internal traffic)

| Port | Used for                                                        |
|------|-----------------------------------------------------------------|
| 8000 | Splunk Web                                                      |
| 8089 | Management port (REST API, deployment server, cluster manager) |
| 9997 | Forwarder → Indexer data receiving                              |
| 9887 | Indexer cluster replication                                     |
| 8191 | KV Store                                                        |
| 8080 | Search head cluster replication                                 |

