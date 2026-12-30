# Edge X

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/edgex.md)

> Rust v1.0.2 · User guide

Edge X is a PRO Reverse transport designed around multiple carriers. The current creation model uses a four-link configuration.

Review the supported settings and system requirements in the current wizard. Inspect endpoint state, connection quality and recovery information after configuration. Actual throughput and resilience depend on available resources and network conditions. No fixed speed or availability is guaranteed.

## Setup checklist

1. Review the [Reverse guide](reverse.md) and confirm a valid PRO license for the intended endpoints.
2. In Manager or Control Center, verify the selected transport, link settings and matching endpoint configuration before saving.
3. Check both endpoints after creation. Review the connected-link count against the configured target; a running service alone is not proof of connectivity.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| Service active but no connection | Peer status, matching configuration and authentication errors. |
| Fewer links than configured | Link status, recent disconnect/recovery events and resource pressure. |
| Slow or intermittent delivery | Compare equivalent workloads and examine both endpoints over time. |

See [monitoring](monitoring.md) and [troubleshooting](troubleshooting.md). Preserve evidence before changing settings.
