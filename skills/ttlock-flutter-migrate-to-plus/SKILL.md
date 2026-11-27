---
name: ttlock-flutter-migrate-to-plus
description: >-
  Use when a Flutter app still depends on the legacy ttlock_flutter git repo
  (ref main / premise on ttlock/ttlock_flutter) or ttlock_upgrade_flutter, and
  needs to move to ttlock_flutter_plus — either dependency-only with the
  callback compatibility layer, or a full rewrite to Future/Stream APIs.
---

# ttlock_flutter：旧仓 → ttlock_flutter_plus

将宿主 App 从旧插件仓（`ttlock/ttlock_flutter` 的 `main` 在线 / `premise` 本地化）迁到 **`ttlock/ttlock_flutter_plus`**。

新 SDK 提供两档路径：

| 档位 | 说明 |
|------|------|
| **A. 只切依赖** | 改 `pubspec`；继续用 **兼容层**（`ttlock_classic.dart` / `ttgateway.dart` / `ttremotekey.dart` 等），业务代码少改或不改 |
| **B. 再迁新 API** | 改为 `ttlock.dart` 的 `TTLock.lock` / `gateway` / `upgrade` 等 **Future / Stream** |

> `ttlock_classic.dart` 等是 **plus 内的 Deprecated 兼容层**（转发到新实现），**不是**旧仓 SDK。勿把「仍在用 classic」当成未迁依赖。  
> 对外依赖以仓库 `README_ZH.md` / [MIGRATION_ZH.md](../../MIGRATION_ZH.md) 为准。插件约 **0.0.3**。

## 何时启用

- 依赖仍是 `github.com/ttlock/ttlock_flutter.git`（`ref: main` / `premise`）
- 要改成 `github.com/ttlock/ttlock_flutter_plus.git`
- 去掉 `ttlock_upgrade_flutter` / `TtlockUpgrade.*`
- 「先只切依赖、继续用 classic」「再改成 Future/Stream」

## 执行前确认

向用户确认（未知则先问再改）：

1. **目标工程路径**（宿主 App，不是插件仓库本身）
2. **打包形态**：在线（云端 AAR/`TTLock` Pod）还是本地化（On-Premise）
3. **迁移档位**：**A** 只改依赖 + 保留兼容层（默认若用户未说要改 API）；**B** 改 `pubspec` + 调用点迁 Future/Stream

文档真源（按需 Read，勿凭记忆编造方法名）：

| 资源 | 路径 |
|------|------|
| 人类迁移说明 | 仓库 `MIGRATION_ZH.md` / `MIGRATION.md` |
| 插件 README（依赖 URL 真源） | 仓库 `README_ZH.md` / `ttlock_flutter/README.md` |
| 三端差异 / premise 升级收缩 | 仓库 `PLATFORM_API_ZH.md` |
| 开放平台 Flutter 文档 | `open-web-md-file/flutterSDK/`（`api/*.md` 等） |
| 新 API 源码 | `ttlock_flutter/lib/src/tt_*_api.dart`（含 `tt_upgrade_api.dart`） |
| 兼容层源码 | `ttlock_flutter/lib/ttlock_classic.dart` 等 |
| 旧→新对照（档位 B） | 本 skill 的 [api-mapping.md](api-mapping.md) |
| 改写示例（档位 B） | 本 skill 的 [examples.md](examples.md) |

**依赖 URL / AAR 以 `README_ZH.md` 为准**（`integrate.md` 可能仍写旧仓 URL，勿照抄）。  
档位 B 方法名以 `tt_*_api.dart` / `flutterSDK/api/*.md` 为准；classic 里部分 `@Deprecated` 文案可能过时（如写 `startScanLock`，实际新 API 为 `lockScanLock`）。

## 进度清单

