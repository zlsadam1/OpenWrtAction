<div align="center">

![](pic/openwrt-logo.jpg)
<h1>OpenWrt Cloud Build · immortalwrt / R66S</h1>

[![Build_Multi_Platform(V6)](https://github.com/zlsadam1/OpenWrtAction/actions/workflows/Build_Multi_Platform%28V6%29.yml/badge.svg)](https://github.com/zlsadam1/OpenWrtAction/actions/workflows/Build_Multi_Platform%28V6%29.yml)
![](https://img.shields.io/github/downloads/zlsadam1/OpenWrtAction/total?style=flat-square)
![](https://img.shields.io/github/last-commit/zlsadam1/OpenWrtAction?style=flat-square)
[![](https://img.shields.io/github/license/zlsadam1/OpenWrtAction?style=flat-square)](LICENSE)

[![中文文档](https://img.shields.io/badge/语言-简体中文-blue?style=for-the-badge)](README_CN.md) [![English Docs](https://img.shields.io/badge/Language-English-green?style=for-the-badge)](README.md)

</div>

---

## What is this

A personal fork of [smallprogram/OpenWrtAction](https://github.com/smallprogram/OpenWrtAction) used to build **one** firmware in the cloud.

> It only builds **immortalwrt** (`openwrt-25.12`) for **R66S**.

All other sources (openwrt, lede) and devices (R2S, R4S, X86, K3, ...) were removed, including their local build scripts. There is exactly one build lane left.

## Build matrix

| Source | Branch | Device | Target |
|---|---|---|---|
| [immortalwrt](https://github.com/immortalwrt/immortalwrt) | `openwrt-25.12` | R66S | `rockchip/armv8` → `lunzn_fastrhino-r66s` |

- Device config: `config/immortalwrt_config/R66S.config`
- Base seed: `config/seed/immortalwrt_seed.config`
- Matrix definition: `compile_script/platforms.sh` (`source_code_platforms=(immortalwrt)`, `immortalwrt_platforms=(R66S)`)

## How to build

**Manual**: Actions → `Build_Multi_Platform(V6)` → **Run workflow**

| Input | Meaning |
|---|---|
| `ssh` | set to `true` to open a tmate session for live debugging |
| `force_rebuild` | set to `true` to ignore the GHCR cache and build from scratch |

**Scheduled**: `Update_Checker` runs every 5 days, compares the immortalwrt source and feed commits, and dispatches `openwrt_source_update_v6` when something changed. It uses the built-in `GITHUB_TOKEN` — `repository_dispatch` is one of the documented exceptions that still create a new workflow run.

## Output

Each run creates a Release tagged like `multi-platform_2026.12.14_23.59.00`:

| Item | Description |
|---|---|
| `immortalwrt-...-r66s-...-squashfs-sysupgrade.img.gz` etc. | firmware images |
| `buildinfo_immortalwrt_R66S.zip` | every ipk built in this run, install single packages without reflashing |
| `feeds_packages/` | package backup taken from the feeds |

Artifacts (`immortalwrt_R66S_firmware`, `Source_immortalwrt`, ...) are kept for 5 days as a backup.

## Workflows

| File | Purpose | Trigger |
|---|---|---|
| `Build_Multi_Platform(V6).yml` | main pipeline: source → DIY scripts → defconfig → compile → Release | manual / `repository_dispatch` |
| `Cache_Multi_Platform(V6).yml` | build toolchain and base packages only, push cache, **no Release** | manual |
| `Update_Checker.yml` | detect upstream changes and dispatch a build; also prunes old runs/releases | cron every 5 days + manual |
| `defconfig.yml` | regenerate/save `R66S.config` from the seed | manual |
| `Retry_Failure_Jobs.yml` | rerun failed jobs by `run_id` (called automatically on failure) | manual |
| `Close_Stale_Issues_And_PRs.yml` | close stale issues/PRs | daily cron |

## Cache (GHCR)

`build_dir`, `staging_dir` and `dl` are packed into chunked layers and pushed to

```
ghcr.io/zlsadam1/openwrt-base-cache-immortalwrt-r66s:latest
```

A build tries to pull that image first; on a hit the toolchain and previously built packages are restored in seconds and only the delta is compiled. `force_rebuild=true` or `run_attempt >= 3` skips the cache.

- To wipe the cache: delete `openwrt-base-cache-immortalwrt-r66s` on the **Packages** page; it is recreated on the next build.
- Cache hits rely on `stamp` files and the `dl/` timestamp rollback logic — leave that alone.

## Layout

```
.github/workflows/     workflows (see table above)
compile_script/        pipeline scripts (matrix, defconfig, tags, git log)
config/
  immortalwrt_config/  device configs, currently only R66S.config
  seed/                seed configs and how-to (seed.md)
diy_script/
  immortalwrt_diy/     part1~3 customisation hooks (feeds, packages, patches)
  custom_feeds_and_packages.sh, custom_packages/  extra feeds and packages
  immortalwrt_dependence  apt package list for the runner
git_log/               commit logs maintained by CI
docs/                  documentation
platform_immortalwrt.sh, platform_function.sh, wsl2op.sh  local WSL build helpers
```

## Default network settings

```
1. Address : 192.168.101.1 (subnet 192.168.101.0/24)
2. User    : root
3. Password: none
```

> Compile-time defaults baked into the image — change them right after flashing.

## Tweaking

**Seed workflow (recommended)**

```bash
# inside the immortalwrt source tree
rm -rf .config && make menuconfig
cat ../OpenWrtAction/config/seed/immortalwrt_seed.config >> .config
make defconfig
cp -f .config ../OpenWrtAction/config/immortalwrt_config/R66S.config
```

The `defconfig` workflow does the same in CI and commits the result. See `config/seed/seed.md`.

**Packages**: edit `CONFIG_PACKAGE_xxx=y` in `config/immortalwrt_config/R66S.config`, or adjust the feeds/package steps in `diy_script/immortalwrt_diy/diy-part*.sh`.

**Re-adding a source or device** (e.g. lede, or another router):

1. add it back to `source_code_platforms` in `compile_script/platforms.sh` with its `xxx_value` and `xxx_platforms=(model)`;
2. add `config/<source>_config/<model>.config` and `config/seed/<source>_seed.config`;
3. add `diy_script/<source>_diy/diy-part{1,2,3}.sh` and `diy_script/<source>_dependence`.

## Local WSL build

`wsl2op.sh` now loads the immortalwrt profile directly (no platform menu). Requires a prepared WSL/Linux toolchain and a non-root user:

```bash
git clone https://github.com/zlsadam1/OpenWrtAction
cd OpenWrtAction
bash wsl2op.sh
```

## Credits & license

- Upstream: [smallprogram/OpenWrtAction](https://github.com/smallprogram/OpenWrtAction). This fork keeps its MIT license and copyright notices (see [LICENSE](LICENSE)) and reuses its pipeline design, GHCR cache strategy and DIY script skeleton.
- Sources and packages come from [immortalwrt](https://github.com/immortalwrt/immortalwrt), [openwrt](https://github.com/openwrt/openwrt), [lede](https://github.com/coolsnowwolf/lede) and their feed maintainers.
- Thanks to everyone who filed issues and sent patches.
