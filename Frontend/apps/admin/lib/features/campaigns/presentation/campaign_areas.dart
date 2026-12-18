import 'package:flutter/material.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// A segment's areas as chips, any of which a booking may match, with a
/// field to add another (A16).
class CampaignAreas extends StatefulWidget {
  /// Creates the chips over [draft]; [changed] rebuilds the form.
  const CampaignAreas({required this.draft, required this.changed, super.key});

  /// What is being written.
  final CampaignDraft draft;

  /// Called after every change.
  final VoidCallback changed;

  @override
  State<CampaignAreas> createState() => _CampaignAreasState();
}

class _CampaignAreasState extends State<CampaignAreas> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add() {
    final area = _text.text.trim();
    final areas = widget.draft.areas;
    if (area.isEmpty || area.length > 80 || areas.contains(area)) return;
    areas.add(area);
    _text.clear();
    widget.changed();
  }

  @override
  Widget build(BuildContext context) {
    final areas = widget.draft.areas;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PaoSpace.sm,
        children: [
          if (areas.isNotEmpty)
            Wrap(
              spacing: PaoSpace.sm,
              runSpacing: PaoSpace.sm,
              children: [
                for (final area in areas)
                  InputChip(
                    label: Text(context.t.campaignAreaChip(area)),
                    onDeleted: () {
                      areas.remove(area);
                      widget.changed();
                    },
                  ),
              ],
            ),
          if (areas.length < maxAreas)
            Row(
              spacing: PaoSpace.sm,
              children: [
                Expanded(
                  child: PaoTextField(
                    label: context.t.campaignArea,
                    controller: _text,
                  ),
                ),
                PaoButton(
                  label: context.t.campaignAddArea,
                  icon: Icons.add,
                  variant: PaoButtonVariant.outline,
                  expand: false,
                  onPressed: _add,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
