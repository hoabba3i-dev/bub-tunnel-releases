<p align="center">
  <img src="assets/bub-banner.webp" alt="BUB Tunnel — Rust Edition" width="100%">
</p>

<h1 align="center">BUB TUNNEL</h1>
<p align="center"><strong>Rust Core · Smart Diagnostics · Unified Management</strong></p>
<p align="center">
  <a href="https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1"><img src="https://img.shields.io/badge/Release-v1.0.1%20Stable-20885A?style=for-the-badge" alt="Rust v1.0.1 Stable"></a>
  <img src="https://img.shields.io/badge/Linux-AMD64%20%7C%20ARM64-34495E?style=for-the-badge" alt="Linux AMD64 and ARM64">
  <img src="https://img.shields.io/badge/GLIBC-2.28%2B-34495E?style=for-the-badge" alt="glibc 2.28 or newer">
</p>
<p align="center">
  <a href="#english-guide">English</a> · <a href="#persian-guide">فارسی</a> · <a href="#installation">Install</a> · <a href="https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1">Releases</a> · <a href="#documentation">Documentation</a> · <a href="#support">Support</a>
</p>

BUB Tunnel is a Linux network tunneling and management platform with Reverse and Direct modes, a unified transport catalog, smart diagnostics, resilience features and centralized administration. Version 1.0.0 introduced the rebuilt Rust core. The current stable release is v1.0.1.

<a id="english-guide"></a>
<a id="installation"></a>

## Install or update

Run as root on a supported Debian/Ubuntu-based Linux server:

```bash
curl -fsSL https://raw.githubusercontent.com/hoabba3i-dev/bub-tunnel-releases/main/install.sh | bash
```

The installer selects AMD64 or ARM64, installs prerequisites, downloads the current stable Rust release, and verifies its signed metadata and binary integrity.

- Fresh installation and supported recovery of incomplete installations, with protected data preserved.
- The same command updates a recognized, authenticated Rust installation. Same-version reinstall is supported; downgrades are rejected.
- After installation, the Manager opens in an interactive terminal. Run `bub` to return to the Manager.
- Go and manually deployed development builds are not automatically treated as official Rust installations. Back up your settings and follow the supported uninstall or migration path first.

[Installation and update guide](docs/en/installation.md)

## Release channels

| Edition | Release | Status |
| --- | --- | --- |
| Rust | [v1.0.1](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1) | Current stable release |
| Go | [v0.91.0](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/v0.91.0) | Legacy release |

The Rust and Go update channels are separate. The public main-branch installer now installs Rust.

## What's new in BUB Rust

| Component | Capabilities |
| --- | --- |
| Rust Core | Rebuilt transport and management runtime, unified configuration and transport catalog |
| Manager | Reverse and Direct setup, performance profiles, service actions, scheduling, logs and updates |
| AI Core & Smart Transport Finder | Controlled diagnostics, transport comparison, historical evidence, adaptive learning and recommendations |
| Control Center | Multi-node administration, logical tunnels, endpoint operations, Web Panel and Telegram Bot |
| Advanced Monitoring | Traffic and speed charts, connection quality, resource usage and traffic accounting where enabled |
| Resilience | Nexus multipath, HyperTun, Mix Core carrier management and supported failover/recovery mechanisms |
| Backup & Recovery | Encrypted backups, restore points, controller migration and fleet replacement workflows |
| Release integrity | Signed archives, per-binary integrity verification and authenticated updates |

Diagnostic recommendations depend on the measurements and their confidence; incomplete or differently scoped results are not treated as equivalent.

### v1.0.1 maintenance update

- AI Core: revised multi-peer authentication timeout handling and diagnostics.
- Telegram Bot: improved Offline, Recovered and Warning messages, transport labels and duration formatting.
- Manager: updated the post-install relaunch and version-display behavior for Update and Manual Update.

