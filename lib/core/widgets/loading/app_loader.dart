import 'package:flutter/material.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';

/// The brand loader (Figma `Loading`): orange, yellow and purple dots that
/// bounce in turn, with an optional short [text]. Use it when the wait is
/// longer than ~300 ms; inside buttons keep `LoadingWidget`.
class AppLoader extends StatefulWidget {
  const AppLoader({super.key, this.text});

  final String? text;

  static const List<Color> dots = [AppColors.orange500, AppColors.yellow500, AppColors.purple500];

  /// One dot up and down; the next starts a third of the way in.
  static const Duration beat = Duration(milliseconds: 900);

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(vsync: this, duration: AppLoader.beat);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _beat.stop();
    } else if (!_beat.isAnimating) {
      _beat.repeat();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  /// 0..1..0 for dot [i], in turn.
  double _lift(int i) {
    final t = (_beat.value - i / AppLoader.dots.length) % 1;
    if (t > .5) return 0;
    return Curves.easeOut.transform(1 - (t - .25).abs() * 4);
  }

  @override
  Widget build(BuildContext context) {
    final dot = AppDimens.loaderDot;
    final hop = AppDimens.loaderHop;
    final text = widget.text;
    return Semantics(
      label: text,
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.all(AppDimens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: dot + hop,
              child: AnimatedBuilder(
                animation: _beat,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < AppLoader.dots.length; i++) ...[
                      if (i > 0) SizedBox(width: AppDimens.loaderGap),
                      Transform.translate(
                        offset: Offset(0, -hop * _lift(i)),
                        child: Container(
                          width: dot,
                          height: dot,
                          decoration: BoxDecoration(color: AppLoader.dots[i], shape: BoxShape.circle),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (text != null) ...[
              SizedBox(height: AppDimens.space20),
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppTextStyles.of(context).label.copyWith(fontSize: AppDimens.loaderText, color: AppColors.textPrimary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
