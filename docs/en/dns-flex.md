# DNS Flex

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/dns-flex.md)

> Rust v1.0.2 · User guide

DNS Flex is a PRO Reverse transport with encrypted DNS transport and resolver failover capabilities.

Review the DNS and endpoint requirements shown by the current wizard. Use authorized DNS infrastructure and verify that the intended service is reachable. Review the status and logs for configuration and connectivity errors. Diagnostic measurements have a specific scope and must not be interpreted as guaranteed production throughput.

## Configuration checklist

1. Confirm the intended endpoints are authorized and the PRO license is valid.
2. Review the DNS prerequisites and fields in the current wizard against your approved infrastructure.
3. Inspect the service and application status on both endpoints after saving.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| DNS or resolver errors | Configured resolver, name resolution and relevant error messages. |
| Authentication or connection errors | Both endpoint settings, license state and recent logs. |
| Low or inconsistent measured throughput | Measurement scope, comparable traffic and resource use; isolated diagnostics are not production benchmarks. |

See [monitoring](monitoring.md) and [troubleshooting](troubleshooting.md).