The 178 targeted source tests passed. The signed release also passed isolated fresh-install, reinstall and v1.0.0-to-v1.0.1 update checks. Live three-node acceptance and an interactive version-changing Manager update remain unverified. If an earlier v1.0.1 build is already installed, use the supported signed same-version reinstall to obtain the revised build; allow for service restarts.

## Transport catalog

| Direction | FREE | PRO |
| --- | --- | --- |
| Reverse (15) | TCP Raw · TCP Mux · TLS Mux · UDP Simple | TCP Shadow · WSS Mux · UDP +KCP · TCP Core · ICMP Echo · HyperTun · Nexus · Mix Core · Edge X · IP Spoof · DNS Flex |
| Direct (4) | TCP Mux | TCP Core · WSS Mux · UDP +KCP |

PRO production transports require a valid license. Options depend on direction, configuration and system capabilities.

<a id="control-center"></a>
## Control Center

Manage registered nodes and logical tunnels from a central Web Panel or Telegram Bot. Inspect endpoint health, traffic, logs and supported diagnostics; perform supported service actions, transport changes, scheduled operations, backup/restore and Mix Core live carrier management. The management plane is separate from the transport runtime.

## Compatibility

| Item | Requirement or verification |
| --- | --- |
| CPU | Linux AMD64 (x86-64) or ARM64 (AArch64) |
| ABI | glibc 2.28 or newer |
| Installation | Debian/Ubuntu-style package management, root access, curl, access to GitHub and package repositories |
| Tested installation | Ubuntu 20.04 on AMD64 and emulated ARM64; Ubuntu 26.04 on AMD64 |
| Minimum ABI startup | Four executables on glibc 2.28 for each architecture; ARM64 via QEMU |

No manual Rust toolchain installation or glibc upgrade is required on a supported system. Compatibility with every distribution is not implied by the glibc ABI alone. A signed v1.0.0-to-v1.0.1 update was verified in an isolated AMD64 environment. Live migration of active systemd services and native ARM64 hardware acceptance remain unverified.

## Documentation

[English documentation index](docs/en/README.md) · [فهرست راهنماهای فارسی](docs/fa/README.md)

| Topic | English | فارسی |
| --- | --- | --- |
| Installation & updates | [Guide](docs/en/installation.md) | [نصب و بروزرسانی](docs/fa/installation.md) |
| Manager | [Guide](docs/en/manager.md) | [مدیریت با Manager](docs/fa/manager.md) |
| Reverse mode | [Guide](docs/en/reverse.md) | [حالت Reverse](docs/fa/reverse.md) |
| Direct mode | [Guide](docs/en/direct.md) | [حالت Direct](docs/fa/direct.md) |
| WSS Mux | [Guide](docs/en/wssmux.md) | [راهنمای WSS Mux](docs/fa/wssmux.md) |
| Mix Core | [Guide](docs/en/mix-core.md) | [راهنمای Mix Core](docs/fa/mix-core.md) |
| HyperTun | [Guide](docs/en/hypertun.md) | [راهنمای HyperTun](docs/fa/hypertun.md) |
| Nexus | [Guide](docs/en/nexus.md) | [راهنمای Nexus](docs/fa/nexus.md) |
| Edge X | [Guide](docs/en/edgex.md) | [راهنمای Edge X](docs/fa/edgex.md) |
| IP Spoof | [Guide](docs/en/ip-spoof.md) | [راهنمای IP Spoof](docs/fa/ip-spoof.md) |
| DNS Flex | [Guide](docs/en/dns-flex.md) | [راهنمای DNS Flex](docs/fa/dns-flex.md) |
| AI Core & Smart Transport Finder | [Guide](docs/en/ai-core.md) | [راهنمای AI Core و Smart Transport Finder](docs/fa/ai-core.md) |
| Control Center | [Guide](docs/en/control-center.md) | [راهنمای Control Center](docs/fa/control-center.md) |
| Advanced monitoring | [Guide](docs/en/monitoring.md) | [مانیتورینگ پیشرفته](docs/fa/monitoring.md) |

## Downloads & release integrity

