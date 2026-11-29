import 'package:flutter/material.dart';

import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../section_card.dart';

/// Game name + two team name fields (all required).
class NamesSection extends StatefulWidget {
  const NamesSection({
    super.key,
    required this.initialGameName,
    required this.initialTeamAName,
    required this.initialTeamBName,
    required this.onGameNameChanged,
    required this.onTeamAChanged,
    required this.onTeamBChanged,
  });

  final String initialGameName;
  final String initialTeamAName;
  final String initialTeamBName;
  final ValueChanged<String> onGameNameChanged;
  final ValueChanged<String> onTeamAChanged;
  final ValueChanged<String> onTeamBChanged;

  @override
  State<NamesSection> createState() => _NamesSectionState();
}

class _NamesSectionState extends State<NamesSection> {
  late final TextEditingController _game = TextEditingController(text: widget.initialGameName);
  late final TextEditingController _teamA = TextEditingController(text: widget.initialTeamAName);
  late final TextEditingController _teamB = TextEditingController(text: widget.initialTeamBName);

  @override
  void didUpdateWidget(covariant NamesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_teamA.text.isEmpty && widget.initialTeamAName.isNotEmpty) {
      _teamA.text = widget.initialTeamAName;
    }
    if (_teamB.text.isEmpty && widget.initialTeamBName.isNotEmpty) {
      _teamB.text = widget.initialTeamBName;
    }
  }

  @override
  void dispose() {
    _game.dispose();
    _teamA.dispose();
    _teamB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return SectionCard(
      title: loc.game_and_teams_title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _LabeledField(
            controller: _game,
            label: loc.game_name_label,
            hint: loc.game_name_hint,
            icon: Icons.sports_esports_rounded,
            onChanged: widget.onGameNameChanged,
          ),
          SizedBox(height: AppDimens.spaceS),
          Row(
            children: [
              Expanded(
                child: _LabeledField(
                  controller: _teamA,
                  label: loc.team_a_label,
                  icon: Icons.groups_rounded,
                  iconColor: AppColors.teamA,
                  onChanged: widget.onTeamAChanged,
                ),
              ),
              SizedBox(width: AppDimens.spaceS),
              Expanded(
                child: _LabeledField(
                  controller: _teamB,
                  label: loc.team_b_label,
                  icon: Icons.groups_rounded,
                  iconColor: AppColors.teamB,
                  onChanged: widget.onTeamBChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.onChanged,
    this.hint,
    this.iconColor = AppColors.primary,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final Color iconColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: iconColor),
          errorText: value.text.trim().isEmpty ? loc.required_field : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimens.radiusS)),
        ),
      ),
    );
  }
}
