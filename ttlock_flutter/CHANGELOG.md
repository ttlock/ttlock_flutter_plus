## 1.0.0

* 首个稳定版发布；采用 MIT 许可证（Copyright (c) 2026 chensg）。
* 联邦式插件 API 定型：统一入口 `package:ttlock_flutter/ttlock.dart`，模块 `TTLock.lock` / `gateway` / `remoteKey` / `remoteKeypad` / `doorSensor` / `electricMeter` / `waterMeter` / `upgrade`。
* 推荐 API 为强类型 `Future` / `Stream`；扫描、录入、固件升级通过 `StreamSubscription.cancel()` 停止 / 中止。
* 内置固件升级 `TTLock.upgrade`（锁 / 网关 / 水电表 / 键盘的网络 DFU 与固件包 DFU），替代独立包 `ttlock_upgrade_flutter`。
* 升级 API 拆分为网络版与 `*ByPackage`；失败抛 `TTUpgradeException` / `TTUpgradeNotImplementedException`。
* 提供 Deprecated 兼容层（`ttlock_classic.dart`、`ttgateway.dart` 等），便于从旧仓 `ttlock_flutter` 少改业务代码迁仓。
* 新增 `TTLock.setBleGuard` / `setTimeouts`，以及 Future 域 API 的可选单次超时。
* 补齐锁二维码、`addFaceUrl` / `setAlias`、特性位图与蓝牙广播间隔等相关能力。
* iOS 原生 SDK 对齐 CocoaPod `TTLock` 3.7.0；鸿蒙同步 TTLockSDK HAR 并统一 package-root 导入。
* 依赖与子模块改用 ttlock 组织仓库；文档补充根 README 中英文、迁移说明 `MIGRATION(_ZH).md`、三端差异 `PLATFORM_API(_ZH).md`。

## 0.0.3

* Federated Plugin + Pigeon：统一入口 `package:ttlock_flutter/ttlock.dart`，模块 `TTLock.lock` / `gateway` / `remoteKey` / `remoteKeypad` / `doorSensor` / `electricMeter` / `waterMeter` / `upgrade`。
* 推荐 API 为强类型 `Future` / `Stream`；扫描、录入、固件升级通过 `StreamSubscription.cancel()` 停止 / 中止。
* 内置固件升级 `TTLock.upgrade`（锁 / 网关 / 水电表 / 键盘的网络 DFU 与固件包 DFU），替代独立包 `ttlock_upgrade_flutter`。
* 升级 API 拆分为网络版与 `*ByPackage`；失败抛 `TTUpgradeException` / `TTUpgradeNotImplementedException`。
* 提供 Deprecated 兼容层（`ttlock_classic.dart`、`ttgateway.dart` 等），便于从旧仓 `ttlock_flutter` 少改业务代码迁仓。
* 新增 `TTLock.setBleGuard` / `setTimeouts`，以及 Future 域 API 的可选单次超时。
* 补齐锁二维码、`addFaceUrl` / `setAlias`、特性位图与蓝牙广播间隔等相关能力。
* 文档：根 README 中英文、迁移说明 `MIGRATION(_ZH).md`、三端差异 `PLATFORM_API(_ZH).md`；对外仓库 `ttlock_flutter_plus`。
