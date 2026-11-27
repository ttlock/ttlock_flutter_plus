# 兼容层 callback → 新版 Future/Stream 对照（档位 B）

用于 **档位 B**（主动迁新 API）。档位 A 只需切依赖，可继续用兼容层，不必按本表改代码。

以 `ttlock_flutter_plus` 的 `lib/src/tt_*_api.dart`、`README_ZH.md`、`PLATFORM_API_ZH.md`、`MIGRATION_ZH.md` 与 `open-web-md-file/flutterSDK/api/*.md` 为准。

「左列」主要指：

- 旧仓 `ttlock/ttlock_flutter`（`main`/`premise`）上的 callback API，以及
- **plus 内 Deprecated 兼容层**：`ttlock_classic.dart` / `ttgateway.dart` / `ttremotekey.dart` 等（便于少改代码迁仓，**不是**旧仓本身）
- 独立包 `ttlock_upgrade_flutter`

## Import / 类型入口

| 兼容层 / 旧写法 | 新 API |
|-----------------|--------|
| `ttlock_classic.dart` 静态 `TTLock.xxx(callback…)` | `import 'package:ttlock_flutter/ttlock.dart'` → `TTLock.lock.*` |
| `TTGateway` / `ttgateway.dart` | `TTLock.gateway` |
| `TTRemoteKey` / `ttremotekey.dart` | `TTLock.remoteKey` |
| 无线键盘相关静态 API | `TTLock.remoteKeypad` |
| `TTDoorSensor` | `TTLock.doorSensor` |
| `TTElectricMeter` / `ttelectricMeter.dart` | `TTLock.electricMeter` |
| `TTWaterMeter` / `ttwaterMeter.dart` | `TTLock.waterMeter` |
| `package:ttlock_upgrade_flutter/...` / `TtlockUpgrade` | `TTLock.upgrade` |

## 错误处理

| 旧 | 新 |
|----|----|
| `TTFailedCallback(code, message)` | `on TTLockException catch (e)` → `e.code` / `e.message` |
| 网关/配件/表计同类 fail 回调 | 对应 `TT*Exception`（以 `package:ttlock_flutter/errors` 导出为准） |
| 升级 fail 回调 | `TTUpgradeException`；平台未实现 → `TTUpgradeNotImplementedException` |

## 锁 `TTLock.lock`

### 扫描 / 蓝牙

| 旧 | 新 |
|----|----|
| `TTLock.startScanLock(cb)` | `TTLock.lock.lockScanLock().listen(...)` |
| `TTLock.stopScanLock()` | `subscription.cancel()` |
| `TTLock.getBluetoothState(cb)` | `await TTLock.lock.getBluetoothState()` |
| `TTLock.scanWifi(..., progress, finish, fail)` | `TTLock.lock.lockScanWifi(lockData).listen(...)` |

### 初始化 / 重置 / 开关锁

| 旧 | 新 |
|----|----|
| `TTLock.initLock(Map, success, fail)` | `await TTLock.lock.initLock(TTLockInitParams(...))` → `String lockData` |
| `TTLock.resetLock(lockData, success, fail)` | `await TTLock.lock.resetLock(lockData)` |
| `TTLock.resetEkey(lockData, success, fail)` | `await TTLock.lock.resetEkey(lockData)` → `String` |
| `TTLock.verifyLock(mac, …)` | `await TTLock.lock.verifyLock(lockMac)` |
| `TTLock.controlLock(lockData, action, (time, qty, id), fail)` | `await TTLock.lock.controlLock(lockData, action)` → `ControlLockResult` |
| `TTLock.getLockSwitchState(...)` | `await TTLock.lock.getLockSwitchState(lockData)` |
| `TTLock.supportFunction(fn, lockData, cb)` | `await TTLock.lock.supportFunction(fn, lockData)` → `bool` |

### 密码