```
迁移进度:
- [ ] 1. 盘点当前依赖与调用面（含 ttlock_upgrade_flutter）
- [ ] 2. 改 pubspec → ttlock_flutter_plus（+ 按需 premise overrides）
- [ ] 3. 原生产物 / 权限核对（AAR、Pod、Manifest、Info.plist）
- [ ] 4a. 档位 A：保留兼容层 import，修编译差异后停在此档（若用户选 A）
- [ ] 4b. 档位 B：统一 import 到 ttlock.dart + callback → Future/Stream（若用户选 B）
- [ ] 5. 删除 ttlock_upgrade_flutter；按档位处理 prepareBTService
- [ ] 6. fvm flutter pub get + analyze，修编译错误
- [ ] 7. 交付摘要（写明档位 A 或 B）
```

---

## 1. 盘点

```bash
rg -n "ttlock_flutter|ttlock_flutter_android|ttlock_flutter_ios|ttlock_upgrade_flutter|ttlock_flutter_plus|ref:" pubspec.yaml
rg -n "ttlock_classic|ttgateway|ttremotekey|ttelectricMeter|ttwaterMeter|ttlock_flutter\.dart|ttlock_upgrade|prepareBTService|TtlockUpgrade" --glob '*.dart'
rg -n "TTLock\.(startScan|stopScan|initLock|controlLock|addCard|addFingerprint)|TTGateway\.|TTRemoteKey\.|TTElectricMeter\.|TTWaterMeter\.|TTDoorSensor\.|TtlockUpgrade\." --glob '*.dart'
```

记录：git URL / `ref`、overrides、是否依赖 upgrade 旧包、调用文件列表、用户选择的档位。

## 2. 改 `pubspec.yaml`

### 2.1 在线 / 云端（原 `main`）

```yaml
dependencies:
  ttlock_flutter:
    git:
      url: https://github.com/ttlock/ttlock_flutter_plus.git
      path: ttlock_flutter
```

- **不要**再依赖旧仓 `ttlock/ttlock_flutter` 的 `main` / `premise` 作为主包
- 一般**不需要** override android/ios
- **删除** `ttlock_upgrade_flutter`（能力在 `TTLock.upgrade`；档位 A 若业务仍调 `TtlockUpgrade`，须改为升级新 API 或暂留并明确告知用户）

### 2.2 本地化 On-Premise

主包用 **plus**，overrides 钉 **`premise`**：

```yaml
dependencies:
  ttlock_flutter:
    git:
      url: https://github.com/ttlock/ttlock_flutter_plus.git
      path: ttlock_flutter

dependency_overrides:
  ttlock_flutter_android:
    git:
      url: https://github.com/2000Heart/ttlock_flutter_android.git
      ref: premise
  ttlock_flutter_ios:
    git:
      url: https://github.com/2000Heart/ttlock_flutter_ios.git
      ref: premise
```

override URL 须与插件 `pubspec.yaml` 一致。premise 网络 DFU 收缩见 `PLATFORM_API_ZH.md`。

```bash
fvm flutter pub get
```

## 3. 原生产物与权限

| 形态 | Android AAR（宿主 `android/app/libs/`） | iOS |
|------|----------------------------------------|-----|
| 在线 | `ttlock-release.aar` | CocoaPod `TTLock` |
| 本地化 | `TTLockOnPremise.aar` | 切 premise 后 `pod install` |

勿混用两套 AAR/Pod；权限见 `README_ZH.md`。缺 AAR → `Could not find :TTLockOnPremise:` / `:ttlock-release:`。

## 4a. 档位 A — 保留兼容层

允许继续：

```dart
import 'package:ttlock_flutter/ttlock_classic.dart';
// 或 ttgateway.dart / ttremotekey.dart / ttelectricMeter.dart / ttwaterMeter.dart 等
```

- **不要**为了「去掉 Deprecated」强行改完全部调用点（除非用户选了档位 B）
- 修编译错误与行为差异即可；Deprecated 告警可保留并在交付摘要说明
- 独立升级包仍须处理（见步骤 5）

档位 A 完成后可直接跳到步骤 6。

## 4b. 档位 B — 迁到 Future / Stream

**推荐最终入口：**

