# Echse-Net distcc — CI/CD & Cross-Compilation Examples

Ready-to-use configuration templates for integrating the **[Echse-Net Managed B2B distcc Cluster](https://distcc.echse-net.eu)** with GitHub Actions, GitLab CI, and cross-compilation workflows (Linux ARM/AArch64 & Windows MinGW-w64).

## Live Toolchain Discovery API

The cluster exposes a public, unauthenticated JSON endpoint listing all active GCC toolchains and LLVM Clang versions:

```text
https://distcc.echse-net.eu/api/api.php/chains
```

Quick check from your terminal (requires `curl` and `jq`):

```bash
curl -fsSL https://distcc.echse-net.eu/api/api.php/chains \
  | jq '{clang: .clang_version, chains: [.chains[] | "\(.os) (GCC \(.gcc), \(.glibc)): \(.chain)"]}'
```

You can also use the bundled pre-flight verification script in local builds or CI pipelines:

```bash
# List all active toolchains
./scripts/check-chains.sh

# Verify a specific GCC triplet (and optional major GCC version)
./scripts/check-chains.sh --chain x86_64-linux-gnu --gcc 14

# Verify a specific LLVM Clang version
./scripts/check-chains.sh --clang 22.1
```

## Supported Production Toolchains (Snapshot)

All examples in this repository are aligned with the live toolchains running on the Echse-Net cluster. Always verify live versions via `/api/api.php/chains` or [echse-net.eu/en/distcc-chains](https://echse-net.eu/en/distcc-chains):

| Target OS | Arch | GCC | C Library / Runtime | Binutils | Compiler Triplet (`chain`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Debian 13 (Trixie)** | `x86_64` | 14 | glibc 2.41 | 2.44 | `x86_64-linux-gnu` |
| **Debian 13 (Trixie)** | `i686` | 14 | glibc 2.41 | 2.44 | `i686-linux-gnu` |
| **Raspbian 13** | `aarch64` | 14 | glibc 2.41 | 2.44 | `aarch64-linux-gnu` |
| **Raspbian 13** | `arm` | 14 | glibc 2.41 | 2.44 | `arm-linux-gnueabihf` |
| **Gentoo** | `x86_64` | 16 | glibc 2.43 | 2.47 | `x86_64-pc-linux-gnu` |
| **Gentoo** | `i686` | 16 | glibc 2.43 | 2.47 | `i686-pc-linux-gnu` |
| **Gentoo** | `aarch64` | 16 | glibc 2.43 | 2.47 | `aarch64-unknown-linux-gnu` |
| **Gentoo** | `arm` (v7a) | 16 | glibc 2.43 | 2.47 | `armv7a-unknown-linux-gnueabihf` |
| **Gentoo** | `arm` (v6j) | 16 | glibc 2.43 | 2.47 | `armv6j-unknown-linux-gnueabihf` |
| **Windows 64-bit** | `x86_64` | 16 | MinGW-w64 14 | 2.47 | `x86_64-w64-mingw32` |
| **Windows 32-bit** | `i686` | 16 | MinGW-w64 14 | 2.47 | `i686-w64-mingw32` |

- **LLVM Clang:** `21.1`, `22.1`, `23.1` (native and multi-target cross-compilation via `--target=...`).

## Why Echse-Net distcc for CI/CD?

- **Exact Debian 13 (Trixie) CI Match:** Run builds inside `debian:trixie` for a 1:1 match with the cluster's `x86_64-linux-gnu` GCC 14 / glibc 2.41 toolchain.
- **Automated Pre-Flight Checks:** Pipelines query `/api/api.php/chains` before compiling so toolchain mismatches fail fast with a clear log message.
- **Linux & Windows Cross-Compilation:** Offload ARM/AArch64 embedded builds as well as Windows `MinGW-w64` 32/64-bit builds from Linux workstations or CI runners.
- **RAM-Only Isolation (`tmpfs`):** Preprocessed compilation units are compiled strictly in volatile RAM with zero persistent disk writes and discarded immediately after returning object files.
- **Flexible Secure Access:** Connect via auto-generated **WireGuard VPN** profiles or authorize static CI runner IPs using automated **IP Whitelisting** (`/.well-known/distcc-verify.txt`).
- **Predictable B2B Prepaid Billing:** Pure prepaid in EUR (EU VAT / Reverse Charge invoices) billed down to **1 ms** of actual CPU time. No subscription, no credit card stored on file, and a hard cap at zero balance — a runaway CI loop can never cause a surprise cloud bill.

### Measured Real-World Speedups (Gentoo, GCC)

| Project | Machine | Arch | Local Build | With Echse-Net distcc | Speedup |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **LibreOffice 25.2.7.2** | Intel Core i7-4720HQ (16 GB) | `x86_64` | 4h 19min (`-j10`) | **57min** (`-j10`) | **4.5×** |
| **SeaMonkey 2.53.23** | Intel Core i7-4720HQ (16 GB) | `x86_64` | 1h 13min (`-j10`) | **19min** (`-j10`) | **3.8×** |
| **LibreOffice 25.2.7.2** | Intel Atom N270 (2 GB) | `i686` | 59h 34min (`-j2`) | **10h 20min** (`-j10`) | **5.8×** |

Full benchmark reports (including ARM / AArch64 tests on Raspberry Pi): [echse-net.eu/en/distcc-tests](https://echse-net.eu/en/distcc-tests)

---

## Repository Structure

```text
.
├── .github/workflows/build-distcc.yml   # GitHub Actions (API check + WireGuard + debian:trixie GCC 14)
├── gitlab-ci/
│   ├── whitelist/.gitlab-ci.yml         # GitLab CI (API check + Static Runner IP Whitelist, debian:trixie)
│   └── wireguard/.gitlab-ci.yml         # GitLab CI (API check + WireGuard VPN inside Runner, debian:trixie)
├── scripts/
│   └── check-chains.sh                  # Query & verify live toolchains via /api/api.php/chains
├── cross-compile/
│   ├── linux-arm-gcc.sh                 # ARM / AArch64 GCC cross-compile (Raspbian 13 & Gentoo triplets)
│   ├── windows-mingw.sh                 # Windows 32/64-bit cross-compile (MinGW-w64 14, GCC 16)
│   ├── clang-cross.sh                   # LLVM Clang 21.1 / 22.1 / 23.1 multi-target cross-compile
│   └── raspberry-pi-autogen.sh          # Real-world Autotools flags used in Raspberry Pi 3B benchmarks
└── sample-project/                      # Minimal C++17 CMake project for quick verification
    ├── CMakeLists.txt
    └── src/
        ├── main.cpp
        └── compute.cpp
```

---

## Quick Start

### 1. Prerequisites

1. Create a B2B account at [distcc.echse-net.eu](https://distcc.echse-net.eu) and activate a prepaid package or evaluation promo code.
2. Choose your connection method in the dashboard:
   - **WireGuard VPN (recommended for GitHub Actions & developer machines):** Generate and download your `wg0.conf` file in the **WireGuard** tab.
   - **Static IP Whitelist (recommended for self-hosted GitLab CI / Jenkins runners):** Add your runner's public IP and verify ownership via `/.well-known/distcc-verify.txt`.
3. Copy your `DISTCC_HOSTS` string from the dashboard.

### 2. Required CI Secrets / Variables

| Variable / Secret | Required For | Description |
| :--- | :--- | :--- |
| `ECHSE_DISTCC_HOSTS` | All setups | Host list from the Echse-Net dashboard (e.g., `10.x.x.x/16,lzo`). |
| `ECHSE_WG_CONF` | WireGuard setups | Full contents of your WireGuard `.conf` file (in GitLab CI, set variable type to **File**). |

---

## Important CI/CD Tips & Troubleshooting

### Always Pass Explicit Compiler Triplets

Because the cluster simultaneously serves multiple toolchains (e.g., Debian 13 `x86_64-linux-gnu` GCC 14 and Gentoo `x86_64-pc-linux-gnu` GCC 16), invoke the compiler with its explicit triplet name so `distccd` routes jobs to the exact matching compiler:

```bash
cmake -S sample-project -B build -G Ninja \
  -DCMAKE_C_COMPILER=x86_64-linux-gnu-gcc \
  -DCMAKE_CXX_COMPILER=x86_64-linux-gnu-g++ \
  -DCMAKE_C_COMPILER_LAUNCHER=distcc \
  -DCMAKE_CXX_COMPILER_LAUNCHER=distcc
```

### Verify Remote Execution on First Run

During initial setup, set these environment variables so `distcc` fails loudly instead of silently falling back to local compilation:

```bash
export DISTCC_FALLBACK=0
export DISTCC_VERBOSE=1
```

Once you confirm in the logs that compilation jobs execute remotely (and appear in your Echse-Net dashboard statistics), switch `DISTCC_FALLBACK=1` for production resilience.

### WireGuard in CI Environments

- **Split-tunnel routing:** Ensure `AllowedIPs` in your WireGuard `[Peer]` section routes only the Echse-Net cluster subnet (not `0.0.0.0/0`), otherwise the CI runner will lose connectivity to GitHub/GitLab control servers.
- **DNS handling:** The workflow examples strip any `DNS =` line from `wg0.conf` (`sed -i '/^DNS/d'`) so the runner keeps its native CI DNS resolver.
- **GitHub Actions design:** The workflow checks `/api/api.php/chains` first, brings up WireGuard on the `ubuntu-latest` host VM, and runs the build inside `debian:trixie` with `--network=host`, combining clean WireGuard setup with a 1:1 Debian 13 GCC 14 environment.
- **Docker-based GitLab Runners:** Running `wg-quick` inside a container requires `cap_add = ["NET_ADMIN"]` in the runner's `config.toml` (or use the **IP Whitelist** variant instead, which requires no elevated container capabilities).

---

## Support

Need help tuning your pipeline or requesting an additional toolchain?
- Email: `support-distcc@echse-net.eu`
- Portal: [distcc.echse-net.eu](https://distcc.echse-net.eu)
- Live Toolchains API: `https://distcc.echse-net.eu/api/api.php/chains`
