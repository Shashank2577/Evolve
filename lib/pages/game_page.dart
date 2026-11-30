import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/protocol.dart';
import '../widgets/bits.dart';
import 'build_game_page.dart';
import 'stages_page.dart';
import 'tuesdays_page.dart';
import '../widgets/rings.dart';

/// The board: six pieces that guard your attention, and the level you play at.
class GamePage extends StatelessWidget {
  const GamePage(BuildContext context, {super.key});

  @override
  Widget build(BuildContext context) {
    final data = EvolveData.of(context);
    return ListenableBuilder(
      listenable: data,
      builder: (context, _) {
        final g = data.game;
        final stage = g.stage == null ? null : Stage.all[g.stage! - 1];
        return HandPage(
          wordmark: data.services.config.wordmark,
          actions: const [ShellActions()],
          children: [
            const PageIntro(
              title: 'the game',
              purpose: 'Win is the vision, stake the anti-vision, the year is the mission, the month the boss fight, the days are quests and the rules keep you honest.',
              doodle: Doodle.star,
            ),
            if (g.isEmpty)
              HandEmpty(
                title: 'no game yet.',
                body: 'Finish the reset and its evening answers become the board. Or write it now.',
                doodle: Doodle.star,
                action: PillButton('write it now', onPressed: () => pushPage(context, const BuildGamePage())),
              )
            else ...[
              const SizedBox(height: SpaceTokens.s),
              ForcefieldRings(g),
              const SizedBox(height: SpaceTokens.s),
              Meta(
                '${g.filled} of ${Piece.values.length} pieces written. The stake stays outside the rings; the rings keep it out.',
                textAlign: TextAlign.center,
              ),
            ],
            if (!g.isEmpty)
              for (final p in Piece.values) ...[
                SectionHead(p.word, note: _note(data, p)),
                if (g.text(p).trim().isEmpty)
                  const Meta('Not written yet.')
                else if (p.isList)
                  Prose([for (final l in p == Piece.quests ? g.quests : g.rules) '- $l'].join('\n'))
                else
                  Prose(g.text(p)),
                const SizedBox(height: SpaceTokens.xs),
                Wrap(
                  spacing: SpaceTokens.m,
                  children: [
                    HandLink('change it', onPressed: () => editPiece(context, data, p)),
                    if (p == Piece.quests && mirrorOf(data.services).available)
                      HandLink('suggest quests', onPressed: g.boss.trim().isEmpty ? null : () => suggestQuests(context, data)),
                    if (p == Piece.antiVision || p == Piece.vision)
                      HandLink('see the Tuesday', onPressed: () => pushPage(context, const TuesdaysPage())),
                  ],
                ),
              ],
            const SectionHead('level'),
            Door(
              stage == null ? 'where am I?' : 'stage ${stage.number}: ${stage.name.toLowerCase()}',
              meta: stage == null ? 'The nine stages of ego development: place yourself, honestly.' : stage.text,
              leading: const DoodleIcon(Doodle.eye, size: SizeTokens.icon),
              onTap: () => pushPage(context, const StagesPage()),
            ),
          ],
        );
      },
    );
  }

  String _note(EvolveData data, Piece p) {
    final day = p == Piece.boss
        ? data.bossDay
        : p == Piece.mission
        ? data.missionDay
        : null;
    return day == null ? p.name : '${p.name} · day $day';
  }
}
