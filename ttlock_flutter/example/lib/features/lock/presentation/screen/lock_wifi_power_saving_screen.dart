import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:ttlock_flutter_demo/core/ble/ble_run.dart';
import 'package:ttlock_flutter_demo/core/locale/app_localizations.dart';
import 'package:ttlock_flutter_demo/core/locale/locale_provider.dart';
import 'package:ttlock_flutter_demo/features/lock/domain/entity/lock.dart';
import 'package:ttlock_flutter_demo/features/lock/domain/entity/lock_setting.dart';
import 'package:ttlock_flutter_demo/features/lock/domain/provider/lock_domain.dart';
import 'package:ttlock_flutter/ttlock_flutter.dart';

/// WiFi 省电时间段页（特征值 83）。
///
/// 开关关闭：列表隐藏；无时段不自动补默认，开启保存前需自行添加。
/// 保存结果通过 [Navigator.pop] 回传 [WifiPowerSavingConfigEntity]。
class LockWifiPowerSavingScreen extends ConsumerStatefulWidget {
  const LockWifiPowerSavingScreen({super.key, required this.lock});

  final LockEntity lock;

  @override
  ConsumerState<LockWifiPowerSavingScreen> createState() =>
      _LockWifiPowerSavingScreenState();
}

class _LockWifiPowerSavingScreenState
    extends ConsumerState<LockWifiPowerSavingScreen> {
  static const _maxSlots = 5;
  static const _allWeek = [1, 2, 3, 4, 5, 6, 7];

  bool _on = false;
  final List<WorkingModeCyclicConfigEntity> _slots = [];
  bool _loading = true;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var on = false;
    final wifiR = await ref
        .read(lockDomainProvider.notifier)
        .getWifiInfo(widget.lock.lockId)
        .run();
    wifiR.fold((_) {}, (w) {
      if (w.powerSavingMode == 1) on = true;
      if (w.powerSavingMode == 2) on = false;
    });

    if (widget.lock.lockData.isNotEmpty) {
      if (wifiR.fold((_) => true, (w) => w.powerSavingMode == 0)) {
        try {
          on = await runBle(
            () => TTLock.lock.getLockConfig(
              TTLockConfig.wifiLockPowerSavingMode,
              widget.lock.lockData,
            ),
          );
        } on Object {
          // keep cloud / default
        }
      }

      final timesR = await ref
          .read(lockDomainProvider.notifier)
          .getWifiPowerSavingTimes(widget.lock)
          .run();
      if (!mounted) return;
      timesR.fold(
        (_) => setState(() {
          _on = on;
          _loadFailed = true;
          _loading = false;
        }),
        (slots) => setState(() {
          _on = on;
          _slots
            ..clear()
            ..addAll(slots);
          _loading = false;
        }),
      );
      return;
    }

    if (!mounted) return;
    setState(() {
      _on = on;
      _loading = false;
    });
  }

  WorkingModeCyclicConfigEntity _defaultSlot() =>
      const WorkingModeCyclicConfigEntity(
        isAllDay: 1,
        startTime: 0,
        endTime: 0,
        weekDays: _allWeek,
      );

  String _fmtMinutes(int minutes) {
    final h = (minutes ~/ 60).clamp(0, 23);
    final m = (minutes % 60).clamp(0, 59);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  String _slotSubtitle(AppLocalizations l10n, WorkingModeCyclicConfigEntity s) {
    final labels = <int, String>{
      1: l10n.weekMon,
      2: l10n.weekTue,
      3: l10n.weekWed,
      4: l10n.weekThu,
      5: l10n.weekFri,
      6: l10n.weekSat,
      7: l10n.weekSun,
    };
    final days = s.weekDays.map((d) => labels[d] ?? '$d').join(' ');
    final time = s.isAllDay == 1
        ? l10n.passageModeAllDay
        : '${_fmtMinutes(s.startTime)}–${_fmtMinutes(s.endTime)}';
    return '$days · $time';
  }

  Future<void> _editSlot({int? index}) async {
    final l10n = ref.read(l10nProvider);
    final existing = index == null ? null : _slots[index];
    final result = await showModalBottomSheet<WorkingModeCyclicConfigEntity>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _WifiPowerSavingSlotEditor(
        initial: existing ?? _defaultSlot(),
        l10n: l10n,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _slots.add(result);
      } else {
        _slots[index] = result;
      }
    });
  }

  void _save(AppLocalizations l10n) {
    if (_on && _slots.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.wifiPowerSavingNeedSlots)),
      );
      return;
    }
    for (final slot in _slots) {
      if (slot.weekDays.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.passageModeNeedWeekdays)),
        );
        return;
      }
      if (slot.isAllDay != 1 && slot.endTime <= slot.startTime) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.passageModeInvalidTime)),
        );
        return;
      }
    }
    Navigator.of(context).pop(
      WifiPowerSavingConfigEntity(
        on: _on,
        slots: _on ? List.unmodifiable(_slots) : const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.wifiPowerSaving)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_loadFailed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(l10n.soundUnknown),
                  ),
                SwitchListTile(
                  key: const Key('wifi_ps_times_on'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.powerSavingMode),
                  value: _on,
                  onChanged: (v) => setState(() {
                    _on = v;
                    if (v && _slots.isEmpty) {
                      _slots.add(_defaultSlot());
                    }
                  }),
                ),
                if (_on) ...[
                  const SizedBox(height: 8),
                  for (var i = 0; i < _slots.length; i++)
                    ListTile(
                      key: Key('wifi_ps_slot_$i'),
                      contentPadding: EdgeInsets.zero,
                      title: Text('${l10n.wifiPowerSavingSlot} ${i + 1}'),
                      subtitle: Text(_slotSubtitle(l10n, _slots[i])),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            key: Key('wifi_ps_slot_edit_$i'),
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _editSlot(index: i),
                          ),
                          if (_slots.length > 1)
                            IconButton(
                              key: Key('wifi_ps_slot_delete_$i'),
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => setState(() => _slots.removeAt(i)),
                            ),
                        ],
                      ),
                      onTap: () => _editSlot(index: i),
                    ),
                  if (_slots.length < _maxSlots)
                    TextButton.icon(
                      key: const Key('wifi_ps_add_slot'),
                      onPressed: () => _editSlot(),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.wifiPowerSavingAddSlot),
                    ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('wifi_ps_times_save'),
                  onPressed: () => _save(l10n),
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
    );
  }
}

