make menuconfig
## 修改架构，然后执行命令，注意修改最后 config 名称

##### 初始化 immortalwrt config（当前只维护 R66S）
rm -rf .config && make menuconfig && cat ../OpenWrtAction/config/seed/immortalwrt_seed.config >> .config && make defconfig && cp -f .config ../OpenWrtAction/config/immortalwrt_config/R66S.config

##### 初始化 lede(lean) config（当前只维护 R66S）
rm -rf .config && make menuconfig && cat ../OpenWrtAction/config/seed/lede_seed.config >> .config && make defconfig && cp -f .config ../OpenWrtAction/config/lede_config/R66S.config