| Architecture | Signed binary archive |
| --- | --- |
| AMD64 | [bub-rust-v1.0.1-linux-amd64.tar.gz](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/download/rust-v1.0.1/bub-rust-v1.0.1-linux-amd64.tar.gz) |
| ARM64 | [bub-rust-v1.0.1-linux-arm64.tar.gz](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/download/rust-v1.0.1/bub-rust-v1.0.1-linux-arm64.tar.gz) |

Each archive contains `bub`, `bub-server`, `bub-client`, `bub-control-center` and the signed `integrity.manifest`. ReleaseAuth metadata in the [release notes](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1) authenticates the archive hashes.

Use the current **main-branch installer** above rather than the historical installer snapshot attached to the release. The product source, signing private keys, License Bot source, credentials and private configurations are not included in the distributed binary archives.

---

<a id="persian-guide"></a>

# راهنمای فارسی BUB TUNNEL

باب تانل یک پلتفرم ساخت و مدیریت تونل شبکه در لینوکس است. نسخه **Rust v1.0.1** با اصلاحات AI Core و هسته بازنویسی‌شده، مدیریت یکپارچه، تشخیص هوشمند ارتباط، امکانات پایداری و امنیت انتشار، به‌صورت نسخه پایدار عمومی در دسترس است.

<a id="fa-installation"></a>
## نصب و بروزرسانی

روی سرور لینوکسی سازگار با دسترسی root اجرا کنید:

```bash
curl -fsSL https://raw.githubusercontent.com/hoabba3i-dev/bub-tunnel-releases/main/install.sh | bash
```

نصاب رسمی معماری سرور را تشخیص می‌دهد، پیش‌نیازها را نصب می‌کند، آخرین نسخه پایدار Rust را دریافت کرده و امضای انتشار و یکپارچگی باینری‌ها را بررسی می‌کند.

- نصب جدید روی سرور خالی و بازیابی خودکار بقایای قابل بازیابی نصب ناقص همراه با حفظ اطلاعات محافظت‌شده.
- بروزرسانی نسخه رسمی و معتبر Rust با همان دستور؛ نصب مجدد نسخه یکسان نیز پشتیبانی می‌شود.
- ورود مستقیم به Manager پس از نصب موفق در ترمینال تعاملی؛ برای ورود مجدد دستور `bub` را بزنید.
- برای نسخه‌های قدیمی Go یا باینری‌های توسعه‌ای که دستی نصب شده‌اند، ابتدا بکاپ بگیرید و از مسیر رسمی حذف یا مهاجرت استفاده کنید.

[راهنمای کامل نصب و بروزرسانی](docs/fa/installation.md)

## اصلاحات نسخه 1.0.1

- AI Core: اصلاح مدیریت مهلت احراز هویت چند نود و پیام‌های تشخیصی.
- ربات تلگرام: نمایش خواناتر هشدارهای Offline، Recovered و Warning، نام ترنسپورت و مدت قطعی.
- Manager: اصلاح اجرای مجدد Manager و نمایش نسخه پس از نصب موفق در مسیرهای Update و Manual Update.

هر ۱۷۸ آزمون هدفمند سورس موفق بوده‌اند. نصب جدید، نصب مجدد و بروزرسانی امضاشده از 1.0.0 به 1.0.1 نیز در محیط ایزوله تأیید شده‌اند. پذیرش عملی سه نود و بروزرسانی تعاملی Manager بین دو نسخه هنوز تأیید نشده‌اند. اگر ساخت قبلی 1.0.1 را نصب کرده‌اید، برای دریافت ساخت اصلاح‌شده از مسیر رسمی نصب مجدد امضاشده همان نسخه استفاده کنید؛ ممکن است سرویس‌ها مجدداً راه‌اندازی شوند.

## قابلیت‌ها

