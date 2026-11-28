import 'package:flutter/widgets.dart';

import '../remote/failure.dart';
import 'gen/loc.dart';

extension FailureMessage on Failure {
  /// Localized text for a failure. Server messages are shown as they come
  /// (the backend already receives the `lang` header).
  String localized(BuildContext context) {
    final loc = Loc.of(context);
    return switch (this) {
      NetworkFailure() => loc.error_network,
      UnauthorizedFailure() => loc.error_unauthorized,
      ServerFailure(:final message) => message == 'server_error' ? loc.error_server : message,
      UnknownFailure() => loc.error_unknown,
    };
  }
}
