import 'dart:async';

import 'package:flutter/foundation.dart';

/// Cubit oqimini go_router'ning `refreshListenable` iga ulaydi —
/// sessiya o'zgarsa redirect qayta hisoblanadi.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
