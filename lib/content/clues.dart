import '../core/models.dart';
import 'story.dart' show caseTwoAt;

const _all = <Clue>[
  Clue('pearl_earring', 'Pearl Earring', 'clues/pearl_earring', 'One earring. Somewhere there is a very lopsided woman.'),
  Clue('torn_photo', 'Torn Photo', 'items/01_library/torn_photo', 'Half a photo of this house. Somebody tore the people out of it.'),
  Clue('teacup_rose', 'Broken Teacup', 'clues/rose_teacup', 'Rose\'s nightly tea. The stain smells wrong. Bitter, like Vivian.'),
  Clue('burnt_fuse', 'Cut Fuse', 'clues/burnt_fuse', 'Burnt? No. This was cut. Somebody wanted it dark.'),
  Clue('stained_napkin', 'Soaked Napkin', 'items/02_dining_room/stained_napkin', 'A whole cup of tea in one napkin. Rose poured it out. Why?'),
  Clue('medicine_bottle', 'Medicine Bottle', 'clues/medicine_bottle', 'Prescribed by Dr. Marsh. The label has a paw on it.'),
  Clue('fake_pearls', 'Fake Pearls', 'clues/fake_pearls', 'The pearl is peeling. Rose wore plastic to her own party.'),
  Clue('diary', 'Rose\'s Diary', 'items/03_rose_bedroom/diary', '"Tea tastes funny again. Told no one. Smiled at everyone." She knew.'),
  Clue('bakery_receipt', 'Bakery Receipt', 'clues/bakery_receipt', 'One pink cake, extra large. Forty dollars. Paid in cash and shame.'),
  Clue('tea_tin', 'Tea Tin', 'clues/tea_tin', 'White powder on the rim. That is not sugar. Biscuit, don\'t you dare.'),
  Clue('iou_note', 'Gambling I.O.U.', 'clues/iou_note', 'Forty thousand dollars. Signed with a little smiley face.'),
  Clue('bow_tie', 'Mustard Bow Tie', 'clues/mustard_bow_tie', 'Rose gave one to every man in the house last Christmas. This one has tea on it.'),
  Clue('broken_headlight', 'Broken Headlight', 'clues/broken_headlight', 'Smashed recently. There is gnome in it.'),
  Clue('tow_receipt', 'Towing Notice', 'items/06_garage/tow_receipt', '"Patrol car blocking Hargrove gate. 8:05 PM. Driver snoring."'),
  Clue('ghost_projector', 'Ghost Kit', 'clues/ghost_sheet', 'A projector and a bed sheet. The afterlife is on a budget.'),
  Clue('tunnel_map', 'Tunnel Map', 'clues/tunnel_map', 'A dotted line from the greenhouse to the wine cellar.'),
  Clue('foxglove', 'Foxglove', 'clues/foxglove', 'Pretty. Poisonous. The cabinet it lives in was forced open.'),
  Clue('broken_phone', 'Cracked Phone', 'clues/cracked_phone', 'It kept recording in the dark. Somebody hums the pickle jingle. The last note goes UP.'),
  Clue('shovel', 'Muddy Shovel', 'items/08_garden/shovel', 'Fresh dirt. Nobody gardens at midnight for fun.'),
  Clue('second_will', 'Second Will', 'clues/second_will', 'Newer than the one Grubb read out. It fires Grubb on page one.'),
  Clue('ledger', 'Trust Ledger', 'clues/trust_ledger', 'Two million dollars to a "Home for Retired Ponies". I have questions for the ponies.'),
  Clue('cheque', 'Torn Check', 'clues/torn_cheque', 'From Grubb to Dr. Marsh. "For your discretion." Torn in half.'),
  Clue('vet_diploma', 'Vet Diploma', 'clues/vet_diploma', 'Julian Marsh, Doctor of Puppies. Hidden in Grubb\'s files.'),
  Clue('food_tray', 'Midnight Snack', 'clues/food_tray', 'Half a pickle sandwich, still fresh. Lipstick on the cup.'),
  Clue('white_butler_glove', 'Dusty Glove', 'clues/butler_glove', 'Pemberton never has dust on him. Until now.'),
  Clue('baby_photo', 'Baby Photo', 'clues/baby_photo', 'The other half of the torn photo. A baby with very familiar curls.'),
  Clue('wig', 'Spare Hair', 'clues/wig_stand', 'It is a wig. It has always been a wig.'),
  Clue('fake_blood', 'Stage Blood', 'clues/stage_blood', 'Cherry flavored. I checked. I regret how I checked.'),
  Clue('video_tape', 'Security Tape', 'clues/video_tape', '9:41 PM. A man at the fuse box, then at the tea tray. No face. But the last note goes UP.'),
  Clue('poison_vial', 'Glass Vial', 'clues/poison_vial', 'Foxglove, ground and bottled. Almost empty. This was not the first cup.'),
  Clue('headshot', 'Actor Photo', 'clues/headshot', 'Duke, in tights, crying at a skull. The skull is the better actor.'),
  Clue('cash_envelope', 'Cash Envelope', 'clues/cash_envelope', 'Small bills and a typed script. "Burst in. Weep." Every letter E jumps.'),
  Clue('black_veil', 'Black Veil', 'clues/black_veil', 'Pickle juice on the lace. Who snacks at a funeral?'),
  Clue('typewriter_ribbon', 'Typewriter Ribbon', 'items/09_study/typewriter_ribbon', 'From the old typewriter in the study. The letter E jumps, just like in Duke\'s script.'),
  Clue('pony_mask', 'Pony Mask', 'clues/pony_mask', 'Everyone at the ball wore one. This one smells like lemon and panic.'),
  Clue('cut_rope', 'Cut Rope', 'clues/cut_rope', 'It held up four hundred pounds of chandelier. Garden shears. One clean snip.'),
  Clue('opera_glove', 'Emerald Glove', 'clues/opera_glove', 'Full of crystals. Somebody was shopping on the chandelier.'),
  Clue('lemon_drops', 'Lemon Drops', 'clues/lemon_drops', 'At the top of four hundred steps. Whoever pushed me has a sweet tooth.'),
  Clue('pickle_brooch', 'Pickle Brooch', 'items/12_secret_room/pickle_brooch', 'Rose\'s favorite. There is fresh clock oil on the pin.'),
  Clue('ransom_note', 'Ransom Note', 'clues/ransom_note', 'Typed. The E jumps. Signed with a paw print. He made Biscuit SIGN it.'),
  Clue('biscuit_bow', 'Tiny Bow Tie', 'clues/biscuit_bow', 'Biscuit\'s. He bit it himself. He was trying to leave me a trail.'),
  Clue('shoe_buckle', 'Shiny Buckle', 'clues/shoe_buckle', 'Bea said somebody in very shiny shoes stepped on her tulips. One shoe is less shiny now.'),
  Clue('dumbwaiter_rope', 'Dumbwaiter Rope', 'clues/dumbwaiter_rope', 'Pantry to laundry in ten seconds. There is a mustard thread in it. And butter.'),
  Clue('wedding_photo', 'Reno Photo', 'clues/wedding_photo', 'A tiny bride. Enormous hair. The groom looks exactly like a man who was hired to be the groom.'),
  Clue('police_notebook', 'Boone\'s Notebook', 'clues/police_notebook', 'Eleven pages of evidence. All of them are donuts.'),
];