| بخش | امکانات |
| --- | --- |
| Rust Core | هسته بازنویسی‌شده و کاتالوگ یکپارچه ترنسپورت‌ها |
| Manager | ساخت Reverse و Direct، پروفایل‌های عملکرد، تنظیمات پایداری، مدیریت سرویس، لاگ و آپدیت |
| AI Core و Smart Transport Finder | آزمایش کنترل‌شده، مقایسه ترنسپورت‌ها، تحلیل تاریخچه، یادگیری تطبیقی و پیشنهاد بر اساس شواهد |
| Control Center | مدیریت چند نود، تونل‌های منطقی و Endpointها از پنل وب و ربات تلگرام |
| Advanced Monitoring | ترافیک، سرعت، کیفیت ارتباط، منابع سیستم و حسابداری ترافیک در صورت فعال بودن |
| Mix Core، HyperTun و Nexus | مدیریت Carrierها، بازیابی ارتباط و چندمسیره در حالت‌های پشتیبانی‌شده |
| Backup & Recovery | بکاپ رمزگذاری‌شده، Restore، نقاط بازیابی، انتقال کنترل سنتر و جایگزینی نود |
| امنیت انتشار | امضای دیجیتال، کنترل یکپارچگی باینری‌ها و آپدیت احرازشده |

## ترنسپورت‌های Rust

| جهت تونل | FREE | PRO |
| --- | --- | --- |
| Reverse (۱۵ گزینه) | TCP Raw، TCP Mux، TLS Mux، UDP Simple | TCP Shadow، WSS Mux، UDP +KCP، TCP Core، ICMP Echo، HyperTun، Nexus، Mix Core، Edge X، IP Spoof، DNS Flex |
| Direct (۴ گزینه) | TCP Mux | TCP Core، WSS Mux، UDP +KCP |

استفاده عملیاتی از ترنسپورت‌های PRO نیازمند لایسنس معتبر است.

<a id="fa-control-center"></a>
## کنترل سنتر

مدیریت نودهای ثبت‌شده، تونل‌ها و Endpointها، مشاهده وضعیت ارتباط، ترافیک و لاگ‌ها و انجام عملیات پشتیبانی‌شده از طریق Web Panel و Telegram Bot.

## سازگاری و انتشار

| مورد | وضعیت |
| --- | --- |
| نسخه پایدار فعلی | [Rust v1.0.1](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1) |
| معماری | AMD64 و ARM64 |
| حداقل ABI کتابخانه سیستم | glibc 2.28 |
| سیستم‌های آزموده‌شده برای نصب | Ubuntu 20.04 و Ubuntu 26.04 روی AMD64؛ Ubuntu 20.04 روی ARM64 با QEMU |
| نسخه قدیمی Go | [v0.91.0](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/v0.91.0) |

نیازی به نصب دستی Rust یا ارتقای glibc در سیستم سازگار نیست. سازگاری همه توزیع‌های لینوکس صرفاً با نسخه glibc تضمین نمی‌شود. بروزرسانی واقعی v1.0.0 به v1.0.1 در محیط ایزوله AMD64 بررسی شده است؛ آزمون روی سخت‌افزار واقعی ARM64، مهاجرت سرویس‌های فعال systemd و پذیرش عملی سه نود هنوز تأیید نشده‌اند.

[فهرست راهنماهای فارسی](docs/fa/README.md) · [مستندات انگلیسی](docs/en/README.md) · [فایل‌های رسمی انتشار](https://github.com/hoabba3i-dev/bub-tunnel-releases/releases/tag/rust-v1.0.1)

برای نصب از دستور رسمی شاخه main استفاده کنید؛ فایل install.sh پیوست Release نسخه اولیه نصاب است. آرشیوهای باینری امضاشده منتشر می‌شوند و سورس خصوصی، کلیدهای امضا و اطلاعات محرمانه در آنها قرار ندارند.

---

<a id="support"></a>
## Support & licensing | پشتیبانی و لایسنس

- License Bot: [@bub_Licensebot](https://t.me/bub_Licensebot)
- Support: [@Bubtunnel_support](https://t.me/Bubtunnel_support)
- Telegram channel: [@bub_tunnel](https://t.me/bub_tunnel)

**BUB TUNNEL — One platform. Multiple transport strategies.**