| 旧 | 新 |
|----|----|
| `createCustomPasscode(...)` | `await TTLock.lock.createCustomPasscode(...)` |
| `modifyPasscode(...)` | `await TTLock.lock.modifyPasscode(...)` |
| `deletePasscode(...)` | `await TTLock.lock.deletePasscode(passcode, lockData)` |
| `resetPasscode` / `getAdminPasscode` | 同名 Future |
| `getAllValidPasscodes` | `await …` → `List<TTPasscodeModel>` |
| `modifyAdminPasscode` | `await TTLock.lock.modifyAdminPasscode(...)` |

### IC 卡 / 指纹 / 人脸 / 掌静脉 / 二维码（过程流）

| 旧 | 新 |
|----|----|
| `addCard(..., progress, success, fail)` | `TTLock.lock.lockAddCard(...).listen`（事件含 phase） |
| `modifyCardValidityPeriod` / `deleteCard` / `clearAllCards` / `getAllValidCards` / `recoverCard` | 同名 Future（参数按新签名） |
| `addFingerprint(...)` | `TTLock.lock.lockAddFingerprint(...).listen` |
| 指纹修改/删除/清空/列表 | 同名 Future |
| `addFace(...)` | `TTLock.lock.lockAddFace(...).listen` |
| 人脸修改/删除/清空 / `addFaceData` | 同名 Future |
| 掌静脉录入 | `TTLock.lock.lockAddPalmVein(...).listen` |
| 二维码增删改查 | `addQrCode` / `modifyQrCodeValidityPeriod` / `deleteQrCode` / `clearAllQrCodes` / `getAllValidQrCodes` |

### 配置 / 记录 / WiFi / 配件绑定

多数「读/写配置、时间、电量、记录、WiFi、酒店电梯、遥控器/门磁绑定」：

- 旧：`void xxx(..., success, fail)`
- 新：`Future<…> TTLock.lock.xxx(...)`（名称以 api 文档为准）

返回 `lockData` 的配置（如远程开锁开关）成功后务必替换本地存储。

## 网关 `TTLock.gateway`

| 旧 | 新 |
|----|----|
| `TTGateway.startScan(cb)` / `stopScan` | `gatewayStartScan().listen` / `cancel` |
| `TTGateway.connect(mac, …)` | `await TTLock.gateway.connect(mac)` |
| `TTGateway.disconnect` | `await TTLock.gateway.disconnect(mac)` |
| `TTGateway.init(...)` | `await TTLock.gateway.init(TTGatewayInitParams(...))` |
| `configIp` / `configApn` | `await TTLock.gateway.configIp` / `configApn` |
| 附近 WiFi | `TTLock.gateway.gatewayGetNearbyWifi(gatewayMac: mac).listen` |
| `enterUpgradeMode` | `await TTLock.gateway.enterUpgradeMode(mac)`（仅进入 DFU 广播态；真正升级走 `TTLock.upgrade`） |

## 无线钥匙 / 键盘

| 旧 | 新 |
|----|----|
| `TTRemoteKey.startScan` / `stopScan` | `TTLock.remoteKey.accessoryStartScanRemoteKey().listen` / `cancel` |
| `TTRemoteKey.init(...)` | `await TTLock.remoteKey.initRemoteKey(mac, lockData, …)` |
| 键盘扫描 | `TTLock.remoteKeypad.accessoryStartScanRemoteKeypad()` |
| 普通/多功能键盘初始化 | `initRemoteKeypad` / `initMultifunctionalKeypad` |
| 键盘录指纹/卡 | `accessoryAddKeypadFingerprint` / `accessoryAddKeypadCard`（Stream） |
| 已存锁 | `getStoredLocks` / `deleteStoredLock` |

## 门磁 `TTLock.doorSensor`

| 旧 | 新 |
|----|----|
| 普通门磁扫描 | `accessoryStartScanDoorSensor()` |
| `initDoorSensor` | `await initDoorSensor(mac, lockData)` |
| 独立门磁扫描 | `accessoryStandaloneDoorSensorStartScan()` |
| 独立门磁初始化 / 特征值 | `standaloneDoorSensorInit` / `standaloneDoorSensorReadFeatureValue` / `standaloneDoorSensorIsSupportFunction` |

