# Troubleshooting & support

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/troubleshooting.md)

> Rust v1.0.2 · User guide

## Start with evidence

Identify the installed version, direction, transport, performance profile and approximate time of the issue. Check both endpoints in Manager or Control Center. Record the reported status and recent errors before changing settings or restarting services.

| Symptom | First checks |
| --- | --- |
| Installation or update fails | Supported platform, installer error log, release signature and integrity verification. |
| Configuration saved but no connection | Matching endpoint settings, peer reachability, authentication and service logs. |
| Repeated disconnects | Reconnect events and their timestamps at both endpoints. |
| Throughput declines | Compare equivalent workloads, time windows, resource use and network measurements. |
| Missing monitoring samples | Sample timestamp, endpoint and accounting settings; missing is not necessarily zero. |
| AI recommendation incomplete | Peer selection, measurement scope and confidence; use the [AI Core guide](ai-core.md). |
| PRO option unavailable | License validity and the transport catalog for the selected direction. |

## Collect a useful report

Include the installed version, transport, expected versus actual behavior, approximate time, relevant log excerpts from both endpoints and whether the issue is reproducible. Note configuration changes or service restarts. Redact credentials, tokens, private keys, license codes and private configuration values before sharing a report.

Never bypass signature or integrity checks. Avoid repeated restarts that destroy diagnostic context.

## Official support and licensing

The public release repository distributes signed binary releases; the private product source is not published. FREE and PRO availability depends on the selected direction and transport. PRO production transports require a valid license. Contact official support for current licensing terms and assistance.

- [Installation](installation.md)
- [Monitoring](monitoring.md)
- [Official release](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.2)
- [Support](https://t.me/Bubtunnel_support)
- [License Bot](https://t.me/bub_Licensebot)
