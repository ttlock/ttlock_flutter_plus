# 从旧版 ttlock_flutter 迁移到 ttlock_flutter_plus

[English](./MIGRATION.md)

面向仍依赖旧插件仓（`github.com/ttlock/ttlock_flutter`，`ref: main` / `premise`）的开发者。  
新版仓库：[`ttlock/ttlock_flutter_plus`](https://github.com/ttlock/ttlock_flutter_plus)，当前插件约 **0.0.3**。

完整接入说明见 [README_ZH.md](./README_ZH.md)。

## 你是否需要迁移？

- `pubspec.yaml` 仍依赖 `https://github.com/ttlock/ttlock_flutter.git`（`main` 或 `premise`）
- 仍依赖独立包 `ttlock_upgrade_flutter`（`TtlockUpgrade.*`）——升级能力已并入新 SDK

## 两档迁移路径

新 SDK **内置 callback 兼容层**（`ttlock_classic.dart`、`ttgateway.dart`、`ttremotekey.dart`、`ttelectricMeter.dart`、`ttwaterMeter.dart` 等），内部转发到 Future/Stream 实现，方便从旧仓迁过来时**少改甚至暂不改业务代码**。兼容层已标 `@Deprecated`，新功能请优先写新 API。

| 档位 | 做什么 | 业务代码改动量 |
|------|--------|----------------|
| **A. 先切依赖（推荐起步）** | 改 `pubspec` → `ttlock_flutter_plus`；继续用兼容层 API | 通常很小（修编译/少量符号差异即可） |
| **B. 再迁新 API（长期推荐）** | 改为 `import …/ttlock.dart` + `TTLock.lock` / `gateway` / `upgrade` 等 Future/Stream | 按调用面逐步改写 |

可先完成 A 上线，再按模块做 B。

## 新旧主要差异

| 维度 | 旧仓 SDK | 新 SDK（plus） |
|------|----------|----------------|
| 仓库 | `ttlock/ttlock_flutter` | `ttlock/ttlock_flutter_plus` |
| 架构 | 多为单体插件 + MethodChannel | Federated Plugin + Pigeon |
| 推荐入口 | 静态 callback API | `package:ttlock_flutter/ttlock.dart` → `TTLock.lock` / `gateway` / … |
| 兼容入口 | （旧仓本体） | 同风格 callback，见 `ttlock_classic.dart` 等（Deprecated 兼容层） |
| 扫描 / 录入（新 API） | `startXxx` + `stopXxx` 回调 | `Stream.listen`，`subscription.cancel()` 停止 |
| 错误（新 API） | `(code, message)` 失败回调 | `TTLockException` 等 `TT*Exception` |
| 初始化 | 常需 `prepareBTService` | 插件注册即就绪；可用 `TTLock.setBleGuard` / `setTimeouts` |
| 固件升级 | 独立包 `ttlock_upgrade_flutter` | 内置 `TTLock.upgrade`；兼容层侧无独立旧升级包 |

新 API 模块入口：`TTLock.lock` / `gateway` / `remoteKey` / `remoteKeypad` / `doorSensor` / `electricMeter` / `waterMeter` / **`upgrade`**。

## 迁移步骤

### 1. 改依赖（两档都要做）

**在线 / 云端**

```yaml
dependencies:
  ttlock_flutter:
    git:
      url: https://github.com/ttlock/ttlock_flutter_plus.git
      path: ttlock_flutter
  # 一般不写 ref
```

删除 `ttlock_upgrade_flutter`（若有）；升级请改用 `TTLock.upgrade`（或按升级文档改写）。

**本地化（On-Premise）**：主包仍用 plus，再用 `dependency_overrides` 把 android / ios 钉到 `premise`（见 [README_ZH.md](./README_ZH.md)）。放置对应 AAR（`TTLockOnPremise.aar`），iOS 重新 `pod install`。premise 下网络 DFU 能力会收缩，见 [PLATFORM_API_ZH.md](./PLATFORM_API_ZH.md)。

然后执行 `flutter pub get`（团队若用 fvm：`fvm flutter pub get`）。

### 2. 档位 A：继续用兼容层

依赖切到 plus 后，可继续：

```dart
import 'package:ttlock_flutter/ttlock_classic.dart';
// 或 ttgateway.dart / ttremotekey.dart 等
```

业务侧原有 `TTLock.controlLock(..., success, failed)`、`TTGateway.*` 等写法多数可沿用，从而避免一次性大改。  
若 analyze 报 Deprecated，属预期；有编译差异时以兼容层源码与 `@Deprecated` 迁移提示为准。

验证重点：扫描 → 初始化 → 开锁；以及你实际用到的网关 / 配件 / 表计路径。

### 3. 档位 B：迁到 Future / Stream（可选，可分批）

统一：

```dart
import 'package:ttlock_flutter/ttlock.dart';
```

**一次性操作 → `await` + `catch`**

```dart
try {
  final result = await TTLock.lock.controlLock(
    lockData,
    TTControlAction.unlock,
  );
} on TTLockException catch (e) {
  // e.code / e.message
}
```

**扫描 / 录入 / 升级 → `Stream`，离开页面必须 `cancel`**

```dart
final sub = TTLock.lock.lockScanLock().listen((model) { /* ... */ });
await sub.cancel();
```

常见改名（易错）：

| 兼容层 / 旧写法 | 新 API |
|-----------------|--------|
| `TTLock.startScanLock` | `TTLock.lock.lockScanLock()` |
| `TTGateway.startScan` | `TTLock.gateway.gatewayStartScan()` |
| `TTLock.addCard`（过程） | `TTLock.lock.lockAddCard(...)` |
| `TtlockUpgrade.startUpgradeLock(..., firmwarePackage, …)` | `TTLock.upgrade.upgradeLockByPackage(...)`（**不是** `upgradeLock`） |

更多对照与示例：Agent Skill 的 `api-mapping.md` / `examples.md`。

### 4. 清理与验证

- 确认已去掉旧仓依赖与 `ttlock_upgrade_flutter`
- 新 API 路径下删除对 `prepareBTService` 的依赖；Stream 路径用 `cancel` 代替 `stop*`
- `flutter analyze`；按你采用的档位做联调

## 使用 Agent Skill 辅助迁移

仓库自带迁移 skill，可让 AI 按清单改依赖，并按你选择的档位改（或不改）调用点。

| 项 | 说明 |
|----|------|
| Skill 名称 | `ttlock-flutter-migrate-to-plus` |
| 目录 | [`skills/ttlock-flutter-migrate-to-plus/`](./skills/ttlock-flutter-migrate-to-plus/) |
| 主文件 | [SKILL.md](./skills/ttlock-flutter-migrate-to-plus/SKILL.md) |
| API 对照 | [api-mapping.md](./skills/ttlock-flutter-migrate-to-plus/api-mapping.md) |
| 改写示例 | [examples.md](./skills/ttlock-flutter-migrate-to-plus/examples.md) |

**用法建议**

1. 将 skill 目录放到 Agent 可发现位置，或在对话中 `@` 该目录 / `SKILL.md`。
2. 说明宿主工程路径、在线还是 premise，以及档位：**只要切依赖（兼容层）** 还是 **一并改 Future/Stream**。
3. 例如：「按 `ttlock-flutter-migrate-to-plus`，先只把依赖迁到 plus，业务继续用 classic 兼容层」。

## 更多文档

- 接入与权限：[README_ZH.md](./README_ZH.md)
- 三端 / premise API 差异：[PLATFORM_API_ZH.md](./PLATFORM_API_ZH.md)
- 开放平台 Flutter SDK：`integrate` / `conventions` / `api/*` / 场景示例
