import 'dart:ui' show Rect;
import '../core/models.dart';

const _moth = 'fx/moth', _rat = 'anim/rat_run', _crow = 'fx/crow', _ghost = 'fx/ghost', _pony = 'anim/pony_sneak';
const _grounds = 'ui/map_grounds';

const _rooms = <Room>[
  Room('01_library', 'The Library', ['pearl_earring', 'torn_photo'], mapX: 0.39, mapY: 0.452, area: Rect.fromLTRB(135, 612, 580, 842), hook: 'Ten thousand books and one very nervous fireplace.', visitors: [Visitor(_moth, from: (.60, .30), to: (.82, .20), size: .07, wobble: .04)]),
  Room('02_dining_room', 'The Dining Room', ['teacup_rose', 'burnt_fuse', 'stained_napkin'], mapX: 0.28, mapY: 0.612, area: Rect.fromLTRB(95, 862, 430, 1108), hook: 'The cake exploded. Everyone says it was like that when they got here.', visitors: [Visitor(_moth, from: (.30, .16), to: (.68, .13), size: .06, wobble: .03)]),
  Room('03_rose_bedroom', 'Rose\'s Bedroom', ['medicine_bottle', 'fake_pearls', 'diary'], mapX: 0.3, mapY: 0.3, area: Rect.fromLTRB(135, 375, 430, 592), hook: 'Somebody made the bed. Nobody will admit it.', visitors: [Visitor(_moth, from: (.10, .32), to: (.92, .42), size: .07, seconds: 9, wobble: .05)]),
  Room('04_kitchen', 'The Kitchen', ['bakery_receipt', 'tea_tin'], mapX: 0.72, mapY: 0.612, area: Rect.fromLTRB(516, 862, 845, 1108), hook: 'Something in here smells funny. It might be an alibi.', visitors: [Visitor(_rat, from: (-.1, .87), to: (1.1, .87), size: .16, seconds: 4, pause: 14)]),
  Room('05_game_room', 'The Game Room', ['iou_note', 'bow_tie'], mapX: 0.29, mapY: 0.749, area: Rect.fromLTRB(95, 1130, 432, 1338), hook: 'This pool table has seen things. Mostly debt.', visitors: [Visitor(_moth, from: (.48, .33), to: (.72, .30), size: .06, wobble: .03)]),
  Room('06_garage', 'The Garage', ['broken_headlight', 'tow_receipt'], mapX: 0.71, mapY: 0.749, area: Rect.fromLTRB(528, 1130, 830, 1338), hook: 'One fancy car. Zero eye contact.', visitors: [Visitor(_moth, from: (.10, .22), to: (.26, .20), size: .06, wobble: .03), Visitor(_rat, from: (1.1, .87), to: (-.1, .87), size: .16, seconds: 4, pause: 18)]),
  Room('07_greenhouse', 'The Greenhouse', ['ghost_projector', 'tunnel_map', 'foxglove'], mapX: 0.1, mapY: 0.47, area: Rect.fromLTRB(2, 545, 118, 885), hook: 'Everything in here is blooming. Especially the lies.', visitors: [Visitor(_moth, from: (.20, .18), to: (.90, .33), size: .07, seconds: 10, wobble: .06)]),
  Room('08_garden', 'The Garden', ['broken_phone', 'shovel'], mapX: 0.9, mapY: 0.475, area: Rect.fromLTRB(828, 630, 939, 905), hook: 'There is a ghost out here. It leaves footprints.', visitors: [Visitor(_crow, from: (-.2, .15), to: (1.2, .08), size: .2, seconds: 6, pause: 9, wobble: .02), Visitor(_ghost, from: (.30, .46), to: (.58, .43), size: .11, seconds: 9, pause: 16, wobble: .01)]),
  Room('09_study', 'The Study', ['second_will', 'ledger', 'cheque', 'vet_diploma', 'typewriter_ribbon'], mapX: 0.7, mapY: 0.3, area: Rect.fromLTRB(520, 375, 805, 592), hook: 'Nobody locks this many drawers for fun.', visitors: [Visitor(_moth, from: (.05, .47), to: (.28, .50), size: .06, wobble: .03)]),
  Room('10_wine_cellar', 'The Wine Cellar', ['food_tray', 'white_butler_glove'], mapX: 0.53, mapY: 0.92, area: Rect.fromLTRB(235, 1365, 800, 1640), hook: 'It is dark, it is cold, and somebody eats dinner down here.', visitors: [Visitor(_rat, from: (1.1, .85), to: (-.1, .87), size: .15, seconds: 4, pause: 12), Visitor(_moth, from: (.36, .38), to: (.62, .36), size: .06, wobble: .03)]),
  Room('11_attic', 'The Attic', ['baby_photo', 'wig', 'fake_blood'], mapX: 0.5, mapY: 0.163, area: Rect.fromLTRB(190, 85, 750, 362), peak: true, hook: 'Eighty years of secrets and no elevator.', visitors: [Visitor(_moth, from: (.14, .46), to: (.30, .43), size: .06, wobble: .03)]),
  Room('12_secret_room', 'The Secret Room', ['video_tape', 'poison_vial', 'pickle_brooch'], mapX: 0.78, mapY: 0.441, area: Rect.fromLTRB(662, 612, 795, 826), hook: 'Ten people forgot to mention this room. Ten.', visitors: [Visitor(_rat, from: (-.1, .87), to: (1.1, .87), size: .15, seconds: 4, pause: 16)]),
  Room('13_chapel', 'The Chapel', ['headshot', 'cash_envelope'], mapX: 0.242, mapY: 0.773, area: Rect.fromLTRB(73, 1158, 385, 1375), hook: 'A funeral with snacks. What could go wrong?', map: _grounds, visitors: [Visitor(_moth, from: (.70, .30), to: (.88, .24), size: .06, wobble: .03)]),
  Room('14_crypt', 'The Family Crypt', ['black_veil'], mapX: 0.5, mapY: 0.939, area: Rect.fromLTRB(112, 1430, 832, 1653), hook: 'Everybody down here is dead. Probably.', map: _grounds, visitors: [Visitor(_rat, from: (-.1, .87), to: (1.1, .87), size: .15, seconds: 4, pause: 13)]),
  Room('15_ballroom', 'The Ballroom', ['pony_mask', 'cut_rope', 'opera_glove'], mapX: 0.5, mapY: 0.575, area: Rect.fromLTRB(112, 798, 832, 1045), hook: 'The chandelier fell. I think it had help.', map: _grounds, visitors: [Visitor(_moth, from: (.20, .20), to: (.76, .16), size: .06, wobble: .04)]),
  Room('16_clock_tower', 'The Clock Tower', ['lemon_drops'], mapX: 0.748, mapY: 0.355, area: Rect.fromLTRB(592, 262, 818, 678), hook: 'Two hundred steps up. One very fast way down.', map: _grounds, visitors: [Visitor(_crow, from: (-.2, .20), to: (1.2, .13), size: .18, seconds: 6, pause: 11, wobble: .02), Visitor(_pony, from: (-.3, .89), to: (1.3, .89), size: .34, seconds: 11, pause: 24)]),
  Room('17_pickle_factory', 'The Old Pickle Factory', ['shoe_buckle', 'biscuit_bow'], mapX: 0.257, mapY: 0.317, area: Rect.fromLTRB(50, 333, 435, 613), hook: 'They have my dog. I have a flashlight and no plan.', map: _grounds, visitors: [Visitor(_rat, from: (1.1, .87), to: (-.1, .87), size: .15, seconds: 4, pause: 15), Visitor(_pony, from: (-.3, .87), to: (1.3, .87), size: .32, seconds: 12, pause: 26)]),
  Room('18_servants_passage', 'The Secret Passage', ['dumbwaiter_rope', 'wedding_photo'], mapX: 0.74, mapY: 0.773, area: Rect.fromLTRB(532, 1145, 863, 1375), hook: 'The walls have ears. Also stairs.', map: _grounds, visitors: [Visitor(_rat, from: (-.1, .87), to: (1.1, .87), size: .15, seconds: 4, pause: 12)]),
];

final Map<String, Room> rooms = {for (final r in _rooms) r.id: r};

/// Names that do not read well when made from the file name.
const _names = {
  'teacup_rose': 'Broken teacup',
  'burnt_fuse': 'Old fuse',
  'iou_note': 'I.O.U. note',
  'ear_trumpet': 'Ear trumpet',
  'cheque': 'Torn check',
  'wig': 'White wig',
  'rat': 'Rat',
  'dumbwaiter_rope': 'Frayed rope',
  'biscuit_bow': 'Tiny bow tie',
  'headshot': 'Actor photo',
  'mouse_house': 'Mouse house',
  'bone_key': 'Bone key',
  'pickle_brooch': 'Pickle brooch',
  'ghost_projector': 'Projector',
  'white_butler_glove': 'White glove',
  'grape_bunch': 'Grapes',
  'coin_sack': 'Sack of coins',
};
String itemName(String id) => _names[id] ?? '${id[0].toUpperCase()}${id.substring(1).replaceAll('_', ' ')}';
