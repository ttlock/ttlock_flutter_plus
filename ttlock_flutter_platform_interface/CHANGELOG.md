## 1.0.0

* 首个稳定版发布；采用 MIT 许可证（Copyright (c) 2026 chensg）。
* 联邦式插件平台契约定型：Pigeon 定义锁 / 网关 / 配件 / 门磁 / 水电表 Host API 与 EventChannel。
* 升级契约 `TTUpgradeHostApi` 与升级 EventChannel；锁 / 网关等升级拆分为网络 DFU 与 `*ByPackage`。
* 统一领域错误枚举（如 `TTLockError` / `TTLockUpgradeError` 等），移除通用 `TTPigeonException`。
* 契约覆盖：`connectAddress`、锁特性位图、蓝牙广播间隔、二维码、`addFaceUrl` / `setAlias`、水电表扫描字段等。
* 配件 / 键盘等错误枚举补充超时相关 case，供 Dart 侧 BleGuard / 超时层使用。

## 0.0.3

* 联邦式插件平台契约：Pigeon 定义锁 / 网关 / 配件 / 门磁 / 水电表 Host API 与 EventChannel。
* 新增升级契约 `TTUpgradeHostApi` 与升级 EventChannel；锁 / 网关等升级拆分为网络 DFU 与 `*ByPackage`。
* 统一领域错误枚举（如 `TTLockError` / `TTLockUpgradeError` 等），移除通用 `TTPigeonException`。
* 契约补充：`connectAddress`、锁特性位图、蓝牙广播间隔、二维码、`addFaceUrl` / `setAlias`、水电表扫描字段等。
* 配件 / 键盘等错误枚举补充超时相关 case，供 Dart 侧 BleGuard / 超时层使用。
