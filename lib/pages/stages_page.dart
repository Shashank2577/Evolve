import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/protocol.dart';

/// The nine stages of ego development, as the letter summarises them.
class StagesPage extends StatelessWidget {
  const StagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) => HandPage(
        onBack: () => Navigator.pop(context),
        children: [
          const PageIntro(
            title: 'nine stages',
            purpose: 'Pick the one you mostly live in, not the one you admire. Moving through any of them follows the same pattern: dissonance, uncertainty, discovery.',
            doodle: Doodle.eye,
          ),
          for (final st in Stage.all)
            ItemRow(
              '${st.number}. ${st.name}',
              meta: st.text,
              leading: PickMark(picked: data.game.stage == st.number),
              selected: data.game.stage == st.number,
              onTap: () => data.setStage(data.game.stage == st.number ? null : st.number),
            ),
        ],
      ),
    );
  }
}
