/// The one-day reset, from Dan Koe's letter "How to fix your entire life in 1
/// day" (letters.thedankoe.com, December 2025). The questions keep his
/// wording; the short titles are Evolve's. Numbered 1 to 21 here (the letter
/// skips 12).
library;

enum Part { morning, day, evening, game }

extension PartWords on Part {
  /// Hand-lettered, four words or fewer.
  String get word => switch (this) {
    Part.morning => 'morning',
    Part.day => 'through the day',
    Part.evening => 'evening',
    Part.game => 'the game',
  };

  String get purpose => switch (this) {
    Part.morning => 'Dig out what you have learned to live with, the life you refuse, and a first sketch of the one you want. Write it yourself: 15 to 30 minutes.',
    Part.day => 'Six questions at set times break the autopilot. Answer each when it comes up, wherever you are.',
    Part.evening => 'Turn the day into a direction: the enemy named, two sentences, and three lenses for a year, a month and tomorrow.',
    Part.game => 'Put it on one page: what you win, what is at stake, the mission, the boss fight, the quests and the rules.',
  };
}

class Question {
  const Question(this.id, this.part, this.group, this.title, this.text, {this.hint});

  final String id;
  final Part part;

  /// The section it sits under ("the pain", "anti-vision", ...).
  final String group;

  /// A few hand-lettered words for lists.
  final String title;
  final String text;
  final String? hint;

  int get number => Protocol.written.indexOf(this) + 1;
}

/// A question that comes up at a time of day (Part 2 of the reset), or on a walk.
class Interrupt {
  const Interrupt(this.id, this.text, {this.hour, this.minute = 0});

  final String id;
  final String text;
  final int? hour;
  final int minute;

  bool get timed => hour != null;

  /// "11:00", "1:30 pm"-free: 24-hour, like a reminder.
  String get time => timed ? '${hour!.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}' : 'on a walk';

  int get minuteOfDay => (hour ?? 0) * 60 + minute;
}

abstract final class Protocol {
  static const written = <Question>[
    // Part 1, morning: psychological excavation.
    Question(
      'pain.tolerate',
      Part.morning,
      'the pain',
      'what I tolerate',
      "What is the dull and persistent dissatisfaction you've learned to live with? Not the deep suffering but what you've learned to tolerate.",
      hint: "If you don't hate it, you will tolerate it.",
    ),
    Question(
      'pain.complaints',
      Part.morning,
      'the pain',
      'three complaints',
      "What do you complain about repeatedly but never actually change? Write down the three complaints you've voiced most often in the past year.",
    ),
    Question(
      'pain.behaviour',
      Part.morning,
      'the pain',
      'what my behaviour wants',
      'For each complaint: what would someone who watched your behavior (not your words) conclude that you actually want?',
    ),
    Question(
      'pain.unbearable',
      Part.morning,
      'the pain',
      'the unbearable truth',
      'What truth about your current life would be unbearable to admit to someone you deeply respect?',
    ),
    Question(
      'anti.five',
      Part.morning,
      'anti-vision',
      'five more years',
      "If absolutely nothing changes for the next five years, describe an average Tuesday. Where do you wake up? What does your body feel like? What's the first thing you think about? Who's around you? What do you do between 9am and 6pm? How do you feel at 10pm?",
    ),
    Question(
      'anti.ten',
      Part.morning,
      'anti-vision',
      'ten more years',
      "Now do it for ten years. What have you missed? What opportunities closed? Who gave up on you? What do people say about you when you're not in the room?",
    ),
    Question(
      'anti.end',
      Part.morning,
      'anti-vision',
      'the safe version',
      "You're at the end of your life. You lived the safe version. You never broke the pattern. What was the cost? What did you never let yourself feel, try, or become?",
    ),
    Question(
      'anti.who',
      Part.morning,
      'anti-vision',
      'who is already there',
      'Who in your life is already living the future you just described? Someone five, ten, twenty years ahead on the same trajectory? What do you feel when you think about becoming them?',
    ),
    Question(
      'anti.identity',
      Part.morning,
      'anti-vision',
      'the identity to drop',
      'What identity would you have to give up to actually change? ("I am the type of person who...") What would it cost you socially to no longer be that person?',
    ),
    Question(
      'anti.embarrassing',
      Part.morning,
      'anti-vision',
      'the embarrassing reason',
      "What is the most embarrassing reason you haven't changed? The one that makes you sound weak, scared, or lazy rather than reasonable?",
    ),
    Question(
      'anti.protect',
      Part.morning,
      'anti-vision',
      'what I protect',
      'If your current behavior is a form of self-protection, what exactly are you protecting? And what is that protection costing you?',
    ),
    Question(
      'vision.tuesday',
      Part.morning,
      'vision',
      'a Tuesday in three years',
      'Forget practicality for a minute. If you could snap your fingers and be living a different life in three years, not what is realistic but what you actually want, what does an average Tuesday look like? Same level of detail as the five-year Tuesday.',
    ),
    Question(
      'vision.identity',
      Part.morning,
      'vision',
      'who I would be',
      'What would you have to believe about yourself for that life to feel natural rather than forced? Write the identity statement: "I am the type of person who..."',
    ),
    Question(
      'vision.week',
      Part.morning,
      'vision',
      'one thing this week',
      'What is one thing you would do this week if you were already that person?',
    ),
    // Part 3, evening: synthesis.
    Question('eve.stuck', Part.evening, 'synthesis', 'why I was stuck', "After today, what feels most true about why you've been stuck?"),
    Question(
      'eve.enemy',
      Part.evening,
      'synthesis',
      'the enemy',
      'What is the actual enemy? Name it clearly. Not circumstances. Not other people. The internal pattern or belief that has been running the show.',
    ),
    Question(
      'eve.refuse',
      Part.evening,
      'synthesis',
      'what I refuse',
      'Write a single sentence that captures what you refuse to let your life become. This is your anti-vision compressed. It should make you feel something when you read it.',
    ),
    Question(
      'eve.building',
      Part.evening,
      'synthesis',
      "what I'm building",
      "Write a single sentence that captures what you're building toward, knowing it will evolve. This is your vision, version one.",
    ),
    Question(
      'lens.year',
      Part.evening,
      'lenses',
      'the one-year lens',
      "What would have to be true in one year for you to know you've broken the old pattern? One concrete thing.",
    ),
    Question(
      'lens.month',
      Part.evening,
      'lenses',
      'the one-month lens',
      'What would have to be true in one month for the one-year lens to remain possible?',
    ),
    Question(
      'lens.day',
      Part.evening,
      'lenses',
      'the daily lens',
      "What are two or three actions you can timeblock tomorrow that the person you're becoming would simply do?",
      hint: 'One per line: each becomes a daily quest.',
    ),
  ];

