# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- **Toolchain & CI Hardening**: Migrated crate and toolchain to Rust Edition 2024 with MSRV `1.88.0` (`#2`), added automated MSRV `1.88.0` verification and `[profile.release]` tuning (`#3`), and added `cargo-deny`, `rustdoc`, `shellcheck`, and release build gates (`#5`).
- **Engine & Tone Mapping**: Bumped runtime Pdfium target and tone-mapper performance, and hardened `%PDF-` header validation (`#1`).

### Fixed
- **Cache, Bounds & Portability**: Enforced `PageLruCache` byte budget, composite rendering dimension bounds, zoom validation, OS-independent mock-fallback unit tests, and documentation alignment (`#4`).

### CI & Dependencies
- **Dependencies & Pdfium Runtime**: Updated `pdfium-render` (`0.9.8`), resolved `serde_json` advisories (`1.0.157`), dropped `chrono`, and aligned `scripts/download_pdfium.sh` to Chromium `8179` (`pdfium_latest`).
- **Workflow Modernization**: Switched macOS tests to `macos-15-intel`, upgraded GitHub Actions to Node 24-compatible majors (`checkout@v7`, `cache@v6`), split parallel lint/fmt/docs/clippy/build jobs, added `cross-platform` check targets (including `aarch64-apple-darwin` and `x86_64-pc-windows-gnu`) to CI and `deny.toml`, pinned `rustsec/actions/cargo-audit-install`, and cleaned up docs and `examples/viewer.rs`.

## [0.1.0] - 2026-09-04

### Added
- **Initial Release**: Headless Pdfium rendering engine, serialized native `PdfiumEngine` with dynamic library discovery and mock fallback, $O(1)$ memory-budgeted `PageLruCache`, ITU-R BT.709 luminosity-preserving dark mode mapper, continuous/single/spread `PdfView` geometry, debounced hot-reload watcher (`PdfReloadDebouncer`), text/link extraction, standalone `viewer` example, and multi-OS CI.
