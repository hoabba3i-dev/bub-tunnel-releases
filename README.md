<p align="center">
  <img src="assets/bub-banner.webp" alt="BUB Tunnel — Welcome to BUB Tunnel" width="100%">
</p>

# BUB TUNNEL

<p align="center">
  <strong>Rust Core · Smart Diagnostics · Unified Management</strong>
</p>

<p align="center">
  <a href="#english-guide"><img src="https://img.shields.io/badge/English-A8D5E5?style=for-the-badge" alt="English"></a>
  <a href="#persian-guide"><img src="https://img.shields.io/badge/%D9%81%D8%A7%D8%B1%D8%B3%DB%8C-A8D5E5?style=for-the-badge" alt="فارسی"></a>
  <a href="https://github.com/hoabba3i-dev/bub-tunnel-releases/releases"><img src="https://img.shields.io/badge/Releases-A8D5E5?style=for-the-badge" alt="Releases"></a>
  <a href="#support"><img src="https://img.shields.io/badge/Support-A8D5E5?style=for-the-badge" alt="Support"></a>
</p>

BUB Tunnel is a Linux network tunneling and management platform with Reverse and Direct modes, multiple transport options, resilient connectivity, and centralized administration.

## Release channels

| Edition | Release | Status |
| --- | --- | --- |
| Rust | `rust-v1.0.0` | Signed release candidate; public release pending |
| Go (legacy) | [v0.91.0](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/v0.91.0) | Current public stable release |

The Rust edition is a substantial rewrite of the BUB core and management experience. Rust and Go use separate release tags and update channels. The current public installer still installs the legacy Go edition until the Rust release and installer are officially switched over.

<a id="english-guide"></a>
## What's new in BUB Rust

- **Rust Core:** rebuilt transport and management runtime, with a unified configuration and transport catalog.
- **Smart Transport Finder & AI Core:** authorized, isolated diagnostic measurements, transport comparisons, historical evidence, adaptive learning and evidence-based recommendations. Incomplete results are reported with their limitations; results from different diagnostic scopes are not treated as equivalent.
- **Unified Manager:** Reverse and Direct setup, transport-specific options, performance profiles, service actions, scheduling, logs and updates.
- **Control Center:** Web Panel and Telegram Bot for multi-node administration, logical tunnels, endpoint operations and health visibility.
- **Advanced monitoring:** endpoint traffic and speed charts, connection quality, resource usage and traffic accounting where enabled.
- **Resilience:** Nexus multipath, HyperTun, Mix Core carrier management and failover, and supported recovery mechanisms.
- **Operational recovery:** encrypted backup and restore, restore points, controller migration and fleet replacement workflows.
- **Release integrity:** signed binary archives, per-binary integrity verification and authenticated updates.

## Rust transport catalog

| Direction | FREE | PRO |
| --- | --- | --- |
| Reverse (15) | TCP Raw · TCP Mux · TLS Mux · UDP Simple | TCP Shadow · WSS Mux · UDP +KCP · TCP Core · ICMP Echo · HyperTun · Nexus · Mix Core · Edge X · IP Spoof · DNS Flex |
| Direct (4) | TCP Mux | TCP Core · WSS Mux · UDP +KCP |

HyperTun was formerly called BUBTun; Mix Core was formerly called BUBMIX. WS Mux and QUIC are not offered for new tunnels in the Rust creation catalog. A valid license is required for PRO production transports. Feature availability depends on the selected direction, configuration and system capabilities.

<a id="control-center"></a>
## Control Center

Manage registered nodes from a central Web Panel or Telegram Bot.

- Create and manage logical tunnels and their two endpoints.
- View endpoint health, traffic, live logs and available diagnostic measurements.
- Perform supported service actions, transport changes, scheduled operations and backup/restore.
- Use Mix Core live carrier status on supported configurations.

The management plane is separate from the transport runtime. Operational prerequisites and network permissions remain necessary.

<a id="installation"></a>
## Installation and updates