class _WifiPowerSavingSlotEditor extends StatefulWidget {
  const _WifiPowerSavingSlotEditor({
    required this.initial,
    required this.l10n,
  });

  final WorkingModeCyclicConfigEntity initial;
  final AppLocalizations l10n;

  @override
  State<_WifiPowerSavingSlotEditor> createState() =>
      _WifiPowerSavingSlotEditorState();
}

class _WifiPowerSavingSlotEditorState extends State<_WifiPowerSavingSlotEditor> {
  late bool _allDay;
  late final Set<int> _weekDays;
  late int _startMinutes;
  late int _endMinutes;

  @override
  void initState() {
    super.initState();
    _allDay = widget.initial.isAllDay == 1;
    _weekDays = {...widget.initial.weekDays};
    _startMinutes = widget.initial.startTime == 0 && widget.initial.endTime == 0
        ? 8 * 60
        : widget.initial.startTime;
    _endMinutes = widget.initial.startTime == 0 && widget.initial.endTime == 0
        ? 18 * 60
        : widget.initial.endTime;
  }

  String _fmtMinutes(int minutes) {
    final h = (minutes ~/ 60).clamp(0, 23);
    final m = (minutes % 60).clamp(0, 59);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  Future<void> _pickTime({required bool start}) async {
    final current = start ? _startMinutes : _endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (current ~/ 60).clamp(0, 23),
        minute: (current % 60).clamp(0, 59),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final mins = picked.hour * 60 + picked.minute;
      if (start) {
        _startMinutes = mins;
      } else {
        _endMinutes = mins;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final weekLabels = <int, String>{
      1: l10n.weekMon,
      2: l10n.weekTue,
      3: l10n.weekWed,
      4: l10n.weekThu,
      5: l10n.weekFri,
      6: l10n.weekSat,
      7: l10n.weekSun,
    };
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.wifiPowerSavingSlot, style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            key: const Key('wifi_ps_slot_all_day'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.passageModeAllDay),
            value: _allDay,
            onChanged: (v) => setState(() => _allDay = v),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final day in weekLabels.keys)
                FilterChip(
                  key: Key('wifi_ps_slot_week_$day'),
                  label: Text(weekLabels[day]!),
                  selected: _weekDays.contains(day),
                  onSelected: (sel) => setState(() {
                    if (sel) {
                      _weekDays.add(day);
                    } else {
                      _weekDays.remove(day);
                    }
                  }),
                ),
            ],
          ),
          if (!_allDay) ...[
            ListTile(
              key: const Key('wifi_ps_slot_start'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.passageModeStartTime),
              trailing: Text(_fmtMinutes(_startMinutes)),
              onTap: () => _pickTime(start: true),
            ),
            ListTile(
              key: const Key('wifi_ps_slot_end'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.passageModeEndTime),
              trailing: Text(_fmtMinutes(_endMinutes)),
              onTap: () => _pickTime(start: false),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('wifi_ps_slot_done'),
            onPressed: () {
              final days = _weekDays.toList()..sort();
              Navigator.of(context).pop(
                WorkingModeCyclicConfigEntity(
                  isAllDay: _allDay ? 1 : 2,
                  startTime: _allDay ? 0 : _startMinutes,
                  endTime: _allDay ? 0 : _endMinutes,
                  weekDays: days,
                ),
              );
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
