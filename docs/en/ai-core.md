# AI Core & Smart Transport Finder

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/ai-core.md)

> Rust 1.0.0 documentation · public release pending

## Diagnostic workflows

AI Core provides authorized diagnostics, transport comparison, measurement history and adaptive analysis. Smart Transport Finder evaluates supported candidates using isolated diagnostic rounds with a registered peer. It reports observed speed, latency and available quality evidence.

## Reading results

- A verified round is completed evidence, not an estimate.
- Partial or unavailable candidates retain their reported completion status.
- Recommendations are provisional when evidence is incomplete or confidence is limited.
- Compare only results with compatible measurement scopes. Some isolated codec measurements do not represent full production paths.

Review recommendations alongside the actual workload and connection conditions. A diagnostic result does not authorize a PRO production transport, and diagnostic operation does not guarantee that a specific transport will connect in production.
