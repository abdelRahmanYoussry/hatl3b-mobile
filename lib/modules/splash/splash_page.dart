import 'package:flutter/material.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // TODO: decide the first route here once onboarding / auth are designed.
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) Nav.home.replaceAll(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: Center(
        child: Text(
          Loc.of(context).app_name,
          style: theme.textTheme.displayMedium?.copyWith(color: theme.colorScheme.onPrimary),
        ),
      ),
    );
  }
}
