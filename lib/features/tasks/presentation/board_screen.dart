import 'package:flutter/material.dart';

import '../../../app/app_services.dart';
import '../../../app/shell/app_scaffold.dart';
import '../../../core/icons/app_icon.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refresh_on_show.dart';
import '../../../core/widgets/selection.dart';
import '../../../core/widgets/display.dart';
import '../../../l10n/l10n.dart';
import '../../ports/presentation/widgets/port_layout.dart';
import '../data/task_models.dart';
import '../data/tasks_api.dart';
import 'pick_sheet.dart';
import 'port_tasks_tab.dart';

const _portKey = 'portfly.board.port';

/// Owner yoki admin bo'lgan ochiq portlardan biri; Board shulardangina ko'rsatiladi.
List<PortRef> boardPorts(List<PortRef> ports) => [
  for (final p in ports)
    if (p.manage && !p.closed) p,
];

/// Desktop'dagi Board bo'limi: tanlangan portning doskasi to'liq ekranda, bir nechta port bo'lsa tanlanadi.
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key});

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  int _shown = 0;
  late final AppServices _services = AppServicesScope.of(context);
  late final TasksApi _api = TasksApi(_services.api);
  late String? _uid = _services.storage.readString(_portKey);

  Future<List<PortRef>> _load() async => boardPorts(await _api.teamPorts());

  Future<void> _pick(List<PortRef> ports, PortRef current) async {
    final uid = await pickOne<String>(
      context,
      title: context.l10n.commonPort,
      selected: current.uid,
      options: [
        for (final p in ports)
          PickOption(
            value: p.uid,
            label: p.name,
            leading: PortLogo(name: p.name, id: p.id, size: 24),
          ),
      ],
    );
    if (uid == null || !mounted) return;
    setState(() => _uid = uid);
    _services.storage.writeString(_portKey, uid);
  }

  @override
  Widget build(BuildContext context) {
    return RefreshOnShow(
      changes: _services.localWrites,
      onShow: () => setState(() => _shown++),
      child: AppScaffold(
        title: context.l10n.taskViewBoard,
        body: ValueListenableBuilder<int>(
          valueListenable: _services.portsChanged,
          builder: (context, version, _) => AsyncView<List<PortRef>>(
            load: _load,
            reloadKey: version,
            builder: (context, ports, _) {
              if (ports.isEmpty) {
                return Center(
                  child: EmptyState(icon: AppIcons.columns, title: context.l10n.taskViewBoard, hint: context.l10n.taskBoardNoPorts),
                );
              }
              final port = ports.where((p) => p.uid == _uid).firstOrNull ?? ports.first;
              final many = ports.length > 1;
              return PortTasksTab(
                key: ValueKey('${port.uid}#$_shown'),
                portUid: port.uid,
                readOnly: port.closed,
                view: PortTaskView.board,
                leading: SelectButton(
                  label: port.name,
                  leading: PortLogo(name: port.name, id: port.id, size: 24),
                  onTap: many ? () => _pick(ports, port) : null,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
