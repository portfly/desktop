import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'state_views.dart';

/// Yuklash, xato (qayta urinish) va pastga tortib yangilash bir joyda. [refresh] hodisasida ma'lumot jimgina
/// (yuklash belgisisiz) qayta olinadi.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.reloadKey, this.refresh});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  final Object? reloadKey;
  final Stream<Object?>? refresh;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;
  bool _ready = false;

  StreamSubscription<Object?>? _refresh;

  @override
  void initState() {
    super.initState();
    _listen();
    _reload();
  }

  @override
  void didUpdateWidget(AsyncView<T> old) {
    super.didUpdateWidget(old);
    if (old.refresh != widget.refresh) _listen();
    if (old.reloadKey != widget.reloadKey) _reload();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  void _listen() {
    _refresh?.cancel();
    _refresh = widget.refresh?.listen((_) {
      if (_ready) _reload();
    });
  }

  Future<void> _reload() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
        _ready = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _ready = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Center(
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.4, color: context.colors.accent)),
      );
    }
    if (_error != null && _data == null) {
      return Center(
        child: ErrorState(
          error: _error,
          onRetry: () {
            setState(() => _ready = false);
            _reload();
          },
        ),
      );
    }
    return RefreshIndicator(color: context.colors.accent, onRefresh: _reload, child: widget.builder(context, _data as T, _reload));
  }
}
