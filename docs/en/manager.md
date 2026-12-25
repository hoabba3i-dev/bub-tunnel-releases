# Manager

[BUB Tunnel](../../README.md) · [Documentation](README.md) · [فارسی](../fa/manager.md)

> Rust 1.0.0 documentation · public release pending

## Overview

Run `bub` to open the Manager after installing Rust. The Manager is the local interface for creating and administering tunnel services.

- Setup Server and Setup Client: choose Reverse or Direct and a supported transport.
- Manage: inspect configuration, service status, logs and available actions.
- AI Core: diagnostic and comparison workflows.
- Control Center: centralized management features.
- Update and Uninstall: release maintenance and installation lifecycle.

## Performance profiles

The current creation profiles are **Low Latency (Recommended)**, Turbo, Stable and Custom. The selected transport determines which settings are applicable. Custom exposes applicable options; a profile name by itself does not guarantee speed or latency.

## Everyday administration

Check both endpoints when diagnosing a logical tunnel. Use service actions and scheduled restarts when appropriate. Back up the configuration before major changes and confirm the saved state after edits. Feature availability depends on the selected transport and license.
