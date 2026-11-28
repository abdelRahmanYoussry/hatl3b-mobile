import 'package:flutter/material.dart';

import '../utils/logger.dart';
import '../utils/safe_utils.dart';
import 'nav.dart';

/// Tracks the route stack so [Nav] can avoid pushing the same page twice
/// and anyone can ask what the current page is.
class NavObs extends RouteObserver<ModalRoute<dynamic>> {
  final List<Route<dynamic>> routeStack = [];

  void _onChanged() => logger('NAV', routeStack.map((e) => e.settings.name).toList());

  @override
  void didPush(Route route, Route? previousRoute) {
    routeStack.add(route);
    _onChanged();
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    routeStack.remove(route);
    _onChanged();
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    routeStack.remove(route);
    _onChanged();
    super.didRemove(route, previousRoute);
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    final index = oldRoute == null ? -1 : routeStack.indexOf(oldRoute);
    if (newRoute != null) {
      if (index != -1) {
        routeStack[index] = newRoute;
      } else {
        routeStack.add(newRoute);
      }
    }
    _onChanged();
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
  }

  bool contains(Nav nav) => routeStack.any((r) => r.settings.name == nav.name);

  bool isLast(Nav nav) => routeStack.safeLast?.settings.name == nav.name;

  Nav? get current => Nav.values.safeByName(routeStack.safeLast?.settings.name);
}
