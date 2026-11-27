# 改写示例（兼容层 callback → 新 async，档位 B）

档位 A（只切依赖）可继续用 `ttlock_classic.dart` 等兼容层，无需按本文改写。本文用于档位 B。


## 1. 开锁

**旧**

```dart
TTLock.controlLock(
  lockData,
  TTControlAction.unlock,
  (lockTime, electricQuantity, uniqueId) {
    print('ok $electricQuantity');
  },
  (errorCode, errorMsg) {
    print('fail $errorCode $errorMsg');
  },
);
```

**新**

```dart
import 'package:ttlock_flutter/ttlock.dart';

Future<void> unlock(String lockData) async {
  try {
    final result = await TTLock.lock.controlLock(
      lockData,
      TTControlAction.unlock,
    );
    print('ok ${result.electricQuantity}');
    if (result.lockData != null && result.lockData!.isNotEmpty) {
      // 持久化新 lockData
    }
  } on TTLockException catch (e) {
    print('fail ${e.code} ${e.message}');
  }
}
```

## 2. 扫描锁

**旧**

```dart
TTLock.startScanLock((model) {
  print(model.lockMac);
});
// ...
TTLock.stopScanLock();
```

**新**

```dart
StreamSubscription<TTLockScanModel>? _sub;

void start() {
  _sub?.cancel();
  _sub = TTLock.lock.lockScanLock().listen(
    (model) => print(model.lockMac),
    onError: (e) {
      if (e is TTLockException) print('${e.code} ${e.message}');
    },
  );
}

Future<void> stop() async {
  await _sub?.cancel();
  _sub = null;
}
```

## 3. 初始化锁

**旧**

```dart
TTLock.initLock(
  {
    'lockMac': mac,
    'lockVersion': versionMapOrJson,
    'isInited': false,
  },
  (lockData) { /* save */ },
  (code, msg) { /* fail */ },
);
```

**新**

```dart
try {
  final lockData = await TTLock.lock.initLock(
    TTLockInitParams(
      lockMac: mac,
      lockVersion: version, // TTLockVersion
      isInited: false,
    ),
  );
  // 持久化 lockData，并调用云端锁初始化
} on TTLockException catch (e) {
  // ...
}
```

## 4. 网关连接 + 初始化

**旧**

```dart
TTGateway.connect(mac, (status) { ... }, (c, m) { ... });
TTGateway.init(map, (result) { ... }, (c, m) { ... });
```

**新**

```dart
try {
  final status = await TTLock.gateway.connect(mac);
  final info = await TTLock.gateway.init(
    TTGatewayInitParams(
      // 字段按 flutterSDK/api/gateway.md
    ),
  );
} on TTGatewayException catch (e) {
  print('${e.code} ${e.message}');
}
```

## 5. IC 卡录入（Stream）

**旧**：多个 progress / success / fail 回调。

**新**

```dart
final sub = TTLock.lock
    .lockAddCard(
      lockData,
      // startDate / endDate / cycleList 按需
    )
    .listen(
  (event) {
    // 按 event.phase 更新 UI；成功后读卡号
  },
  onError: (e) { /* TTLockException */ },
  onDone: () {},
);

// 结束录入 / 离开页面
await sub.cancel();
```

## 6. 固件升级（原 `ttlock_upgrade_flutter`）

**旧**

```dart
import 'package:ttlock_upgrade_flutter/ttlock_upgrade.dart';

TtlockUpgrade.startUpgradeLock(
  lockMac,
  lockData,
  firmwarePackage,
  (status, progress) { /* ... */ },
  (newLockData) { /* save */ },
  (code, msg) { /* fail */ },
);
```

**新**（固件包 → `upgradeLockByPackage`，不要用 `upgradeLock`）

```dart
import 'package:ttlock_flutter/ttlock.dart';

final sub = TTLock.upgrade.upgradeLockByPackage(
  lockMac: lockMac,
  lockData: lockData,
  firmwarePackage: firmwarePackage, // 通常为服务端下发的 Base64，不是本地路径
).listen(
  (event) {
    if (event.phase == TTUpgradePhase.progress) {
      print('${event.status} ${event.progress}%');
    } else if (event.phase == TTUpgradePhase.success) {
      // 持久化 event.lockData（若有）
    }
  },
  onError: (e) {
    if (e is TTUpgradeException) {
      print('${e.code} ${e.message}');
    } else if (e is TTUpgradeNotImplementedException) {
      print('平台未实现: $e');
    }
  },
);
// 中止 DFU：await sub.cancel();
```

网络 DFU（有 `clientId` / `accessToken` / `lockId`）用 `TTLock.upgrade.upgradeLock(...)`。premise 下网络 DFU 可能不可用，见 `PLATFORM_API_ZH.md`。

## 7. 依赖：旧仓 → ttlock_flutter_plus（在线）

```yaml
# 前
ttlock_flutter:
  git:
    url: https://github.com/ttlock/ttlock_flutter.git
    path: ttlock_flutter
    ref: main   # 或 premise

# 后
ttlock_flutter:
  git:
    url: https://github.com/ttlock/ttlock_flutter_plus.git
    path: ttlock_flutter
  # 一般不写 ref

# 同时删除
# ttlock_upgrade_flutter: ...
```

## 8. 依赖：premise 整仓 → plus + overrides（本地化）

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

并确保宿主 `android/app/libs/TTLockOnPremise.aar` 存在，iOS 重新 `pod install`。
