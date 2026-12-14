#!/bin/bash
#
# Copyright (c) 2019-2025 SmallProgram <https://github.com/smallprogram>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/smallprogram/OpenWrtAction
# File name: diy-part3.sh
# Description: OpenWrt DIY script part 3
# This script will be executed after `make defconfig` and `make download` to fix certain issues.
#

attempts=$1

echo "DiY script part 3: is Runing"

# 本仓库当前没有 part3 定制项。
# 原先这里只做 smartdns 的版本/hash 修正，smartdns 已从配置中移除，逻辑随之删除。
# 若以后需要在此阶段修正包，直接在本文件追加命令即可（在 openwrt 源码根目录执行）。

echo "DiY script part 3: is Completed"