/// Clues of the second case. Each case has its own notebook.
const _two = <Clue>[
  Clue('grappling_hook', 'Grappling Hook', 'clues/grappling_hook', 'Lavender lint on the rope. Somebody skipped the ticket office.'),
  Clue('duke_scarf', 'Torn Scarf', 'clues/duke_scarf', 'Half of Duke\'s scarf. There is a kiss on it. It is not Rose\'s color.'),
  Clue('gold_button', 'Gold Button', 'clues/gold_button', 'Off a white uniform. It was at the railing, right where Duke went over.'),
  Clue('duke_vows', 'Duke\'s Vows', 'clues/duke_vows', 'I cried twice. On the back it says: "Must tell Rosie. THE PONIES ARE BACK."'),
  Clue('wig_glue', 'Wig Glue', 'clues/wig_glue', 'Rose\'s. Empty. Today her hair is held on by attitude.'),
  Clue('poker_chips', 'Poker Chips', 'items/21_casino/poker_chips', 'Four hundred dollars. There is shrimp sauce on every single one.'),
  Clue('marked_card', 'Four Aces', 'clues/marked_card', 'Somebody had four aces and folded. At one in the morning. Nobody folds four aces.'),
  Clue('paper_crown', 'Royal Crown', 'items/22_theater/paper_crown', 'Party popper gold. Soaked in seawater. Long live the king.'),
  Clue('stage_rope', 'Cut Rope', 'clues/stage_rope', 'One clean cut. I have seen this trick before. It had a chandelier on it.'),
  Clue('insurance_policy', 'Ship Insurance', 'clues/insurance_policy', 'Twenty million dollars if this boat sinks. Signed yesterday.'),
  Clue('prison_postcard', 'Prison Postcard', 'clues/prison_postcard', '"Proud of you, son. Finish the job. P.S. The last note goes UP." It smells like lemon.'),
  Clue('guest_book', 'The Guest Book', 'clues/guest_book', 'It is not a guest book. It is a contract. And I signed it.'),
  Clue('valve_handle', 'Valve Handle', 'items/24_engine_room/valve_handle', 'Big, red, and exactly the size of the hole in the pipe.'),
  Clue('letter_bundle', 'Lost Letters', 'clues/letter_bundle', 'Forty-four years of them. Rose to Violet. Violet to Rose. Not one was ever delivered.'),
  Clue('baby_bracelet', 'Baby Bracelet', 'clues/baby_bracelet', 'Tiny. Silver. A heart and an anchor. Somebody kept it safe for a very long time.'),
];

final Map<String, Clue> clueBook = {for (final c in [..._all, ..._two]) c.id: c};

/// The notebook of the case that [chapter] belongs to, in story order.
List<String> clueOrder(int chapter) => [for (final c in chapter < caseTwoAt ? _all : _two) c.id];
