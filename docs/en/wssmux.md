# WSS Mux

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/wssmux.md)

> Rust 1.0.0 documentation · public release pending

WSS Mux is a PRO transport available in Reverse and Direct. The CDN setting is separate from the tunnel direction.

## 1. Choose the connection mode

- **Without CDN:** choose No at the CDN question. CDN domain and public certificate provisioning are not required for the token-pinned non-CDN mode. Keep the required matching tunnel credentials.
- **With CDN / Cloudflare:** choose Yes and use the domain, HTTPS port, path and valid certificate appropriate to the authorized deployment.

## 2. Cloudflare HTTPS ports

Cloudflare's standard HTTPS proxy supports the following ports:

| HTTPS ports |
| --- |
| **443** (standard HTTPS) |
| 2053 |
| 2083 |
| 2087 |
| 2096 |
| 8443 |

For a simple CDN configuration, use 443. Other listed ports require compatible origin routing and service configuration. The edge HTTPS port and the origin listener port are distinct settings when origin-port mapping is used. Do not assume an arbitrary tunnel port is supported by the HTTPS proxy. See [Cloudflare network ports](https://developers.cloudflare.com/fundamentals/reference/network-ports/).

## 3. Use a consistent Cloudflare hostname

Example hostname: `tunnel.example.com` (replace this example with a domain you administer).

| Configuration area | Example hostname |
| --- | --- |
| Server — WSS CDN Host/SNI domain | `tunnel.example.com` |
| Client — Server Address / connection domain | `tunnel.example.com` |
| Client — WSS CDN Host/SNI domain | `tunnel.example.com` |

These are three logical configuration areas, not necessarily three independent prompts. In the shared Control Center wizard, the Server CDN domain/SNI and Connection domain are requested and validated against one another; the matching client settings are shared or populated by the wizard. In Manager, use the same hostname wherever the corresponding fields are presented.

The hostname must match the TLS identity. Keep the WSS path consistent at both endpoints (the default is `/tunnel`). A hostname-only CDN address uses the configured tunnel port; do not assume it always means port 443.

## 4. TLS and certificate requirements

The origin must present a valid certificate and matching private key for the hostname. Use Cloudflare Full (strict) when its certificate requirements are met. The BUB certificate workflow can reuse suitable existing material or prepare a certificate through the supported issuance workflow. Do not disable certificate validation to work around an error.

See [Cloudflare Full (strict)](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/full-strict/).

## 5. Verify the deployment

Review both endpoints' status and logs, the selected HTTPS port, domain consistency, WSS path and certificate status. A successful local diagnostic is not proof of end-to-end Cloudflare connectivity.

See [Manager](manager.md) and [Control Center](control-center.md).