  static const interrupts = <Interrupt>[
    Interrupt('i.avoid', "What am I avoiding right now by doing what I'm doing?", hour: 11),
    Interrupt('i.filmed', 'If someone filmed the last two hours, what would they conclude I want from my life?', hour: 13, minute: 30),
    Interrupt('i.toward', 'Am I moving toward the life I hate or the life I want?', hour: 15, minute: 15),
    Interrupt('i.pretend', "What's the most important thing I'm pretending isn't important?", hour: 17),
    Interrupt('i.protect', 'What did I do today out of identity protection rather than genuine desire?', hour: 19, minute: 30),
    Interrupt('i.alive', 'When did I feel most alive today? When did I feel most dead?', hour: 21),
    Interrupt('w.seen', 'What would change if I stopped needing people to see me as {identity}?'),
    Interrupt('w.safety', 'Where in my life am I trading aliveness for safety?'),
    Interrupt('w.smallest', "What's the smallest version of the person I want to become that I could be tomorrow?"),
  ];

  static List<Question> of(Part p) => [
    for (final q in written)
      if (q.part == p) q,
  ];

  static Question question(String id) => written.firstWhere((q) => q.id == id);

  static Interrupt interrupt(String id) => interrupts.firstWhere((i) => i.id == id);

  static List<Interrupt> get timed => [
    for (final i in interrupts)
      if (i.timed) i,
  ];

  /// The timed question whose time has come most recently today, or null before 11:00.
  static Interrupt? dueAt(DateTime now) {
    final m = now.hour * 60 + now.minute;
    Interrupt? due;
    for (final i in timed) {
      if (i.minuteOfDay <= m) due = i;
    }
    return due;
  }

  /// The next timed question after [now] today, or null after 21:00.
  static Interrupt? nextAfter(DateTime now) {
    final m = now.hour * 60 + now.minute;
    for (final i in timed) {
      if (i.minuteOfDay > m) return i;
    }
    return null;
  }
}

/// The game board (section VII of the letter): six parts and what each is in the game.
enum Piece { vision, antiVision, mission, boss, quests, rules }

extension PieceWords on Piece {
  /// The game word, hand-lettered.
  String get word => switch (this) {
    Piece.vision => 'win',
    Piece.antiVision => 'stake',
    Piece.mission => 'mission',
    Piece.boss => 'boss fight',
    Piece.quests => 'quests',
    Piece.rules => 'rules',
  };

  String get name => switch (this) {
    Piece.vision => 'vision',
    Piece.antiVision => 'anti-vision',
    Piece.mission => 'one-year goal',
    Piece.boss => 'one-month project',
    Piece.quests => 'daily levers',
    Piece.rules => 'constraints',
  };

  String get prompt => switch (this) {
    Piece.vision => 'The ideal life you think you want, and can improve as you work toward it.',
    Piece.antiVision => 'The life you never want to experience again. What happens if you lose or give up.',
    Piece.mission => 'What your life looks like in one year. Your one priority.',
    Piece.boss => 'What you need to learn, the skill to acquire, or the thing to build this month that moves you toward the year.',
    Piece.quests => 'The two or three needle-moving tasks that bring the project closer, every day. One per line.',
    Piece.rules => 'What you are not willing to sacrifice to get there. One per line.',
  };

  bool get isList => this == Piece.quests || this == Piece.rules;
}

/// The nine stages of ego development the letter summarises (Loevinger, Cook-Greuter):
/// where you place yourself is the level you are playing at.
class Stage {
  const Stage(this.number, this.name, this.text);
  final int number;
  final String name;
  final String text;

  static const all = <Stage>[
    Stage(1, 'Impulsive', 'No gap between impulse and action. Black-and-white thinking.'),
    Stage(2, 'Self-protective', 'The world is dangerous, so you look out for yourself.'),
    Stage(3, 'Conformist', 'You are your group, and its rules feel like reality itself.'),
    Stage(4, 'Self-aware', "You notice an inner life that doesn't match the outside, and don't know what to do with it yet."),
    Stage(5, 'Conscientious', 'You build your own principles and hold yourself to them.'),
    Stage(6, 'Individualist', 'You see your principles were shaped by where you came from, and hold them more loosely.'),
    Stage(7, 'Strategist', 'You work within systems while aware of your own part in them.'),
    Stage(8, 'Construct-aware', 'You see every framework, your identity included, as a useful fiction.'),
    Stage(9, 'Unitive', 'Work, rest and play feel like the same thing. Presence responding to what arises.'),
  ];
}
