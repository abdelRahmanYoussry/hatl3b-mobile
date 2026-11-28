import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/repos/lang_repo.dart';
import '../../core/theme/extensions/spacing_theme.dart';
import '../../core/widgets/buttons/app_button.dart';

/// Placeholder home. The real home (create room / join room / my games...)
/// comes after the UX phase.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton(onPressed: di<LangRepo>().toggle, child: Text(loc.language)),
        ],
      ),
      body: Padding(
        padding: SpacingTheme.of(context).pagePadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(loc.app_name, textAlign: TextAlign.center, style: theme.textTheme.displayMedium),
            SizedBox(height: 32.h),
            AppButton(label: loc.start_playing, onPressed: () => Nav.categories.push(context)),
          ],
        ),
      ),
    );
  }
}
