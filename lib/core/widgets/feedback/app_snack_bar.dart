import 'package:flutter/material.dart';

import '../../localization/failure_message.dart';
import '../../remote/failure.dart';
import '../../theme/tokens/app_colors.dart';

extension AppSnackBar on BuildContext {
  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : null,
        ),
      );
  }

  void showFailure(Failure failure) => showMessage(failure.localized(this), isError: true);
}
