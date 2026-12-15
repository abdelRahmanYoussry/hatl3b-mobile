import 'package:flutter/material.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/layout/app_page.dart';

enum LegalDoc { terms, privacy }

/// S10 · Terms / Privacy policy: the last update date, then numbered
/// sections, in a scrolling card that fades out at the bottom.
///
/// The text lives in the translations (`terms_body`, `privacy_body`): sections
/// are split by an empty line, and each section's first line is its title.
class LegalPage extends StatefulWidget {
  const LegalPage({super.key, required this.doc});

  final LegalDoc doc;

  /// (title, text) for each section of [body].
  static List<(String, String)> sections(String body) => [
    for (final block in body.split('\n\n'))
      if (block.trim().isNotEmpty) (block.split('\n').first.trim(), block.split('\n').skip(1).join('\n').trim()),
  ];

  @override
  State<LegalPage> createState() => _LegalPageState();
}

class _LegalPageState extends State<LegalPage> {
  // The bar stays visible so the player sees there is more to read.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final (title, body) = switch (widget.doc) {
      LegalDoc.terms => (loc.terms, loc.terms_body),
      LegalDoc.privacy => (loc.privacy_policy, loc.privacy_body),
    };
    final fade = AppDimens.space48 + AppDimens.space8;

    return AppPage(
      title: title,
      body: AppSurfaceCard(
        child: Stack(
          children: [
            Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scroll,
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppDimens.space24,
                  AppDimens.space20,
                  AppDimens.space24,
                  AppDimens.space48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(loc.legal_updated, style: styles.caption.copyWith(color: AppColors.textMuted)),
                    for (final (heading, text) in LegalPage.sections(body)) ...[
                      SizedBox(height: AppDimens.space20),
                      Text(heading, style: styles.h3),
                      SizedBox(height: AppDimens.balanceGap),
                      Text(text, style: styles.body.copyWith(color: AppColors.textSecondary)),
                    ],
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              height: fade,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.surface.withValues(alpha: 0), AppColors.surface, AppColors.surface],
                      stops: const [0, .75, 1],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
