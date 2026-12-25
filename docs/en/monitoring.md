# Advanced monitoring

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/monitoring.md)

> Rust 1.0.0 documentation · public release pending

## Endpoint visibility

Review the reported metrics for each endpoint separately:

- Current and historical traffic and speed.
- Connection quality, including available ping, jitter and packet loss.
- Service health, uptime, active connections and reconnect information.
- CPU, memory and other available resource information.
- Traffic accounting, where enabled.
- Live logs and supported diagnostic results.

## Interpreting charts

Check the time range, units, sample freshness and endpoint label. Missing samples should not be read as zero traffic or confirmed disconnection. A local status or diagnostic measurement is not the same as an end-to-end application availability check.

See [Control Center](control-center.md) and [AI Core](ai-core.md).
