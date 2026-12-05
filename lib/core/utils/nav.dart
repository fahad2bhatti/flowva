import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The single back-navigation behaviour for the whole app.
///
/// Many screens are reachable both by push (a back stack exists) and by
/// go / as a bottom-nav tab (no stack). A raw `Navigator.pop` or
/// unguarded `context.pop()` silently does nothing in the second case,
/// which made back buttons feel dead. Always use [goBack]:
/// pop when possible, otherwise go to [fallback] (home by default).
void goBack(BuildContext context, {String fallback = '/home'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
