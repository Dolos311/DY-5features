# DYEma（DYYY 底座版）

> 以 **DYYY（huami/DYYY）为底座**：DYYY 有的按需保留/关闭；DYYY 没有的（本地礼物 / 伪装主页 / 续火花+自动触发 / 防误触二次确认）从 DAI 接进来；页面沿用 DYYY。

## 结构
- `Sources/DYYY/`：DYYY 全量源码（底座）。其自身设置页/下载保存/长按面板/IP属地/净化/顶部标签/屏蔽更新等由 DYYY 提供。
- `Sources/Extra/`：从 DAI 接入的扩展（`DAILiveLocalGift`、`DAIJokerProfile`、`DAIAutoSpark`、`DAIConfirmGuard` + 支持类 `DAIConfig/DAITheme/DAISafeHook/DAIVideoExtractor/DAILongPressInjector/DAINoticeView`）。
- `Sources/DYEmaEntry.m`：种子默认值（启用 DYYY 底座、默认屏蔽更新、打开扩展开关）+ 安装扩展模块。

## 需要 / 不需要（对照）
- 保留（DYYY 有）：下载保存、长按面板、IP属地、净化、顶部标签、屏蔽更新、缓存等。
- 新增（DYYY 无 → 从 DAI 接）：本地礼物(虚拟)、伪装主页、续火花+自动触发、防误触(关注/点赞/收藏二次确认)。
- 不需要（DYYY 有但默认关，不启用即等同删除；要彻底删代码可后续逐块裁剪）。

## 构建
```
make clean package
```
（macOS + Theos，rootless）

## 说明
- 本版为 DYYY 底座的首版整合，需在你的 Mac 上编译验证；DAI 扩展默认开，可在需要时接出设置入口。
- 免费开源，请勿付费购买；仅供学习研究。