```dart
import 'package:ttlock_flutter/ttlock.dart';
```

| 兼容层 | 新 API |
|--------|--------|
| `ttlock_classic.dart` 静态 `TTLock.*` | `TTLock.lock.*` |
| `ttgateway.dart` | `TTLock.gateway` |
| `ttremotekey.dart` | `TTLock.remoteKey` |
| 无线键盘相关 | `TTLock.remoteKeypad` |
| 门磁相关 | `TTLock.doorSensor` |
| `ttelectricMeter` / `ttwaterMeter` | `TTLock.electricMeter` / `waterMeter` |
| `ttlock_upgrade_flutter` | `TTLock.upgrade` |

模块：`lock` / `gateway` / `remoteKey` / `remoteKeypad` / `doorSensor` / `electricMeter` / `waterMeter` / `upgrade`。

详细对照 [api-mapping.md](api-mapping.md)；范例 [examples.md](examples.md)。

### Future

| 兼容层 | 新 |
|--------|----|
| `success` + `failed(code, message)` | `await` + `on TT*Exception catch (e)` |
| 多出参成功回调 | 返回模型（如 `ControlLockResult`） |
| `Map` 传 `initLock` | `TTLockInitParams` 等 |

### Stream

| 兼容层 | 新 |
|--------|----|
| `startXxx` + `stopXxx` | `listen` + `cancel` |
| `TtlockUpgrade.startUpgrade*` | `TTLock.upgrade.upgradeXxx(...).listen`；`cancel` 中止 DFU |

易错名：`lockScanLock` / `lockAddCard` / `lockAddFingerprint` / `lockAddFace` / `lockScanWifi` / `gatewayStartScan`；固件包用 **`upgradeLockByPackage`**，不是 `upgradeLock`。

异常：`TTLockException`、网关/配件/表计 `TT*Exception`、`TTUpgradeException` / `TTUpgradeNotImplementedException`。

其它：`prepareBTService` 可删；可用 `setBleGuard` / `setTimeouts`；`lockData` 变更须持久化；BLE 并发互斥；表计先 `*SetClientParam`、设备侧用 **mac**；查 `PLATFORM_API_ZH.md`。

## 5. 清理

两档都要：

- 删除 `pubspec` 中的 `ttlock_upgrade_flutter`，并把升级调用迁到 `TTLock.upgrade`（或明确未迁项）

档位 B 额外：

- 删除 `prepareBTService`；`stopScan*` → `StreamSubscription.cancel`
- 业务自封装的 callback 包装可改为 `Future`/`Stream`

档位 A：**不要**为清 Deprecated 而删除仍在用的兼容层 import。

## 6. 验证

```bash
fvm flutter pub get
fvm flutter analyze
```

iOS：`cd ios && pod install && cd ..`

- 档位 A：Deprecated 告警可接受；关注真实编译错误与 AAR/Pod
- 档位 B：勿用 classic Deprecated 文案猜新方法名；升级勿把固件包塞进 `upgradeLock`
- premise 网络 DFU：见 `PLATFORM_API_ZH.md`

联调：扫描 → 初始化 → 开锁；（档位 B）Stream `cancel`；升级进度 / 中止 / 新 `lockData`。

## 7. 交付摘要

1. 档位 **A 或 B**
2. `pubspec` 最终形态；是否移除 upgrade 旧包
3. 调用点：未改（兼容层）或改动文件/模块分布
4. `analyze` 结果（含是否仍有兼容层 Deprecated 告警）

## 反例（禁止）

- 主包仍指向旧仓 `ttlock/ttlock_flutter`，却声称已迁 plus
- 把 plus 内的 `ttlock_classic` 说成「还在用旧 SDK / 未迁移」
- 用户只要档位 A，却强行全量改 Future/Stream
- 本地化只改 plus 却不 override 到 `premise`
- 档位 B 下把固件包塞进 `upgradeLock`；或 `listen` 从不 `cancel`
- 照抄过期 `integrate.md` 依赖 URL
