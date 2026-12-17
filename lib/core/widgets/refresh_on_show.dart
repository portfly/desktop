import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Yashirin turgan sahifa (boshqa tab) qayta ko'ringanda, o'sha paytda ilovada [changes] o'zgargan bo'lsa — [onShow].
/// Ko'rinib turgan sahifa o'zgarishni o'zi ko'rsatadi: unga tegilmaydi.
class RefreshOnShow extends StatefulWidget {
  const RefreshOnShow({super.key, required this.changes, required this.onShow, required this.child});

  final ValueListenable<int> changes;
  final VoidCallback onShow;
  final Widget child;

  @override
  State<RefreshOnShow> createState() => _RefreshOnShowState();
}

class _RefreshOnShowState extends State<RefreshOnShow> {
  late int _seen = widget.changes.value;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    widget.changes.addListener(_changed);
  }

  @override
  void didUpdateWidget(RefreshOnShow old) {
    super.didUpdateWidget(old);
    if (old.changes != widget.changes) {
      old.changes.removeListener(_changed);
      widget.changes.addListener(_changed);
      _seen = widget.changes.value;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && !_visible && _seen != widget.changes.value) {
      _seen = widget.changes.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShow();
      });
    }
    _visible = visible;
  }

  void _changed() {
    if (_visible) _seen = widget.changes.value;
  }

  @override
  void dispose() {
    widget.changes.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
