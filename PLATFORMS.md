# Platform Support

Supported prebuilt release targets for `proofvisord` and `pvctl`. All release
archives and `SHA256SUMS` manifests are published at
[ProofVisorAI/proofvisor-releases](https://github.com/ProofVisorAI/proofvisor-releases/releases).

## Prebuilt Binaries (Installer Default)

`curl -fsSL https://proofvisor.com/install.sh | sh` downloads the matching
archive, verifies its SHA-256 checksum, installs `proofvisord` and `pvctl`,
and smoke-runs both binaries on your machine.

| Target | Notes |
|---|---|
| `x86_64-unknown-linux-musl` | **Static binary.** Runs on every x86_64 Linux regardless of glibc age or libc flavor (Ubuntu, Debian, Rocky, Amazon Linux, Fedora, Arch, openSUSE, Alpine, and WSL). |
| `aarch64-unknown-linux-musl` | **Static binary.** Verified on arm64 Ubuntu, Debian, Alpine, and Fedora. |
| `aarch64-apple-darwin` | Verified on macOS 14+ (Apple Silicon). |
| `x86_64-apple-darwin` | Verified on macOS 15 (Intel). |
| `x86_64-unknown-linux-gnu` | Published for environments preferring dynamic glibc builds (requires glibc >= 2.38). The installer defaults to the static musl build on Linux. |

## Receipts Are Portable

A receipt sealed on any supported platform verifies offline with
`pvctl receipt-verify` or at [proofvisor.com/verify/](https://proofvisor.com/verify/)
across architectures and operating systems.

## Windows

Native Windows x64 (`x86_64-pc-windows-msvc`) is published on each release as
`proofvisor-<version>-x86_64-pc-windows-msvc.zip` containing `proofvisord.exe`
and `pvctl.exe`. Download it directly from
[ProofVisorAI/proofvisor-releases](https://github.com/ProofVisorAI/proofvisor-releases/releases).
If you prefer the shell installer (`install.sh`), run it inside WSL2 using the
static Linux binary.

Platform differences on native Windows:

- **Secret-file permissions:** Windows does not use POSIX `0600` mode bits.
  Restrict configuration, signing key, and evidence directories to the service
  account using NTFS ACLs (for example `icacls <dir> /inheritance:r /grant:r "<account>:(OI)(CI)F"`).
- **Graceful shutdown:** Use Ctrl-C / Ctrl-Break or run under WSL for POSIX
  `SIGTERM` handling.
- **Unix domain sockets:** Not available natively on Windows; use TCP loopback
  or WSL.

## Release Verification

Every release publishes signed SHA-256 checksums (`SHA256SUMS`) alongside all
supported platform builds at `ProofVisorAI/proofvisor-releases`.
