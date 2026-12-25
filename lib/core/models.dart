import 'dart:ui' show Rect;

/// One spoken line. [who] is a character id, or null for the narrator.
class Line {
  const Line(this.who, this.text, [this.mood = 'neutral', this.sfx]);
  final String? who;
  final String text;
  final String mood;

  /// A sound that plays when the line starts. Loud ones also shake the picture.
  final String? sfx;
}

class Person {
  const Person(this.id, this.name, this.role, {this.wrong = const []});
  final String id;
  final String name;
  final String role;

  /// Replies when the player shows a clue that proves nothing.
  final List<String> wrong;
}

class Clue {
  const Clue(this.id, this.title, this.image, this.note);
  final String id;
  final String title;
  final String image;

  /// What Nell writes about it in her notebook.
  final String note;
}

class Room {
  const Room(this.id, this.name, this.clues, {this.mapX = .5, this.mapY = .5, this.map = 'ui/map_mansion', required this.area, this.peak = false, required this.hook, this.visitors = const []});
  final String id;

  /// The picture this room is drawn on.
  final String map;
  final String name;

  /// Item ids that are real clues. They are always on the list.
  final List<String> clues;
  final double mapX, mapY;

  /// Where the room sits in the map picture, in pixels of that picture (941 x 1672). [peak] is the triangle under the roof.
  final Rect area;
  final bool peak;

  /// Nell's note about the room, shown on the map before she goes in.
  final String hook;
  final List<Visitor> visitors;
}

/// A small animated guest that crosses a room now and then.
class Visitor {
  const Visitor(this.anim, {required this.from, required this.to, required this.size, this.seconds = 6, this.pause = 8, this.wobble = 0});
  final String anim;
  final (double, double) from, to;
  final double size, wobble;
  final int seconds, pause;
}

class Statement {
  const Statement(this.text, {required this.press, this.clue, this.also = const [], this.caught = const [], this.bonus = false, this.mood = 'neutral'});
  final String text;
  final String mood;

  /// Answer when the player presses for details.
  final List<Line> press;

  /// The clue that breaks this statement. Null when the statement is true.
  final String? clue;
  final List<String> also;
  final List<Line> caught;

  /// A bonus catch pays coins but is not needed to finish.
  final bool bonus;

  bool brokenBy(String id) => id == clue || also.contains(id);
}

sealed class Beat {
  const Beat();
}

/// A story moment. [art] is a full illustration, or a room with large characters in front.
class SceneBeat extends Beat {
  const SceneBeat(this.art, this.lines, {this.storm = false, this.giveClue, this.tune = 'mansion'});
  final String art;
  final List<Line> lines;
  final bool storm;
  final String? giveClue;

  /// Music for this moment.
  final String tune;
}

class SearchBeat extends Beat {
  const SearchBeat(this.roomId);
  final String roomId;
}

class QuestionBeat extends Beat {
  const QuestionBeat(this.id, this.who, this.roomId, this.statements, {required this.intro, required this.outro});
  final String id;
  final String who;
  final String roomId;
  final List<Statement> statements;
  final List<Line> intro, outro;
  int get needed => statements.where((s) => s.clue != null && !s.bonus).length;
}

class Option {
  const Option(this.id, this.text, [this.reply = const []]);
  final String id;
  final String text;

  /// What the other person says back.
  final List<Line> reply;
}

class ChoiceBeat extends Beat {
  const ChoiceBeat(this.id, this.art, this.prompt, this.options);
  final String id;
  final String art;
  final Line prompt;
  final List<Option> options;
}

class AccuseBeat extends Beat {
  const AccuseBeat();
}

class Chapter {
  const Chapter(this.number, this.title, this.tease, this.beats, {this.cover = 'scenes/title', this.mascot = 'anim/biscuit_suspicious'});
  final int number;
  final String title;
  final String tease;
  final List<Beat> beats;

  /// Picture and small animation on the chapter card.
  final String cover, mascot;
}

class Ending {
  const Ending(this.id, this.title, this.quote, {this.good = false});
  final String id;
  final String title;
  final String quote;
  final bool good;
}
