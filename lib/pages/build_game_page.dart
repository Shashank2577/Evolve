import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/evolve_data.dart';
import '../data/models.dart';
import '../data/protocol.dart';

/// The six pieces on one page, filled from the evening answers where you
/// have them. "start playing" closes the reset.
class BuildGamePage extends StatefulWidget {
  const BuildGamePage({super.key});

  @override
  State<BuildGamePage> createState() => _BuildGamePageState();
}

class _BuildGamePageState extends State<BuildGamePage> {
  late final EvolveData _data = EvolveData.of(context);
  late final Game _draft = _data.draftGame();
  late final Map<Piece, TextEditingController> _c = {for (final p in Piece.values) p: TextEditingController(text: _draft.text(p))};

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _play() async {
    final board = Game.fromJson(_draft.toJson());
    for (final p in Piece.values) {
      board.set(p, _c[p]!.text, now: _data.clock());
      // A piece that did not change keeps the day it was set.
      if (p == Piece.boss && _c[p]!.text.trim() == _data.game.boss) board.bossStarted = _data.game.bossStarted ?? board.bossStarted;
      if (p == Piece.mission && _c[p]!.text.trim() == _data.game.mission) {
        board.missionStarted = _data.game.missionStarted ?? board.missionStarted;
      }
    }
    await _data.finishReset(board);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return HandPage(
      onBack: () => Navigator.pop(context),
      bottom: InkButton('start playing', trailing: Doodle.arrow, onPressed: _play),
      children: [
        const PageIntro(
          title: 'the game',
          purpose:
              'Your answers make a small world: what you win, what is at stake, and the quests in between. Change any of it as you learn.',
          doodle: Doodle.star,
        ),
        for (final p in Piece.values) ...[
          SectionHead(p.word, note: p.name),
          Meta(p.prompt),
          const SizedBox(height: SpaceTokens.s),
          HandField(controller: _c[p], placeholder: p.isList ? 'one per line' : 'in a sentence', minHeight: p.isList ? 96 : 72),
        ],
      ],
    );
  }
}
