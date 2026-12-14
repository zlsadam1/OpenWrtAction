<div align="center">

![](pic/openwrt-logo.jpg)
<h1>OpenWrt 固件云编译 · immortalwrt / R66S</h1>

[![Build_Multi_Platform(V6)](https://github.com/zlsadam1/OpenWrtAction/actions/workflows/Build_Multi_Platform%28V6%29.yml/badge.svg)](https://github.com/zlsadam1/OpenWrtAction/actions/workflows/Build_Multi_Platform%28V6%29.yml)
![](https://img.shields.io/github/downloads/zlsadam1/OpenWrtAction/total?style=flat-square)
![](https://img.shields.io/github/last-commit/zlsadam1/OpenWrtAction?style=flat-square)
[![](https://img.shields.io/github/license/zlsadam1/OpenWrtAction?style=flat-square)](LICENSE)

[![中文文档](https://img.shields.io/badge/语言-简体中文-blue?style=for-the-badge)](README_CN.md) [![English Docs](https://img.shields.io/badge/Language-English-green?style=for-the-badge)](README.md)

</div>

---

## 这是什么

本仓库 fork 自 [smallprogram/OpenWrtAction](https://github.com/smallprogram/OpenWrtAction)，用于**个人自用固件的云端编译**。已经裁剪为 **单源码、单机型**：

> 只编译 **immortalwrt**（`openwrt-25.12` 分支）的 **R66S** 固件。

原来支持的多平台（openwrt / lede）、多机型（R2S、R4S、X86、K3 等）配置与本地编译脚本已移除，仓库现在只有一条编译链路。

## 构建矩阵

| 源码 | 分支 | 机型 | 编译目标 |
|---|---|---|---|
| [immortalwrt](https://github.com/immortalwrt/immortalwrt) | `openwrt-25.12` | R66S | `rockchip/armv8` → `lunzn_fastrhino-r66s` |

- 固件配置：`config/immortalwrt_config/R66S.config`
- 基础种子：`config/seed/immortalwrt_seed.config`
- 矩阵定义：`compile_script/platforms.sh`（目前 `source_code_platforms=(immortalwrt)`，`immortalwrt_platforms=(R66S)`）

## 如何编译

**手动触发**：仓库 → Actions → 左侧 `Build_Multi_Platform(V6)` → 右侧 **Run workflow**

| 输入 | 说明 |
|---|---|
| `ssh` | 填 `true` 会启动 tmate 会话，可 SSH 进去手动调试（不填则跳过） |
| `force_rebuild` | 填 `true` 忽略 GHCR 缓存，从零全量编译 |

**定时触发**：`Update_Checker` 每 5 天检查一次 immortalwrt 主源码与 feeds 的提交，发现变化会自动派发 `openwrt_source_update_v6` 事件触发编译（用的是仓库内置 `GITHUB_TOKEN`，`repository_dispatch` 属于官方允许的例外，能正常拉起新运行）。

## 产物

每次编译产出一个 Release，tag 形如 `multi-platform_2026.12.14_23.59.00`：

| 内容 | 说明 |
|---|---|
| `immortalwrt-...-r66s-...-squashfs-sysupgrade.img.gz` 等 | 系统固件，按需下载刷机 |
| `buildinfo_immortalwrt_R66S.zip` | 本次编译的全部 ipk，可解压后单独上传安装，不必整机升级 |
| `feeds_packages/` | 从 feeds 编出的软件包备份 |

Actions 里同时保留 5 天的 Artifact 备份（`immortalwrt_R66S_firmware`、`Source_immortalwrt` 等）。

## 工作流一览

| 文件 | 作用 | 触发方式 |
|---|---|---|
| `Build_Multi_Platform(V6).yml` | 主流程：拉源码 → 跑 DIY 脚本 → defconfig → 编译 → 发布 Release | 手动 / `repository_dispatch` |
| `Cache_Multi_Platform(V6).yml` | 只编译工具链与基础包并推缓存，**不发布固件** | 手动 |
| `Update_Checker.yml` | 检测源码是否更新，变了就派发编译；顺带清理旧运行记录与旧 Release | 每 5 天 cron + 手动 |
| `defconfig.yml` | 用种子重新生成/保存 `R66S.config` | 手动 |
| `Retry_Failure_Jobs.yml` | 指定 `run_id` 重跑失败的 job（主流程失败时会自动调用） | 手动 |
| `Close_Stale_Issues_And_PRs.yml` | 每天关闭长期无响应的 issue/PR | 每天 cron |

## 缓存机制（GHCR）

编译产物中体积最大的 `build_dir`、`staging_dir`、`dl` 会打包成分块镜像推到

```
ghcr.io/zlsadam1/openwrt-base-cache-immortalwrt-r66s:latest
```

下次编译先尝试拉取该镜像，命中则秒级恢复上次的工具链与已编包，只编增量部分。`force_rebuild=true` 或 `run_attempt >= 3` 时会跳过缓存。

- 想清缓存：GitHub **Packages** 页面删除 `openwrt-base-cache-immortalwrt-r66s` 即可，下次编译自动重建。
- 缓存命中判断依赖 `stamp` 文件与 `dl/` 时间戳回拨，属于正常现象，不要手动改动仓库里的时间戳逻辑。

## 目录结构

```
.github/workflows/     工作流（见上表）
compile_script/        编译流水线脚本（平台矩阵、defconfig、tag、git log 等）
config/
  immortalwrt_config/  机型配置，目前只有 R66S.config
  seed/                seed 配置与生成配置的说明（seed.md）
diy_script/
  immortalwrt_diy/     part1~3 定制脚本（改 feeds、加包、打补丁）
  custom_feeds_and_packages.sh、custom_packages/  自定义 feed 与包
  immortalwrt_dependence  编译依赖清单（apt 包名）
git_log/               由 CI 自动维护的 git 提交日志
docs/                  文档
platform_immortalwrt.sh、platform_function.sh、wsl2op.sh  本地 WSL 编译脚本
```

## 默认网络参数

```
1. 默认地址：192.168.101.1（网段 192.168.101.0/24）
2. 默认账户：root
3. 默认密码：无
```

> 这些是固件里的编译期默认值，刷机后请第一时间改成自己的。

## 怎么改配置

**推荐：seed 方式**

```bash
# 在 immortalwrt 源码目录里
rm -rf .config && make menuconfig
cat ../OpenWrtAction/config/seed/immortalwrt_seed.config >> .config
make defconfig
cp -f .config ../OpenWrtAction/config/immortalwrt_config/R66S.config
```

也可以用 Actions 里的 `defconfig` 工作流：它会按种子在云端生成一份新的 `R66S.config` 并提交回来。细节见 `config/seed/seed.md`。

**改插件**：直接编辑 `config/immortalwrt_config/R66S.config` 里的 `CONFIG_PACKAGE_xxx=y`，或改 `diy_script/immortalwrt_diy/diy-part*.sh` 里的 feeds/包操作。

**加回其它源码或机型**（例如以后想再编 lede 或其他路由器）：

1. `compile_script/platforms.sh`：把源码加回 `source_code_platforms`，补 `xxx_value` 与 `xxx_platforms=(机型)`；
2. 补 `config/<源码>_config/<机型>.config` 与 `config/seed/<源码>_seed.config`；
3. 补 `diy_script/<源码>_diy/diy-part{1,2,3}.sh` 和 `diy_script/<源码>_dependence`。

## 本地 WSL 编译

`wsl2op.sh` 已固定加载 immortalwrt 配置（不再有平台菜单），需要本地 WSL/Linux 环境已装好编译依赖，并用非 root 用户执行：

```bash
git clone https://github.com/zlsadam1/OpenWrtAction
cd OpenWrtAction
bash wsl2op.sh
```

## 致谢与许可

- 上游项目：[smallprogram/OpenWrtAction](https://github.com/smallprogram/OpenWrtAction)，本仓库沿用其 MIT 许可与版权声明（见 [LICENSE](LICENSE)），并保留了流水线设计、GHCR 缓存方案与 DIY 脚本骨架。
- 源码与软件包来自 [immortalwrt](https://github.com/immortalwrt/immortalwrt)、[openwrt](https://github.com/openwrt/openwrt)、[lede](https://github.com/coolsnowwolf/lede) 及各自 feed 的维护者。
- 感谢社区里每一位提交补丁与反馈问题的朋友。
