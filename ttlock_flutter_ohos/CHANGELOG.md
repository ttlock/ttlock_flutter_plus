## 1.0.0

* 首个稳定版发布；采用 MIT 许可证（Copyright (c) 2026 chensg）。
* OpenHarmony 平台实现定型：Pigeon Host API 对接鸿蒙 TTLock SDK，覆盖锁 / 网关 / 配件 / 门磁 / 水电表等主路径。
* 同步最新 TTLockSDK HAR，导入路径统一为 package-root。
* 注册升级通道并实现锁 / 网关 DFU（含 `upgradeLock` / `upgradeLockByPackage` / `upgradeGateway`）；`onCancel` 可中断升级。
* 网关固件包、水电表 / 键盘升级等在 OHOS 上仍为未实现（见仓库 `PLATFORM_API_ZH.md`）。
* 实现二维码相关 API；契约透传 `connectAddress`。
* 统一原生错误为领域枚举；补齐 `lockConfig` / `featureValue` 枚举映射。
* 对齐水电表扫描字段（version / timestamp）；独立门磁接线与依赖更新。

## 0.0.1

* OpenHarmony 平台实现：Pigeon Host API 对接鸿蒙 TTLock SDK，覆盖锁 / 网关 / 配件 / 门磁 / 水电表等主路径。
* 注册升级通道并实现锁 / 网关 DFU（含 `upgradeLock` / `upgradeLockByPackage` / `upgradeGateway`）；`onCancel` 可中断升级。
* 网关固件包、水电表 / 键盘升级等在 OHOS 上仍为未实现（见仓库 `PLATFORM_API_ZH.md`）。
* 实现二维码相关 API；契约透传 `connectAddress`。
* 统一原生错误为领域枚举；补齐 `lockConfig` / `featureValue` 枚举映射。
* 对齐水电表扫描字段（version / timestamp）；独立门磁接线与依赖更新。