锁侧绑定门磁仍在 `TTLock.lock.addDoorSensor` / `deleteDoorSensor` 等。

## 电表 / 水表

| 旧 | 新 |
|----|----|
| `setClientParam` | `electricMeterSetClientParam` / `waterMeterSetClientParam` |
| `startScan` / `stopScan` | `accessoryElectricMeterStartScan` / `accessoryWaterMeterStartScan` + `cancel` |
| `connect` / `disconnect` / `init` / `delete` / … | `electricMeter*` / `waterMeter*` 前缀的 Future |
| 旧参数常叫 meterId | 新 API 设备侧多用 **mac**；云端 id 由业务层自行映射 |

## 固件升级 `TTLock.upgrade`（含原 `ttlock_upgrade_flutter`）

统一入口：`TTLock.upgrade`（`TTUpgradeApi`）。全部返回 `Stream<TTUpgradeEvent>`；`cancel` 中止 DFU；无独立 `stop*`。

| 旧（`TtlockUpgrade` / 其它 callback） | 新 |
|--------------------------------------|----|
| `startUpgradeLock(mac, lockData, firmwarePackage, progress, success, fail)` | `TTLock.upgrade.upgradeLockByPackage(lockMac:, lockData:, firmwarePackage:)` |
| 网络 DFU（`clientId` / `accessToken` / `lockId` + `lockData`/`lockMac`） | `TTLock.upgrade.upgradeLock(...)` |
| `startUpgradeGateway(mac, firmwarePackage, …)` | `upgradeGatewayByPackage(gatewayMac:, firmwarePackage:)` |
| 网关网络 DFU | `upgradeGateway(dfuType:, …)`；Android 同 MAC 再订阅可按 `TTDfuType` 重试 |
| 水电表 / 键盘网络升级 | `upgradeWaterMeter` / `upgradeElectricMeter` / `upgradeKeypad` |
| 水电表 / 键盘包升级 | `upgradeWaterMeterByPackage` 等；**须先** `*SetClientParam`（表计） |
| `startUpgradeOtherDevice` / `…WithPackage` | 按设备类型映射到上表对应 `upgrade*` / `upgrade*ByPackage` |

事件：`phase == progress` → `status` / `progress`；`phase == success` → 锁可能带回新 `lockData`。

平台 / premise 可用性见 `PLATFORM_API_ZH.md` 与 `flutterSDK/api/upgrade.md`（premise 上网络 DFU 常不可用，优先 `*ByPackage`）。

## 命名易错表（务必用右列新名）

| 错误/过时写法 | 正确 |
|---------------|------|
| `TTLock.lock.startScanLock()` | `TTLock.lock.lockScanLock()` |
| `TTLock.lock.addCard`（作 Stream） | `TTLock.lock.lockAddCard` |
| `TTLock.lock.addFingerprint` | `TTLock.lock.lockAddFingerprint` |
| `TTLock.lock.addFace` | `TTLock.lock.lockAddFace` |
| `TTLock.lock.scanWifi` | `TTLock.lock.lockScanWifi` |
| `TTLock.gateway.startScan` | `TTLock.gateway.gatewayStartScan` |
| 静态 `TTLock.controlLock`（无 `.lock`） | `TTLock.lock.controlLock` |
| `TTLock.upgrade.upgradeLock(..., firmwarePackage: …)` | `upgradeLockByPackage`（包升级） |
| 升级仍用 `ttlock_upgrade_flutter` | `TTLock.upgrade.*` |

## 查不到映射时

1. 在宿主里定位旧调用签名  
2. Read `flutterSDK/api/<模块>.md` 同能力章节（升级 → `upgrade.md`）  
3. 或 Grep `ttlock_flutter/lib/src/tt_*_api.dart`  
4. 仍不确定 → 问用户，不要猜测改名
