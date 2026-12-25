# WSS Mux

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/wssmux.md)

> Rust 1.0.0 documentation · public release pending

WSS Mux is a PRO transport available in Reverse and Direct. It uses secure WebSocket connections.

## Configuration and validation

- Select the appropriate direction and WSS Mux.
- Complete the domain, TLS and connection settings requested by the current wizard.
- Ensure the certificate and domain are valid for the chosen configuration.
- Review endpoint status and certificate-related errors in the logs.

Certificate validation is an essential part of secure operation. Do not disable verification to work around a provisioning error. Use the supported TLS preparation workflow and correct the reported prerequisite.

See [Manager](manager.md) and [Control Center](control-center.md).