**Current public installer (Go legacy):** the following command is unchanged until the Rust release is published. Review the installer before running it.

```bash
curl -fsSL https://raw.githubusercontent.com/hoabba3i-dev/bub-tunnel-releases/main/install.sh | bash
```

Open the Manager after installation with `bub`.

**Rust 1.0.0:** the signed candidate is built for Linux AMD64 (x86-64) and ARM64 (AArch64). The current candidate requires glibc 2.39 or newer. Check the system using `getconf GNU_LIBC_VERSION` before installation. Architecture support alone does not establish compatibility with every Linux distribution.

Rust updates will use the dedicated Rust release channel. Existing Go installations must not be treated as ordinary Rust updates; follow the published migration guidance when available. Preserve configuration and licensing backups before upgrades.

## Documentation

The following existing guides describe the **legacy Go edition**. They remain available for existing installations; some transport names, menus and workflows differ from Rust.

| Topic | English | فارسی |
| --- | --- | --- |
| Installation | [Guide](docs/en/installation.md) | [راهنما](docs/fa/installation.md) |
| Control Center | [Guide](docs/en/control-center.md) | [راهنما](docs/fa/control-center.md) |
| Reverse | [Guide](docs/en/reverse.md) | [راهنما](docs/fa/reverse.md) |
| Direct | [Guide](docs/en/direct.md) | [راهنما](docs/fa/direct.md) |
| WSS Mux | [Guide](docs/en/wssmux.md) | [راهنما](docs/fa/wssmux.md) |
| BUBMIX | [Guide](docs/en/bubmix.md) | [راهنما](docs/fa/bubmix.md) |
| Nexus | [Guide](docs/en/nexus.md) | [راهنما](docs/fa/nexus.md) |
| BUBTun | [Guide](docs/en/bubtun.md) | [راهنما](docs/fa/bubtun.md) |
| Manager | [Guide](docs/en/manager.md) | [راهنما](docs/fa/manager.md) |
| Monitoring | [Guide](docs/en/monitoring.md) | [راهنما](docs/fa/monitoring.md) |

## Signed Rust release packages

The planned public release contains exactly two architecture-specific archives:

- `bub-rust-v1.0.0-linux-amd64.tar.gz`
- `bub-rust-v1.0.0-linux-arm64.tar.gz`

Each Rust archive contains four executables and one signed integrity manifest:

```text
bub
bub-server
bub-client
bub-control-center
integrity.manifest
```

Use only official signed releases. The project source, private signing keys, License Bot source, credentials and private configurations are not distributed in public release assets. Historical Go packages retain their original format.

---

<a id="persian-guide"></a>
# راهنمای فارسی BUB TUNNEL

باب تانل یک پلتفرم ساخت و مدیریت تونل شبکه در لینوکس است. نسخه Rust بازنویسی هسته و بخش‌های مدیریتی BUB با تمرکز بر پایداری، مدیریت متمرکز، تشخیص وضعیت ارتباط و امنیت انتشار است.

| نسخه | وضعیت |
| --- | --- |
| Rust 1.0.0 | کاندید امضاشده؛ در انتظار انتشار عمومی |
| Go 0.91.0 | آخرین نسخه پایدار عمومی فعلی |

## قابلیت‌های نسخه Rust

