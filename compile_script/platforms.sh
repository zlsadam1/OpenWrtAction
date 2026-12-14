#!/bin/bash

# 只构建 R66S：immortalwrt 与 lede 两个源码各出一个 R66S 固件
source_code_platforms=(immortalwrt lede)

immortalwrt_value='{
  "REPO_URL": "https://github.com/immortalwrt/immortalwrt.git",
  "REPO_BRANCH": "openwrt-25.12",
  "CONFIGS": "config/immortalwrt_config",
  "DIY_P1_SH": "diy_script/immortalwrt_diy/diy-part1.sh",
  "DIY_P2_SH": "diy_script/immortalwrt_diy/diy-part2.sh",
  "DIY_P3_SH": "diy_script/immortalwrt_diy/diy-part3.sh"
}'

lede_value='{
  "REPO_URL": "https://github.com/coolsnowwolf/lede",
  "REPO_BRANCH": "master",
  "CONFIGS": "config/lede_config",
  "DIY_P1_SH": "diy_script/lean_diy/diy-part1.sh",
  "DIY_P2_SH": "diy_script/lean_diy/diy-part2.sh",
  "DIY_P3_SH": "diy_script/lean_diy/diy-part3.sh"
}'

# openwrt 源已移出构建列表；空数组保留，兼容 step01/step02 按平台名取数组的分支写法
openwrt_platforms=()
immortalwrt_platforms=(R66S)
lede_platforms=(R66S)

matrix_json="["
source_matrix_json="["

for source_platform in "${source_code_platforms[@]}"; do
    platforms_var="${source_platform}_platforms[@]"
    platforms=("${!platforms_var}")
    value_var="${source_platform}_value"
    value="${!value_var}"

    source_matrix_json+="{\"source_code_platform\":\"${source_platform}\",\"value\":${value}},"
    
    for platform in "${platforms[@]}"; do
        matrix_json+="{\"source_code_platform\":\"${source_platform}\",\"platform\":\"${platform}\",\"value\":${value}},"
    done
done

# 去除末尾的逗号并闭合数组
matrix_json="${matrix_json%,}]"
source_matrix_json="${source_matrix_json%,}]"

# 【关键修复】使用 jq -c 将多行 JSON 压缩为紧凑的单行，确保能安全写入 GITHUB_OUTPUT
COMPRESSED_MATRIX=$(echo "$matrix_json" | jq -c .)
COMPRESSED_SOURCE=$(echo "$source_matrix_json" | jq -c .)

# 打印到控制台方便日志排错 (用 jq 格式化输出)
echo "=== Matrix JSON ==="
echo "$COMPRESSED_MATRIX" | jq .
echo "=== Source Matrix JSON ==="
echo "$COMPRESSED_SOURCE" | jq .

# 安全写入到 GITHUB_OUTPUT
echo "matrix=$COMPRESSED_MATRIX" >> $GITHUB_OUTPUT
echo "source_matrix_json=$COMPRESSED_SOURCE" >> $GITHUB_OUTPUT
