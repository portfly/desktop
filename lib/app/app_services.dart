import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../core/network/api_client.dart';
import '../core/network/live_client.dart';
import '../core/platform/update_checker.dart';
import '../core/platform/update_installer.dart';
import '../core/platform/window_mode.dart';
import '../core/storage/key_value_store.dart';
import '../core/storage/session_store.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/data/auth_api.dart';
import '../features/messages/data/messages_api.dart';
import '../features/notifications/data/notifications_api.dart';
import '../features/tasks/data/task_models.dart';
import '../features/tasks/data/tasks_api.dart';
import 'app_settings.dart';
import 'desktop_integration.dart';

const _portSettleDelay = Duration(milliseconds: 400);

class AppServices {
  AppServices._({
    required this.api,
    required this.storage,
    required this.auth,
    required this.settings,
    required this.window,
    required this.updates,
    required this.installer,
  });

  factory AppServices.create({
    required KeyValueStore storage,
    SessionStore? session,
    http.Client? httpClient,
    String? baseUrl,
    WindowMode? window,
    String? deviceLanguage,
  }) {
    final settings = AppSettings.restore(storage, deviceLanguage: deviceLanguage);
    final api = ApiClient(client: httpClient, baseUrl: baseUrl, language: () => settings.locale.languageCode);
    final auth = AuthController(AuthApi(api), session ?? SessionStore.memory(storage));
    api.tokens = auth;
    final services = AppServices._(
      api: api,
      storage: storage,
      auth: auth,
      settings: settings,
      window: window ?? WindowMode.forPlatform(),
      updates: UpdateChecker(client: httpClient),
      installer: UpdateInstaller(client: httpClient),
    );
    var language = settings.locale.languageCode;
    settings.addListener(() async {
      final code = settings.locale.languageCode;
      if (code == language) return;
      language = code;
      if (auth.isSignedIn && await auth.saveLanguage(code)) settings.clearLocaleChoice();
    });
    auth.onSignedIn = services.syncLanguage;
    api.onWrite = services._onWrite;
    auth.addListener(services._clearUnread);
    return services;
  }

  final ApiClient api;
  final KeyValueStore storage;
  final AuthController auth;
  final AppSettings settings;
  final WindowMode window;
  final UpdateChecker updates;
  final UpdateInstaller installer;

  /// main.dart'dan beriladi; testlarda bo'lmaydi.
  DesktopIntegration? desktop;

  /// Hozir ekranda ochiq turgan port chati.
  PortRef? openChat;
  late final LiveClient live = LiveClient(api);
  AppLifecycleListener? _lifecycle;
  StreamSubscription<LiveEvent>? _portEvents;
  final _portChanges = StreamController<int?>.broadcast();
  final _pendingPorts = <int?>{};
  Timer? _portSettle;

  /// Port, uning vazifalari yoki a'zolari o'zgardi (port id) yoki uzilgan oqim qayta ulandi (null — hamma ochiq
  /// ekranlar yangilansin). Bir amaldagi bir nechta hodisa bitta yangilanishga yig'iladi.
  Stream<int?> get portChanges => _portChanges.stream;

  Stream<int?> portChangesOf(int? Function() port) => portChanges.where((id) => id == null || id == port());

  void _onLive(LiveEvent event) {
    if (event.type == 'port') {
      _queuePort(event.port);
    } else if (event.type == 'ready' && event.again) {
      _queuePort(null);
    }
  }

  void _onWrite(String path) {
    if (path.startsWith('/ports/') && !path.startsWith('/ports/messages/')) localWrites.value++;
  }

  void _queuePort(int? port) {
    _pendingPorts.add(port);
    _portSettle?.cancel();
    _portSettle = Timer(_portSettleDelay, () {
      final ids = {..._pendingPorts};
      _pendingPorts.clear();
      if (ids.contains(null)) {
        _portChanges.add(null);
      } else {
        ids.forEach(_portChanges.add);
      }
    });
  }

  final portsChanged = ValueNotifier<int>(0);

  /// Ilova o'zi port, vazifa yoki a'zolarni o'zgartirdi: yashirin tablar qayta ko'ringanda yangilanadi (RefreshOnShow).
  final localWrites = ValueNotifier<int>(0);
  final unreadNotifications = ValueNotifier<int>(0);
  final unreadMessages = ValueNotifier<int>(0);
  final runningTimers = ValueNotifier<List<TimerEntry>>(const []);

  void _clearUnread() {
    if (auth.isSignedIn) return;
    unreadNotifications.value = 0;
    unreadMessages.value = 0;
  }

  Future<void> refreshUnreadNotifications() async {
    try {
      unreadNotifications.value = await NotificationsApi(api).unreadCount();
    } catch (_) {
      return;
    }
  }

  void setUnreadMessages(Map<int, int> byPort) => unreadMessages.value = byPort.values.fold(0, (sum, n) => sum + n);

  Future<void> refreshUnreadMessages() async {
    try {
      setUnreadMessages(await MessagesApi(api).unread());
    } catch (_) {
      return;
    }
  }

  TimerEntry? get myRunningTimer {
    final me = auth.account?.id;
    for (final e in runningTimers.value) {
      if (e.user.id == me) return e;
    }
    return null;
  }

  /// Yurib turgan timerlar: o'ziniki va (egasi / admin bo'lsa) jamoaniki — Tasks ekrani va tabdagi nuqta uchun.
  Future<void> refreshRunningTimers() async {
    if (!auth.isSignedIn) {
      runningTimers.value = const [];
      return;
    }
    try {
      runningTimers.value = await TasksApi(api).runningTimers();
    } catch (_) {
      return;
    }
  }

  /// Kirgan foydalanuvchi uchun real-time hodisalar (main.dart'dan; testlarda yoqilmaydi — ekranlar polling'da qoladi).
  void followLiveUpdates() {
    void sync() => auth.isSignedIn ? live.start() : live.stop();
    auth.addListener(sync);
    sync();
    _portEvents = live.events.listen(_onLive);
    _lifecycle = AppLifecycleListener(onShow: live.reconnect);
  }

  Future<void> initWindow({bool hidden = false}) async {
    await window.init(fullscreen: settings.fullscreen, store: storage, hidden: hidden);
    settings.addListener(() => window.setFullscreen(settings.fullscreen));
    window.onExternalChange = (value) => settings.fullscreen = value;
  }

  /// Kirishdan oldin til tanlangan bo'lsa — akkauntga yoziladi; aks holda akkaunt tili qo'llanadi.
  Future<void> syncLanguage() async {
    final account = auth.account;
    if (account == null) return;
    if (settings.localeChosen) {
      if (await auth.saveLanguage(settings.locale.languageCode)) settings.clearLocaleChoice();
    } else {
      settings.applyAccountLocale(account.language);
    }
  }

  void dispose() {
    _lifecycle?.dispose();
    _portSettle?.cancel();
    _portEvents?.cancel();
    _portChanges.close();
    live.dispose();
    portsChanged.dispose();
    localWrites.dispose();
    unreadNotifications.dispose();
    unreadMessages.dispose();
    updates.dispose();
    installer.dispose();
    runningTimers.dispose();
    auth.dispose();
    settings.dispose();
    api.close();
  }
}

class AppServicesScope extends InheritedWidget {
  const AppServicesScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) => context.getInheritedWidgetOfExactType<AppServicesScope>()!.services;

  @override
  bool updateShouldNotify(AppServicesScope old) => old.services != services;
}
