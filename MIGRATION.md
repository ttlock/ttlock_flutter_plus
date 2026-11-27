# Migrating from legacy ttlock_flutter to ttlock_flutter_plus

[中文文档](./MIGRATION_ZH.md)

For apps still depending on the legacy plugin repo (`github.com/ttlock/ttlock_flutter`, `ref: main` / `premise`).  
New repo: [`ttlock/ttlock_flutter_plus`](https://github.com/ttlock/ttlock_flutter_plus). Plugin version ~**0.0.3**.

Full integration guide: [README.md](./README.md).

## Do you need to migrate?

- `pubspec.yaml` still depends on `https://github.com/ttlock/ttlock_flutter.git` (`main` or `premise`)
- You still depend on standalone `ttlock_upgrade_flutter` (`TtlockUpgrade.*`) — upgrade is built into the new SDK

## Two migration tiers

The new SDK **ships a callback compatibility layer** (`ttlock_classic.dart`, `ttgateway.dart`, `ttremotekey.dart`, `ttelectricMeter.dart`, `ttwaterMeter.dart`, etc.). It forwards to the Future/Stream implementation so you can switch repos with **little or no business-code rewrite**. The layer is `@Deprecated` (prefer the new API for new work).

| Tier | What you do | App code churn |
|------|-------------|----------------|
| **A. Switch dependency first (recommended start)** | Point `pubspec` at `ttlock_flutter_plus`; keep using the compatibility APIs | Usually small (fix compile / minor symbol diffs) |
| **B. Move to the new API later (recommended long-term)** | `import …/ttlock.dart` + `TTLock.lock` / `gateway` / `upgrade` Futures/Streams | Rewrite call sites gradually |

You can ship A first, then do B module by module.

## What’s different?

| Area | Legacy repo SDK | New SDK (plus) |
|------|-----------------|----------------|
| Repo | `ttlock/ttlock_flutter` | `ttlock/ttlock_flutter_plus` |
| Stack | Often monolith + MethodChannel | Federated Plugin + Pigeon |
| Preferred entry | Static callback APIs | `package:ttlock_flutter/ttlock.dart` → `TTLock.lock` / `gateway` / … |
| Compat entry | (legacy package itself) | Same-style callbacks via `ttlock_classic.dart`, etc. (Deprecated shim) |
| Scan / enroll (new API) | `startXxx` + `stopXxx` callbacks | `Stream.listen`; stop with `subscription.cancel()` |
| Errors (new API) | `(code, message)` failure callbacks | `TTLockException` and other `TT*Exception`s |
| Bootstrap | Often `prepareBTService` | Ready after plugin registration; optional `TTLock.setBleGuard` / `setTimeouts` |
| Firmware upgrade | Separate `ttlock_upgrade_flutter` | Built-in `TTLock.upgrade`; no separate legacy upgrade package |

New API modules: `TTLock.lock` / `gateway` / `remoteKey` / `remoteKeypad` / `doorSensor` / `electricMeter` / `waterMeter` / **`upgrade`**.

## Migration steps

### 1. Update dependency (required for both tiers)

**Online / cloud**

```yaml
dependencies:
  ttlock_flutter:
    git:
      url: https://github.com/ttlock/ttlock_flutter_plus.git
      path: ttlock_flutter
  # Usually omit ref
```

Remove `ttlock_upgrade_flutter` if present; use `TTLock.upgrade` (or follow the upgrade docs).

**On-premise**: keep the plus main package, then `dependency_overrides` android / ios to `premise` (see [README.md](./README.md)). Place the matching AAR (`TTLockOnPremise.aar`) and re-run `pod install` on iOS. Network DFU is reduced on premise — see [PLATFORM_API.md](./PLATFORM_API.md).

Then `flutter pub get` (or `fvm flutter pub get`).

### 2. Tier A: keep the compatibility layer

After switching to plus, you can continue:

```dart
import 'package:ttlock_flutter/ttlock_classic.dart';
// or ttgateway.dart / ttremotekey.dart, etc.
```

Most existing `TTLock.controlLock(..., success, failed)` / `TTGateway.*` call sites can stay, avoiding a big-bang rewrite.  
Deprecated analyzer warnings are expected. If something fails to compile, check the shim sources and `@Deprecated` migration hints.

Validate: scan → init → unlock, plus any gateway / accessory / meter flows you use.

### 3. Tier B: move to Future / Stream (optional, can be incremental)

Use:

```dart
import 'package:ttlock_flutter/ttlock.dart';
```

**One-shot ops → `await` + `catch`**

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

**Scan / enroll / upgrade → `Stream`; always `cancel` when leaving the page**

```dart
final sub = TTLock.lock.lockScanLock().listen((model) { /* ... */ });
await sub.cancel();
```

Common renames (easy to get wrong):

| Compat / legacy style | New API |
|-----------------------|---------|
| `TTLock.startScanLock` | `TTLock.lock.lockScanLock()` |
| `TTGateway.startScan` | `TTLock.gateway.gatewayStartScan()` |
| `TTLock.addCard` (flow) | `TTLock.lock.lockAddCard(...)` |
| `TtlockUpgrade.startUpgradeLock(..., firmwarePackage, …)` | `TTLock.upgrade.upgradeLockByPackage(...)` (**not** `upgradeLock`) |

More mappings and samples: the Agent Skill’s `api-mapping.md` / `examples.md`.

### 4. Cleanup and verify

- Confirm the legacy repo dep and `ttlock_upgrade_flutter` are gone
- On the new-API path, drop `prepareBTService`; use Stream `cancel` instead of `stop*`
- Run `flutter analyze` and smoke-test for the tier you chose

## Use the Agent Skill for assisted migration

This repo ships a migration skill so an agent can update dependencies and, if you ask, rewrite call sites.

| Item | Detail |
|------|--------|
| Skill name | `ttlock-flutter-migrate-to-plus` |
| Path | [`skills/ttlock-flutter-migrate-to-plus/`](./skills/ttlock-flutter-migrate-to-plus/) |
| Main file | [SKILL.md](./skills/ttlock-flutter-migrate-to-plus/SKILL.md) |
| API mapping | [api-mapping.md](./skills/ttlock-flutter-migrate-to-plus/api-mapping.md) |
| Rewrite samples | [examples.md](./skills/ttlock-flutter-migrate-to-plus/examples.md) |

**Suggested usage**

1. Put the skill where your agent discovers skills, or `@` the folder / `SKILL.md` in chat.
2. Give the host app path, online vs on-premise, and tier: **dependency-only (keep classic shims)** vs **also rewrite to Future/Stream**.
3. Example: “Follow `ttlock-flutter-migrate-to-plus`; only switch the dependency to plus and keep the classic compatibility APIs.”

## More docs

- Integration & permissions: [README.md](./README.md)
- Platform / premise API gaps: [PLATFORM_API.md](./PLATFORM_API.md)
- Open-platform Flutter SDK: `integrate` / `conventions` / `api/*` / scenario guides
