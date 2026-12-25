import '../core/models.dart';

const _all = [
  Ending('end_true', 'Everyone Lied', 'Everyone lied. But only one of us did it for money. ...Okay, three of us.', good: true),
  Ending('end_two', 'Hargrove and Dog', 'One of us can smell a liar. The other one has thumbs.', good: true),
  Ending('end_nell_lied', 'The Last Lie', 'The truth was right there in your pocket. Next to the spoon.'),
  Ending('end_grubb_wins', 'Wish You Were Here', '"Wish you were here. Actually, no." It came on a postcard. With a palm tree.'),
  Ending('end_wrong_vivian', 'Wrong Cell, Darling', 'The wrong person went to jail. According to Vivian, the curtains in there are the real crime.'),
  Ending('end_butler', 'The Butler Did It', 'The butler did it. How original. He even brought his own tray.'),
  Ending('end_duke', 'Exit, Stage Left', 'The wrong man went to prison. He opened there on Friday. The reviews were mixed.'),
];
final Map<String, Ending> endingBook = {for (final e in _all) e.id: e};
