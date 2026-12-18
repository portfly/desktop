import 'package:flutter_test/flutter_test.dart';

final appMenu = find.byWidgetPredicate((w) => w.runtimeType.toString().startsWith('_MenuPanel<'));

Finder inMenu(String text) => find.descendant(of: appMenu, matching: find.text(text));

