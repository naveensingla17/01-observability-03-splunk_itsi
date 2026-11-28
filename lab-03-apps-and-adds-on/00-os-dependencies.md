# OS Dependencies

The Splunk Add-on for Unix and Linux collects data by running standard OS tools. Install them on each host the add-on runs on:

```bash
sudo dnf install -y sysstat lsof net-tools procps-ng
```

| Package      | Provides                                  |
|--------------|-------------------------------------------|
| `sysstat`    | `iostat`, `sar`, `mpstat` (CPU, disk I/O) |
| `lsof`       | Open files and sockets                    |
| `net-tools`  | `netstat`, `ifconfig`                     |
| `procps-ng`  | `ps`, `top`, `vmstat`, `free`             |