- **Rust Core:** هسته بازنویسی‌شده، کاتالوگ یکپارچه و تنظیمات هماهنگ ترنسپورت‌ها.
- **AI Core و Smart Transport Finder:** آزمایش کنترل‌شده ترنسپورت‌ها، مقایسه نتایج، تحلیل تاریخچه، یادگیری تطبیقی و پیشنهاد بر اساس شواهد معتبر.
- **Manager:** ساخت Reverse و Direct، پروفایل‌های عملکرد، تنظیمات پایداری، مدیریت سرویس‌ها، لاگ و آپدیت.
- **Control Center:** مدیریت چند نود و تونل‌های منطقی از طریق پنل وب و ربات تلگرام.
- **Advanced Monitoring:** نمودارهای ترافیک و سرعت، کیفیت ارتباط، منابع سیستم و حسابداری ترافیک در صورت فعال بودن.
- **Mix Core، HyperTun و Nexus:** مدیریت Carrierها، بازیابی ارتباط و امکانات چندمسیره در حالت‌های پشتیبانی‌شده.
- **Backup & Recovery:** بکاپ رمزگذاری‌شده، Restore، نقاط بازیابی، انتقال کنترل سنتر و جایگزینی نود.
- **امنیت انتشار:** امضای دیجیتال، کنترل یکپارچگی باینری‌ها و آپدیت احرازشده.

## ترنسپورت‌های نسخه Rust

| جهت تونل | FREE | PRO |
| --- | --- | --- |
| Reverse (۱۵ گزینه) | TCP Raw، TCP Mux، TLS Mux، UDP Simple | TCP Shadow، WSS Mux، UDP +KCP، TCP Core، ICMP Echo، HyperTun، Nexus، Mix Core، Edge X، IP Spoof، DNS Flex |
| Direct (۴ گزینه) | TCP Mux | TCP Core، WSS Mux، UDP +KCP |

HyperTun نام جدید BUBTun و Mix Core نام جدید BUBMIX است. WS Mux و QUIC در فهرست ساخت تونل جدید نسخه Rust ارائه نمی‌شوند. استفاده عملیاتی از ترنسپورت‌های PRO نیازمند لایسنس معتبر است.

<a id="fa-control-center"></a>
## کنترل سنتر

از طریق Web Panel و Telegram Bot می‌توان نودهای ثبت‌شده، تونل‌ها، Endpointها، وضعیت ارتباط، ترافیک، لاگ‌ها و عملیات مدیریتی را در یک محیط متمرکز مشاهده و مدیریت کرد.

<a id="fa-installation"></a>
## نصب و بروزرسانی

**دستور نصب عمومی فعلی همچنان مربوط به نسخه Go است.** پس از انتشار رسمی Rust، نصاب عمومی به کانال جدید منتقل خواهد شد.

```bash
curl -fsSL https://raw.githubusercontent.com/hoabba3i-dev/bub-tunnel-releases/main/install.sh | bash
```

برای ورود به Manager از دستور `bub` استفاده کنید.

کاندید فعلی Rust برای Linux AMD64 و ARM64 ساخته شده و حداقل به glibc 2.39 نیاز دارد. قبل از نصب با دستور `getconf GNU_LIBC_VERSION` نسخه کتابخانه سیستم را بررسی کنید.

کانال آپدیت Rust از نسخه Go مستقل است. انتقال از Go به Rust را طبق راهنمای رسمی مهاجرت انجام دهید؛ قبل از تغییر نسخه از تنظیمات و اطلاعات لایسنس خود نسخه پشتیبان تهیه کنید.

راهنماهای فارسی و انگلیسی نسخه قدیمی در [جدول مستندات](#documentation) در دسترس هستند. بعضی از نام‌ها و مراحل آن‌ها در Rust تغییر کرده‌اند.

## فایل‌های انتشار Rust

برای هر معماری یک آرشیو جداگانه شامل چهار باینری و فایل امضاشده `integrity.manifest` در نظر گرفته شده است. سورس پروژه، کلیدهای خصوصی امضا، سورس ربات لایسنس، توکن‌ها و تنظیمات خصوصی در فایل‌های انتشار عمومی قرار نمی‌گیرند.

---

<a id="support"></a>
## Support & licensing | پشتیبانی و لایسنس

- License Bot: [@bub_Licensebot](https://t.me/bub_Licensebot)
- Support: [@Bubtunnel_support](https://t.me/Bubtunnel_support)
- Telegram channel: [@bub_tunnel](https://t.me/bub_tunnel)

**BUB TUNNEL — One platform. Multiple transport strategies.**
