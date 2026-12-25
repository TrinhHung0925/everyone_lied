import '../core/models.dart';
import 'story_two.dart';

const n = 'nell', r = 'rose', v = 'vivian', c = 'chet', p = 'pemberton', m = 'marsh', d = 'dolly', ps = 'preston', b = 'bea', g = 'grubb', s = 'boone', dk = 'duke', po = 'pony', vi = 'violet', ca = 'captain';

// How to read the humming: the pickle jingle ends on a LOW note, written "Hm-hm-hmm."
// Only the poisoner ends it on a HIGH note, written "Hm-hm-HMM?". Keep that spelling exact.

/// Index of the first chapter of case two. It opens after the true ending of case one.
const caseTwoAt = 10;

const story = <Chapter>[
  Chapter(1, 'The Last Birthday', 'Eighty candles. One victim. Zero people who can keep a story straight.', cover: 'scenes/ch1_1_arrival', [
    SceneBeat('scenes/ch1_1_arrival', [
      Line(null, 'This is the story of a murder, a mansion, and a house full of liars. I should know. I was there.'),
      Line(null, 'The wet one is Nell. She has a suitcase, forty-one dollars, and no idea I\'m telling you this.'),
      Line(n, 'I inherited a mansion today. I also got fired today. Big day.'),
      Line(n, 'Aunt Rose and I weren\'t close. She mailed me twenty dollars every birthday. I mailed it back.', 'sad'),
      Line(p, 'Miss Hargrove. You are wet.'),
      Line(n, 'Pemberton! You remember me from the party.', 'fake_smile'),
      Line(p, 'You came late and ate eleven shrimp, Miss. And now you are our detective. The house is thrilled.', 'smug'),
    ], storm: true),
    SceneBeat('scenes/ch1_2_toast', [
      Line(null, 'Three nights ago. Aunt Rose turned eighty.'),
      Line(r, 'I made a fortune in pickles, and I plan to spend every penny before I go. Cheers, vultures!', 'smug'),
      Line(r, 'And whoever keeps singing my jingle wrong: the last note goes DOWN. Sing it wrong once more and I\'ll haunt you.', 'angry'),
      Line(null, 'At 9:40, the lights went out.'),
    ], storm: true),
    SceneBeat('scenes/ch1_3_cake', [
      Line(p, 'When they returned, Madam was face-down in the buttercream.', 'sad'),
      Line(s, 'Natural causes. Eighty years old. Big cake. Case closed.', 'smug'),
    ]),
    SceneBeat('rooms/01_library', [
      Line(g, 'Oh, my dear girl. You have her eyes. I was her lawyer for forty years. I cried so hard I billed myself.', 'sad'),
      Line(g, 'Rose left a letter: "If I die at my own party, somebody did it." The house is yours, Nell, IF you find out who. You have ten nights.'),
      Line(n, 'And if I can\'t?', 'talk'),
      Line(g, 'Then it all goes to charity. A home for retired ponies.', 'fake_smile'),
      Line(n, '...I would be fighting PONIES?', 'shocked'),
      Line(g, 'Very old ones, my dear. Good luck! Hm-hm-HMM?', 'neutral'),
    ]),
    ChoiceBeat('nell_lie', 'rooms/01_library', Line(s, 'For my report. What time did YOU get here that night, miss?', 'talk'), [
      Option('calm', 'Around 10:15.'),
      Option('excuse', 'Late. My bus broke down.'),
      Option('dodge', 'Why, am I a suspect?'),
    ]),
    SceneBeat('rooms/01_library', [
      Line(s, 'Works for me. I\'ll be in the car. Investigating.', 'smug'),
      Line(null, 'Biscuit, Rose\'s pug, tilts his head. He is looking right at you.', 'biscuit'),
      Line(n, 'What? ...Come on, dog. Let\'s find out who killed Aunt Rose.', 'fake_smile'),
    ]),
    SearchBeat('01_library'),
    SearchBeat('02_dining_room'),
    SceneBeat('scenes/ch1_4_library_confront', [
      Line(n, 'Vivian? Why are you in here with a flashlight?', 'talk'),
      Line(v, 'I\'m reading, darling. In the dark. For my skin.', 'fake_smile'),
    ]),
    QuestionBeat('q_vivian', v, '01_library', [
      Statement('I was in the dining room all night, darling. Ask the soup.', press: [Line(n, 'All night?', 'talk'), Line(v, 'I may have powdered my nose. For an hour. It\'s a big nose. Don\'t write that down.', 'angry')]),
      Statement('I adored Aunt Rose. We were practically sisters.', press: [Line(n, 'She called you "the draft from the hallway".', 'smug'), Line(v, 'That was our little joke!', 'fake_smile')]),
      Statement('I have never set foot in that dusty library.', clue: 'pearl_earring', mood: 'smug', press: [Line(n, 'Never? Not once?', 'talk'), Line(v, 'Books make me itch. Check anything you like.', 'smug')], caught: [
        Line(n, 'Then your earring went in without you.', 'smug'),
        Line(v, 'That could be anyone\'s!', 'angry'),
        Line(n, 'You\'re wearing the other one.', 'smug'),
        Line(v, '...', 'caught'),
      ]),
      Statement('I left the table before the cake. Carbs.', press: [Line(n, 'So you missed the murder because of bread?', 'talk'), Line(v, 'Discipline, darling. You should try it.', 'smug')]),
    ], intro: [
      Line(v, 'Make it quick. Grief is terribly aging.', 'sad'),
    ], outro: [
      Line(v, 'Fine! I was looking for the will! And I sold Rose\'s real pearls. The ones she wore are plastic.', 'caught'),
      Line(v, 'My husband lost everything we had. I haven\'t paid for lunch since April. I just... order for other people.', 'sad'),
      Line(n, 'Vivian...', 'sad'),
      Line(v, 'Don\'t you dare be nice to me. My mascara isn\'t waterproof. I sold the good one.', 'angry'),
    ]),
    ChoiceBeat('secret_vivian', 'rooms/01_library', Line(v, 'You won\'t tell the others that I\'m poor. Will you?', 'sad'), [
      Option('keep', 'Your secret is safe.', [Line(v, 'Oh. How... decent. I\'ll try not to hold it against you.', 'neutral')]),
      Option('tell', 'They deserve the truth.', [Line(v, 'Then I shall need a bigger hat.', 'angry')]),
    ]),
    SceneBeat('rooms/02_dining_room', [
      Line(null, 'CRUNCH. Crunch, crunch. Somewhere upstairs.'),
      Line(n, 'Pemberton, who\'s upstairs?', 'shocked'),
      Line(p, 'No one, Miss. The house is old.'),
      Line(p, 'It snacks.', 'fake_smile'),
    ], storm: true),
  ]),
  Chapter(2, 'Bad Medicine', 'The doctor is in. In way over his head.', cover: 'scenes/ch2_2_tea', mascot: 'anim/marsh_act', [
    SceneBeat('scenes/ch2_1_will_reading', [
      Line(null, 'They say it rains whenever somebody tells a lie. In this town, people own very good boots.'),
      Line(g, 'Any luck, my dear? I hate to gossip. So I\'ll whisper it.', 'fake_smile'),
      Line(g, 'Rose drank tea every night. DOLLY\'S tea. And Rose was about to let Dolly go.', 'talk'),
      Line(n, 'Dolly? The cook?', 'shocked'),
      Line(g, 'You didn\'t hear it from me. Hm-hm-HMM?', 'smug'),
    ]),
    SceneBeat('scenes/ch2_2_tea', tune: 'tense', [
      Line(null, 'The night of the party. 9:41. Someone visits the tea tray in the dark.'),
      Line(null, 'White gloves. Steady hands. This is not their first time.'),
    ], storm: true),
    SearchBeat('03_rose_bedroom'),
    SearchBeat('04_kitchen'),
    SceneBeat('scenes/ch2_4_store_cake', [
      Line(d, 'Hm-hm-hmm. Oh! Nell! Honey! Nothing\'s behind my back! You hungry?', 'fake_smile'),
      Line(n, 'Dolly, that box says it\'s from a bakery.', 'smug'),
      Line(d, 'That box is a LIAR.', 'angry'),
    ]),
    QuestionBeat('q_dolly', d, '04_kitchen', [
      Statement('I made Rose\'s tea every night for thirty years.', press: [Line(n, 'Did it ever taste funny?', 'talk'), Line(d, 'She started leaving it full. Last month. She said, "Dolly, it isn\'t you." Broke my heart anyway.', 'sad')]),
      Statement('That birthday cake? Baked it myself. Six hours!', clue: 'bakery_receipt', mood: 'smug', press: [Line(n, 'What\'s the recipe?', 'talk'), Line(d, 'Cake... flour. Cake... eggs. Cake... cake.', 'fake_smile')], caught: [
        Line(n, 'Six hours? The receipt says six minutes. You double-parked.', 'smug'),
        Line(d, 'FINE! It\'s store-bought! Forty dollars!', 'caught'),
      ]),
      Statement('The tea tin sits on the barrel. Anybody can reach it.', press: [Line(n, 'Even that night?', 'talk'), Line(d, 'ESPECIALLY that night. My kitchen was a bus station.', 'angry')]),
      Statement('Rose was never going to fire me. She owes me vacation days.', press: [Line(n, 'How many?', 'talk'), Line(d, 'Four hundred and twelve.', 'sad')]),
    ], intro: [Line(d, 'Ask me anything. Sit. Eat. Then ask me anything.', 'talk')], outro: [
      Line(d, 'My hands shake now, honey. I can\'t pipe a rose anymore. Thirty years of cakes, and I bought her LAST one.', 'sad'),
      Line(n, 'She would have loved it.', 'sad'),
      Line(d, 'She was face-first in it! That\'s the nicest thing anyone\'s ever done to my cake!', 'sad'),
      Line(n, 'Who came through here that night?', 'talk'),
      Line(d, 'Marsh wanted ham. Grubb wanted lemon. Chet wanted ME, and he left with a ladle mark.', 'smug'),
    ]),
    ChoiceBeat('secret_dolly', 'rooms/04_kitchen', Line(d, 'Don\'t tell them about my hands. Please. A cook without hands is just a loud lady.', 'sad'), [
      Option('keep', 'It was the best cake I ever saw.', [Line(d, 'C\'mere. You\'re getting a hug and a ham. You don\'t get a vote.', 'sad')]),
      Option('tell', 'You should tell them yourself.', [Line(d, 'Hmph. And here I was, saving you the big ham.', 'angry')]),
    ]),
    SceneBeat('scenes/ch2_3_doctor', [
      Line(m, 'Shh. I\'m examining... the scene.', 'fake_smile'),
      Line(n, 'Doctor, that\'s a pillow.', 'smug'),
      Line(m, 'And it is VERY sick.', 'sad'),
    ]),
    QuestionBeat('q_marsh', m, '03_rose_bedroom', [
      Statement('I examined Rose thoroughly. From the doorway.', press: [Line(n, 'You didn\'t touch her?', 'shocked'), Line(m, 'There was frosting. I have a condition. The condition is white pants.', 'sad')]),
      Statement('Time of death: 10:05. Cause of death: cake.', press: [Line(n, 'Is that a medical term?', 'talk'), Line(m, 'It sounds better in Latin. Cakus.', 'smug')]),
      Statement('I have treated humans for twenty years.', clue: 'medicine_bottle', also: ['vet_diploma'], mood: 'smug', press: [Line(n, 'Name one bone.', 'smug'), Line(m, 'The... long one. In the drumstick.', 'fake_smile')], caught: [
        Line(n, 'This label has a paw on it.', 'smug'),
        Line(m, 'That is... a very small hand.', 'fake_smile'),
        Line(n, 'Doctor. What do you do when a patient is nervous?', 'talk'),
        Line(m, 'I scratch behind the... oh no.', 'caught'),
      ]),
      Statement('I gave her only the finest medicine.', press: [Line(n, 'What was in it?', 'talk'), Line(m, 'Vitamins. Minerals. Chicken flavor.', 'fake_smile')]),
    ], intro: [Line(m, 'Of course I\'ll help. I took an oath. I think.', 'talk')], outro: [
      Line(n, 'You\'re a VET.', 'shocked'),
      Line(m, 'I\'m an EXCELLENT vet! Rose met me in a park. She said, "Doctor, I don\'t feel well." Nobody had ever called me "Doctor" without a leash.', 'sad'),
      Line(n, 'So no real doctor ever checked on Rose.', 'neutral'),
      Line(m, 'When you say it like that, it sounds bad.', 'caught'),
    ]),
    ChoiceBeat('secret_marsh', 'rooms/03_rose_bedroom', Line(m, 'If this gets out, I\'ll never work in this town again. Except on cows.', 'sad'), [
      Option('keep', 'I won\'t say a word, Doctor.', [Line(m, 'You called me Doctor. I need a minute.', 'sad')]),
      Option('tell', 'People could get hurt. It has to come out.', [Line(m, 'You\'re right. The cows will be thrilled.', 'sad')]),
    ]),
    SceneBeat('rooms/03_rose_bedroom', [
      Line(n, 'Pemberton. Where is Aunt Rose\'s body?', 'talk'),
      Line(p, 'Resting, Miss.', 'neutral'),
      Line(n, 'Resting WHERE?', 'angry'),
      Line(p, 'I would rather not say. She hates to be disturbed.', 'caught'),
      Line(n, '...HATES?', 'shocked'),
      Line(p, 'Hated. Good night, Miss.', 'fake_smile'),
    ], storm: true),
  ]),
  Chapter(3, 'The House Always Wins', 'A bad gambler, a good car, and an innocent gnome.', cover: 'scenes/ch3_2_crash', mascot: 'anim/chet_act', [
    SceneBeat('scenes/ch3_1_poker', [
      Line(null, 'Every Thursday, Chet Vance plays cards. Every Friday, Chet Vance sells something.'),
      Line(c, 'One more hand! I feel LUCKY! I\'ve felt lucky for eleven years!', 'fake_smile'),
    ]),
    SearchBeat('05_game_room'),
    SearchBeat('06_garage'),
    SceneBeat('rooms/05_game_room', [
      Line(n, 'I found a mustard bow tie with tea on it. Whose is it?', 'talk'),
      Line(p, 'Any gentleman\'s, Miss. Madam gave one to every man in this house last Christmas.'),
      Line(p, 'It was the anniversary of the mustard. Nobody dared not to wear it.', 'sad'),
      Line(n, 'So my best clue is a Christmas gift.', 'sad'),
      Line(p, 'Mr. Grubb never takes his off. Mr. Vance lost his in a bet. Mine is... in the wash.', 'caught'),
    ]),
    SceneBeat('scenes/ch3_2_crash', [
      Line(c, 'Whoa! Who parked this gnome here?!', 'shocked'),
      Line(n, 'Chet, why is Rose\'s car wearing a garden?', 'smug'),
    ]),
    QuestionBeat('q_chet', c, '05_game_room', [
      Statement('I\'m a winner, sweetheart. Always have been.', press: [Line(n, 'What did you win last?', 'talk'), Line(c, 'An argument. In 2009. Against a parrot.', 'smug')]),
      Statement('That car? Hasn\'t left the garage in years.', clue: 'broken_headlight', mood: 'fake_smile', press: [Line(n, 'Not even for a little drive?', 'talk'), Line(c, 'Car? What car? Who has cars anymore?', 'fake_smile')], caught: [
        Line(n, 'Then why is there a gnome in the headlight?', 'smug'),
        Line(c, 'The gnome came out of NOWHERE.', 'shocked'),
        Line(n, 'It\'s a gnome, Chet. It\'s been there since 1962.', 'neutral'),
      ]),
      Statement('I was shooting pool when it happened. Alone. Winning.', press: [Line(n, 'Winning against who?', 'talk'), Line(c, 'Left-handed Chet. Guy\'s a mess.', 'sad')]),
      Statement('Money? Money\'s never been better.', clue: 'iou_note', bonus: true, mood: 'smug', press: [Line(n, 'Really?', 'smug'), Line(c, 'I\'m rich in friends. Friends who know where I sleep.', 'fake_smile')], caught: [
        Line(n, 'You owe forty thousand dollars. You signed it with a smiley face.', 'smug'),
        Line(c, 'I wanted to keep the mood light!', 'caught'),
      ]),
    ], intro: [Line(c, 'Nellie! HA! Ha ha! What are we laughing about?', 'fake_smile')], outro: [
      Line(c, 'Okay! I was gonna sell the car, pay the guys, and steal it back. It\'s called a BUSINESS PLAN.', 'caught'),
      Line(c, 'Viv thinks we lost the money in stocks. If she finds out it was cards, I lose the only thing I ever won.', 'sad'),
      Line(n, 'You\'re too bad at crime to be the killer.', 'neutral'),
      Line(c, 'THANK you.', 'sad'),
    ]),
    ChoiceBeat('secret_chet', 'rooms/05_game_room', Line(c, 'You gonna tell my wife?', 'sad'), [
      Option('keep', 'That\'s your story to tell, Chet.', [Line(c, 'I\'ll tell her Thursday. ...Not Thursday. Friday.', 'sad')]),
      Option('tell', 'She already knows more than you think.', [Line(c, 'She KNOWS? ...Is that why she hides her purse in the freezer?', 'shocked')]),
    ]),
    SceneBeat('scenes/ch3_3_sheriff', [
      Line(null, 'Outside the gate, the law is on duty.'),
      Line(s, 'Zzz... freeze... zzz... sprinkles...'),
      Line(n, 'Sheriff!', 'angry'),
      Line(s, 'I\'M AWAKE. It was the butler.', 'shocked'),
    ], storm: true),
    QuestionBeat('q_boone', s, '06_garage', [
      Statement('Got the call at 10:16. Got here in four minutes.', press: [Line(n, 'The station is half an hour away.', 'smug'), Line(s, 'I took the fast road. The one that\'s... faster.', 'fake_smile')]),
      Statement('I was at the station all evening.', clue: 'tow_receipt', mood: 'smug', press: [Line(n, 'Anyone see you there?', 'talk'), Line(s, 'The vending machine. We\'re close.', 'smug')], caught: [
        Line(n, '"Patrol car blocking the Hargrove gate. 8:05. Driver snoring."', 'smug'),
        Line(s, 'I was resting my eyes. Tactically.', 'caught'),
        Line(n, 'For two hours?', 'talk'),
        Line(s, 'They were very tired eyes.', 'sad'),
      ]),
      Statement('I inspected everything. Mostly the buffet.', press: [Line(n, 'And your findings?', 'talk'), Line(s, 'Shrimp: suspicious. Ham: innocent.', 'smug')]),
      Statement('Nobody went in or out of that gate.', press: [Line(n, 'How do you know?', 'talk'), Line(s, 'They would\'ve had to move my car.', 'smug')]),
    ], intro: [Line(s, 'Make it fast. I got a two o\'clock nap.', 'neutral')], outro: [
      Line(s, 'But think about it. If I blocked the gate, nobody left. Your killer never went home.', 'neutral'),
      Line(n, 'Sheriff, that was... real police work.', 'shocked'),
      Line(s, 'Yeah. Felt weird. Here, take my notebook. I\'m scared of it now.', 'sad'),
    ]),
    SceneBeat('scenes/ch3_4_fusebox', tune: 'tense', [
      Line(n, 'One clean cut. And a mustard thread, caught on the little door.', 'talk'),
      Line(n, 'I\'ve seen that. That night. I...', 'caught'),
      Line(null, 'CLINK. Something shifts in your coat pocket. Biscuit sniffs it.'),
      Line(n, 'That\'s a spoon. People carry spoons. Don\'t look at me like that.', 'fake_smile'),
    ], giveClue: 'police_notebook'),
  ]),
  Chapter(4, 'Dearly Departed', 'The guest of honor is running late.', cover: 'scenes/husband', mascot: 'anim/duke_act', [
    SceneBeat('scenes/funeral', tune: 'chapel', [
      Line(null, 'Rose Hargrove\'s funeral. Black tie. Open bar. Closed coffin.', 'neutral', 'bell'),
      Line(p, 'Madam asked for something small and tasteful. Then she asked for a gold pickle on top.', 'sad'),
      Line(g, 'Such a loss. Lemon drop, my dear? They help me cry.', 'sad'),
      Line(s, 'Quick question. Is the bar also in mourning, or can I use it?', 'talk'),
      Line(null, 'In the back row, a tiny old lady in a black veil sobs louder than anyone. Between sobs, she crunches.', 'neutral', 'crunch'),
    ]),
    SceneBeat('scenes/husband', tune: 'tense', storm: true, [
      Line(dk, 'STOP THE FUNERAL!', 'angry', 'crash'),
      Line(dk, 'I am Duke Devereaux. And that woman... is my WIFE!', 'sad'),
      Line(v, 'Her WHAT?', 'shocked'),
      Line(c, 'HA! Ha ha! ...Does he get the car?', 'fake_smile'),
      Line(g, 'A husband! My, my. Then half of everything is his. What a shame for you, Nell.', 'smug'),
      Line(n, 'I\'m fighting ponies AND a husband?', 'shocked'),
    ]),
    SceneBeat('scenes/coffin', tune: 'chase', [
      Line(dk, 'ROSIE! Let me hold you one last time!', 'sad'),
      Line(p, 'Sir, I must insist that you do NOT hug the coffin.', 'shocked'),
      Line(null, 'He hugs the coffin.', 'neutral', 'crash'),
      Line(n, 'That\'s not Aunt Rose. That\'s forty jars of pickles.', 'shocked'),
      Line(s, 'She turned into PICKLES?', 'shocked'),
      Line(g, 'Where is the body? WHERE IS THE BODY?!', 'shocked', 'sting'),
      Line(null, 'Everyone is screaming. Only Mr. Grubb has stopped crying.'),
    ]),
    SearchBeat('13_chapel'),
    SceneBeat('rooms/14_crypt', tune: 'chapel', [
      Line(n, 'Pemberton. You carried that coffin in yourself.', 'angry'),
      Line(p, 'It did seem light, Miss. I put it down to the diet.', 'caught'),
      Line(s, 'No body, no murder. That\'s just math.', 'smug'),
      Line(n, 'Somebody STOLE her, Sheriff!', 'angry'),
      Line(s, 'Then it\'s a theft. I don\'t do thefts on weekends.', 'neutral'),
    ]),
    SearchBeat('14_crypt'),
    QuestionBeat('q_duke', dk, '13_chapel', [
      Statement('Rose and I met in Reno. She was losing. I was gorgeous.', press: [Line(n, 'What was she like?', 'talk'), Line(dk, 'Tiny. Furious. She sent back a glass of water.', 'sad')]),
      Statement('I have never acted a day in my life.', clue: 'headshot', mood: 'smug', press: [Line(n, 'Never?', 'talk'), Line(dk, 'I don\'t even know what a "matinee" is. At two. And seven-thirty.', 'fake_smile')], caught: [
        Line(n, 'Then who\'s this in the tights?', 'smug'),
        Line(dk, 'My twin. He died. Also in tights.', 'sad'),
        Line(n, 'Duke.', 'neutral'),
        Line(dk, '...He\'s very good, though. Isn\'t he?', 'caught'),
      ]),
      Statement('Nobody sent me. I came for love.', clue: 'cash_envelope', bonus: true, mood: 'sad', press: [Line(n, 'Just love?', 'smug'), Line(dk, 'And parking. Do you validate?', 'talk')], caught: [
        Line(n, 'Love came in an envelope. In small bills.', 'smug'),
        Line(dk, 'Love is EXPENSIVE, child.', 'caught'),
      ]),
      Statement('I have carried her name in my heart for fifty-five years.', press: [Line(n, 'What\'s her middle name?', 'talk'), Line(dk, '...Pickle.', 'fake_smile')]),
    ], intro: [Line(dk, 'Ask me anything, child. I shall answer from the diaphragm.', 'smug')], outro: [
      Line(dk, 'It was under my dressing-room door. Cash, and a script. "Burst in. Weep. Say you are the husband."', 'caught'),
      Line(n, 'Who sent it?', 'talk'),
      Line(dk, 'It was typed. No name. The letter E jumps up, as if it\'s frightened.', 'neutral'),
      Line(dk, 'I used to play kings. Now I do two shows a week at a steakhouse. Nobody has clapped with both hands since spring.', 'sad'),
      Line(dk, 'But here is a strange thing. When I shouted "Rosie"... that wasn\'t in the script.', 'sad'),
    ]),
    ChoiceBeat('secret_duke', 'rooms/13_chapel', Line(dk, 'Must you tell them I was hired? I haven\'t had an audience this good in years.', 'sad'), [
      Option('keep', 'Break a leg, Duke.', [Line(dk, 'She said "break a leg". I may actually faint.', 'sad')]),
      Option('tell', 'The show\'s over.', [Line(dk, 'Every show is, child. That\'s why we do two on Saturdays.', 'sad')]),
    ]),
    SceneBeat('scenes/guest_photo', storm: true, [
      Line(n, 'Preston took a group photo at the funeral. For his followers.', 'neutral'),
      Line(n, 'Eleven people came. I count twelve.', 'talk'),
      Line(null, 'The twelfth one is very small. She has a veil, a pickle, and a great deal of hair.', 'neutral', 'sting'),
      Line(n, 'No. No, no, no. Biscuit... did you SEE her?', 'shocked'),
      Line(null, 'Biscuit looks away. Biscuit has been paid in ham.', 'biscuit'),
    ]),
  ]),
  Chapter(5, 'Something Buried', 'The garden has a ghost. The ghost has sneakers.', cover: 'scenes/ch4_1_ghost', mascot: 'fx/ghost', [
    SceneBeat('scenes/ch4_1_ghost', tune: 'tense', [
      Line(n, 'Aunt Rose? ...Is that you?', 'shocked', 'sting'),
      Line(n, 'Biscuit? Tell me you see that too.', 'shocked'),
      Line(null, 'Biscuit sees it. Biscuit has seen its shoes.'),
    ], storm: true),
    SearchBeat('08_garden'),
    SearchBeat('07_greenhouse'),
    SceneBeat('scenes/ch4_2_preston', [
      Line(ps, 'Don\'t film this! I film things! That\'s MY thing!', 'shocked'),
      Line(n, 'Hello, ghost.', 'smug'),
    ]),
    QuestionBeat('q_preston', ps, '08_garden', [
      Statement('Two million people saw that ghost, bro. That\'s science.', press: [Line(n, 'That\'s not what science is.', 'neutral'), Line(ps, 'The comments disagree.', 'smug')]),
      Statement('I didn\'t touch anything. It just appeared.', clue: 'ghost_projector', mood: 'fake_smile', press: [Line(n, 'Out of thin air?', 'talk'), Line(ps, 'Thin, spooky air. Sponsored air.', 'smug')], caught: [
        Line(n, 'Your ghost is a bed sheet. It still has the tag.', 'smug'),
        Line(ps, 'Okay it\'s FAKE, but the ENGAGEMENT is real!', 'caught'),
      ]),
      Statement('Aunt Rose said my content was "loud". She got me.', press: [Line(n, 'I don\'t think that was a compliment.', 'talk'), Line(ps, 'She watched every video. Every one. She was my first subscriber.', 'sad')]),
      Statement('My phone died at 9:40. Like, spiritually.', clue: 'broken_phone', bonus: true, press: [Line(n, 'Spiritually?', 'talk'), Line(ps, 'It hit the stairs. Then it saw the light.', 'sad')], caught: [
        Line(n, 'It was still recording. For twenty minutes.', 'smug'),
        Line(ps, 'Wait. There\'s DARK FOOTAGE? That\'s my whole brand!', 'shocked'),
      ]),
    ], intro: [Line(ps, 'What\'s up, it\'s ya boy, being interrogated.', 'talk')], outro: [
      Line(n, 'Play me what your phone heard in the dark.', 'neutral'),
      Line(ps, 'Footsteps. Going UP the stairs. And some guy humming the pickle jingle.', 'neutral'),
      Line(n, 'Everybody in this house hums the pickle jingle.', 'sad'),
      Line(ps, 'Yeah, but this dude\'s last note goes UP. "Hm-hm-HMM?" It hurts, bro. Like, in my teeth.', 'shocked'),
    ]),
    ChoiceBeat('secret_preston', 'rooms/08_garden', Line(ps, 'If my followers find out I\'m fake, I\'m just... a guy. In a sheet.', 'sad'), [
      Option('keep', 'What ghost? I didn\'t see a ghost.', [Line(ps, 'That\'s the nicest thing anyone\'s ever not posted about me.', 'sad')]),
      Option('tell', 'Try being just a guy. It\'s not so bad.', [Line(ps, 'With no ring light?! I\'m not READY!', 'shocked')]),
    ]),
    SceneBeat('rooms/07_greenhouse', [
      Line(g, 'Foxglove, my dear. Lovely flower. Terrible tea.', 'sad'),
      Line(g, 'I\'d hate to point a finger at the gardener. So I\'ll use my whole hand.', 'fake_smile'),
      Line(n, 'Bea? Why would Bea hurt Rose?', 'talk'),
      Line(g, 'Ask her what she buries at night.', 'smug'),
    ], storm: true),
    SceneBeat('scenes/ch4_3_digging', [
      Line(n, 'Bit late for gardening.', 'talk'),
      Line(b, 'Bit late for talking.', 'angry'),
    ]),
    QuestionBeat('q_bea', b, '07_greenhouse', [
      Statement('I dig. It\'s in the job title.', press: [Line(n, 'Your job title is "gardener".', 'talk'), Line(b, 'That\'s a digger with better hats.', 'neutral')]),
      Statement('That hole\'s for a rose bush.', clue: 'tunnel_map', mood: 'neutral', press: [Line(n, 'It\'s nine feet deep.', 'smug'), Line(b, 'Big rose bush.', 'neutral')], caught: [
        Line(n, 'Rose bushes don\'t need a tunnel to the wine cellar.', 'smug'),
        Line(b, '...No comment.', 'caught'),
      ]),
      Statement('I lock the foxglove up. Somebody broke that lock.', press: [Line(n, 'Who has been in here?', 'talk'), Line(b, 'Somebody who stepped on my tulips. In very shiny shoes.', 'angry')]),
      Statement('I got no reason to care about that family.', press: [Line(n, 'Then why do you look sad?', 'talk'), Line(b, 'Pollen.', 'sad')]),
    ], intro: [Line(b, 'You got two minutes. Then the shovel comes back out.', 'neutral')], outro: [
      Line(b, 'I grew up in eleven foster homes. Rose hired me without asking for a single paper. She just looked at me a long time.', 'sad'),
      Line(b, 'I would never hurt her. I\'m the one who got her OUT.', 'angry'),
      Line(n, 'Out? Out of WHAT?', 'shocked'),
      Line(b, 'Ask me again tomorrow. She gets cranky when I ruin a surprise.', 'smug'),
    ]),
    SceneBeat('scenes/ch4_4_tunnel', [
      Line(n, '"She GETS cranky." Not got. GETS.', 'shocked'),
      Line(n, 'There\'s a light down there. And it smells like... pickles.', 'neutral'),
    ]),
  ]),
  Chapter(6, 'The Pony Ball', 'Two hundred masks. One of them wants you dead.', cover: 'scenes/pony_balcony', mascot: 'anim/couple_waltz', [
    SceneBeat('rooms/07_greenhouse', [
      Line(n, 'The tunnel caved in the second I touched the ladder.', 'sad'),
      Line(b, 'Rain.', 'neutral'),
      Line(n, 'You\'re holding a shovel, Bea.', 'smug'),
      Line(b, 'It\'s for the rain.', 'neutral'),
      Line(g, 'Cheer up, my dear! Tonight is my charity ball. For the ponies! Everyone wears the same mask. It\'s adorable.', 'fake_smile'),
      Line(n, 'The SAME mask? How do you tell people apart?', 'talk'),
      Line(g, 'You don\'t.', 'smug'),
    ]),
    SceneBeat('scenes/ball', tune: 'ball', [
      Line(null, 'Every family has skeletons in the closet. This one has horses in the ballroom.'),
      Line(ps, 'Two hundred horse heads and an open bar. I\'ve never been this happy OR this scared.', 'shocked'),
      Line(dk, 'They gave me a pony. I shall play it as a stallion.', 'smug'),
      Line(null, 'Someone waltzes past you. Close enough to whisper. It doesn\'t whisper.'),
      Line(po, 'Hm-hm-HMM?', 'talk'),
      Line(n, 'That hum. The one from the phone! Which one of you was that?!', 'shocked'),
      Line(null, 'Two hundred painted smiles turn to look at you.', 'neutral', 'sting'),
    ]),
    SceneBeat('scenes/chandelier', tune: 'chase', [
      Line(null, 'The lights go out. Again.', 'neutral', 'heart'),
      Line(null, 'SNAP.', 'neutral', 'stamp'),
      Line(n, 'Biscuit, let go of my coat! What are you DOING?', 'shocked', 'bark'),
      Line(null, 'Four hundred pounds of crystal land exactly where you were standing.', 'neutral', 'crash'),
      Line(n, '...You pulled me out. You get ham forever.', 'sad'),
    ]),
    SceneBeat('scenes/pony_balcony', tune: 'tense', [
      Line(s, 'Everybody calm down! Chandeliers fall! It\'s what they do!', 'shocked'),
      Line(n, 'That rope didn\'t break, Sheriff. It was CUT.', 'angry'),
      Line(null, 'Up on the balcony, one pony isn\'t running. It raises a black glove. And waves.', 'neutral', 'sting'),
      Line(n, 'First Aunt Rose. Now me.', 'shocked'),
    ]),
    SearchBeat('15_ballroom'),
    QuestionBeat('q_vivian2', v, '15_ballroom', [
      Statement('I danced all night, darling. With my husband.', press: [Line(n, 'They all had pony heads. How do you know it was him?', 'talk'), Line(v, 'He stepped on me. Lovingly.', 'smug')]),
      Statement('I never went near that rope.', clue: 'opera_glove', mood: 'smug', press: [Line(n, 'Not even to look?', 'talk'), Line(v, 'I don\'t look at ropes. Ropes look at me.', 'smug')], caught: [
        Line(n, 'Then why is your glove full of chandelier?', 'smug'),
        Line(v, 'Perhaps it was cold.', 'fake_smile'),
        Line(n, 'There are eleven crystals in here, Vivian.', 'neutral'),
        Line(v, '...Twelve. One is in my shoe.', 'caught'),
      ]),
      Statement('I thought the evening was a triumph.', press: [Line(n, 'The ceiling fell down.', 'shocked'), Line(v, 'And people will TALK about it.', 'smug')]),
      Statement('I would never hurt you. I would simply not invite you.', press: [Line(n, 'That\'s almost sweet.', 'sad'), Line(v, 'Don\'t spread it around.', 'angry')]),
    ], intro: [Line(v, 'I nearly died in LAST season\'s gloves. Be quick.', 'angry')], outro: [
      Line(v, 'Yes, I was stealing crystals! Chet owes money to a man named Knuckles. I was saving my husband, one earring at a time.', 'caught'),
      Line(n, 'You know about the cards?', 'shocked'),
      Line(v, 'Since the honeymoon. We honeymooned at a racetrack.', 'sad'),
      Line(n, 'You were up there. You saw who cut the rope.', 'talk'),
      Line(v, 'I saw a pony with garden shears. Out of breath. Whoever it is, darling, they do not do stairs.', 'shocked'),
      Line(v, 'And it was humming that dreadful jingle. It went up. To the clock tower.', 'neutral'),
    ]),
    SceneBeat('rooms/15_ballroom', storm: true, [
      Line(n, 'Pemberton, how many steps to the top of the clock tower?', 'talk'),
      Line(p, 'Four hundred, Miss. Madam takes them at a run.', 'neutral'),
      Line(n, 'TAKES them?', 'shocked'),
      Line(p, 'Took. Forgive me. My grammar is grieving.', 'caught'),
    ]),
    SearchBeat('16_clock_tower'),
    SceneBeat('scenes/clock_fall', tune: 'chase', storm: true, [
      Line(n, 'Lemon drops. Who brings SNACKS to a...', 'neutral'),
      Line(po, 'Hm-hm-HMM?', 'neutral'),
      Line(null, 'A glove. A push. And then there is no floor.', 'neutral', 'crash'),
      Line(n, 'HELP! SOMEBODY! ANYBODY!', 'shocked'),
      Line(null, 'Below you: nothing. Above you: a painted smile, watching your fingers slip.', 'neutral', 'heart'),
      Line(null, 'One finger. Then another.', 'neutral', 'heart'),
    ]),
    SceneBeat('scenes/clock_hand', storm: true, [
      Line(null, 'Then a hand closes around your wrist.', 'neutral', 'sting'),
      Line(null, 'A small hand. Old. Very strong. It smells like dill.'),
      Line(n, 'Who... who ARE you?', 'sad'),
      Line(null, 'By the time you wipe the rain from your eyes, there is nobody there.'),
      Line(null, 'Only a wet footprint. Size four.', 'neutral', 'bell'),
    ]),
  ]),
  Chapter(7, 'The Second Will', 'Behind every great fortune is a man with a pen.', cover: 'scenes/ch5_3_chase', mascot: 'anim/grubb_act', [
    SceneBeat('scenes/ch5_1_safe', tune: 'warm', [
      Line(null, 'Rich people hide their secrets behind a painting. Rose hid hers behind a painting of a pickle.'),
      Line(n, 'The combination was 1-2-3-4. Oh, Aunt Rose.', 'fake_smile'),
      Line(null, 'Under one emergency pickle: papers. And a stack of old envelopes, all marked RETURN TO SENDER.'),
      Line(n, 'My birthday money. She kept every one I sent back.', 'sad'),
    ]),
    SearchBeat('09_study'),
    SearchBeat('10_wine_cellar'),
    SceneBeat('scenes/ch5_2_butler', [
      Line(n, 'Midnight snack, Pemberton?', 'smug'),
      Line(p, 'I am... walking my sandwich, Miss.', 'caught'),
    ]),
    QuestionBeat('q_pemberton', p, '10_wine_cellar', [
      Statement('I have served this house for forty-one years.', press: [Line(n, 'Ever take a day off?', 'talk'), Line(p, 'Once. It rained. I blame myself.', 'sad')]),
      Statement('The cellar contains wine, Miss. And regret.', press: [Line(n, 'More wine or more regret?', 'talk'), Line(p, 'It was a good year for both.', 'neutral')]),
      Statement('No one eats down there.', clue: 'food_tray', also: ['white_butler_glove'], mood: 'smug', press: [Line(n, 'Not even a snack?', 'talk'), Line(p, 'The rats dine out, Miss.', 'smug')], caught: [
        Line(n, 'Lipstick on the cup. Two bites of pickle sandwich. Still fresh.', 'smug'),
        Line(p, 'I have... a complicated personal life.', 'caught'),
        Line(n, 'Pemberton.', 'neutral'),
      ]),
      Statement('Madam is at peace.', press: [Line(n, 'You saw her?', 'talk'), Line(p, 'I carried her myself. She was surprisingly... opinionated.', 'fake_smile')]),
    ], intro: [Line(p, 'You have questions. I have silver to polish. Let us both suffer.', 'neutral')], outro: [
      Line(p, 'In forty-one years I have told one lie, Miss. It has given me a rash.', 'sad'),
      Line(p, 'I gave my word. I cannot tell you to look behind the broken bricks.', 'sad'),
      Line(n, 'You just did.', 'smug'),
      Line(p, 'Did I? How careless. Good night, Miss.', 'fake_smile'),
    ]),
    SceneBeat('rooms/09_study', [
      Line(n, 'This typewriter. The E jumps. Somebody wrote Duke\'s script right here, in Rose\'s own study.', 'shocked'),
      Line(null, 'Then, the ledger. Page after page, the same line: "Home for Retired Ponies."'),
      Line(n, 'I called them. There is no home. There are no ponies.', 'angry'),
      Line(n, 'There\'s just a bank account. And the only name on it is...', 'shocked'),
      Line(null, 'Hm-hm-HMM? Someone is coming down the hall.'),
    ], storm: true),
    QuestionBeat('q_grubb', g, '09_study', [
      Statement('I am devastated, my dear. Devastated, and billing hourly.', press: [Line(n, 'How much so far?', 'talk'), Line(g, 'This question was forty dollars.', 'smug')]),
      Statement('There is only one will. I drafted it myself.', clue: 'second_will', mood: 'smug', press: [Line(n, 'You\'re sure?', 'talk'), Line(g, 'I would stake my reputation on it. Such as it is.', 'fake_smile')], caught: [
        Line(n, 'Then what\'s this one? It fires you on page one.', 'smug'),
        Line(g, 'A draft! A joke! She had a sick sense of humor!', 'caught'),
      ]),
      Statement('Every penny I moved went to the ponies.', clue: 'ledger', also: ['cheque'], mood: 'sad', press: [Line(n, 'Name one pony.', 'smug'), Line(g, '...Kevin.', 'fake_smile')], caught: [
        Line(n, 'Two million dollars. Zero ponies.', 'angry'),
        Line(g, 'There was ONE pony! He passed! Kevin was very private!', 'caught'),
      ]),
      Statement('I was in the dining room when the lights went out.', press: [Line(n, 'Next to who?', 'talk'), Line(g, 'It was dark, my dear. We were all next to someone.', 'smug')]),
    ], intro: [Line(g, 'Nell! Still up? You work too hard. You should quit.', 'fake_smile')], outro: [
      Line(g, 'Theft is not murder, my dear. You can\'t prove a thing about that tea.', 'angry'),
      Line(g, 'And who would believe you? That\'s a lovely spoon in your coat. Silver. Engraved. I wonder where you GOT it.', 'smug'),
      Line(n, '...', 'caught'),
    ]),
    SceneBeat('scenes/ch5_3_chase', tune: 'chase', [
      Line(n, 'STOP! Grubb! Those papers are evidence!', 'angry'),
      Line(g, 'They\'re CONFETTI now, my dear!', 'smug'),
    ]),
    SceneBeat('scenes/ham', tune: 'chase', [
      Line(null, 'Mr. Grubb has a head start, a back door, and the evidence.'),
      Line(d, 'And I have a HAM!', 'angry'),
      Line(null, 'BONK.', 'neutral', 'crash'),
      Line(d, 'Twenty-two pounds. Bone in.', 'smug'),
      Line(s, 'Nice swing. I\'ll lock him in the pantry. One door. One padlock. I keep the key in my donut box.', 'smug'),
      Line(n, 'So it\'s over. ...It\'s over, right?', 'fake_smile'),
      Line(null, 'In the cellar wall, one loose brick is glowing.'),
    ]),
    SceneBeat('scenes/ch5_4_bricks', [
      Line(n, 'Just one more brick...', 'neutral'),
      Line(null, 'An eye looks back. Behind very red glasses.'),
      Line(r, 'You took your sweet time.', 'smug'),
    ]),
  ]),
  Chapter(8, 'The Victim Would Like a Word', 'She\'s dead. She\'s furious. She has notes.', cover: 'scenes/ch6_1_hideout', mascot: 'anim/rose_act', [
    SceneBeat('scenes/ch6_1_hideout', tune: 'warm', [
      Line(null, 'A small correction. I said this was the story of a murder. I lied. It\'s that kind of house.'),
      Line(r, 'Sit down. You\'re blocking Vivian\'s screen, and she\'s about to cry.', 'neutral'),
      Line(n, 'You\'re ALIVE?!', 'shocked'),
      Line(r, 'At my age, honey, that\'s always the question.', 'smug'),
      Line(r, 'Somebody was poisoning my tea. So I died first. It\'s the only way to get honest people in this family.', 'neutral'),
      Line(n, 'Why didn\'t you call the police?', 'talk'),
      Line(r, 'The police was asleep in my driveway.', 'neutral'),
      Line(n, 'But why ME?', 'sad'),
      Line(r, 'I sent money to this whole family for thirty years. One person ever sent it back. "I\'m fine," you wrote. Worst lie I ever read.', 'sad'),
    ]),
    SceneBeat('rooms/12_secret_room', [
      Line(r, 'Who\'s the tall one on screen four? The one crying into my good curtains.', 'talk'),
      Line(n, 'That\'s Duke. He says he\'s your husband.', 'smug'),
      Line(r, 'Ha! I have never been married in my...', 'smug'),
      Line(r, '...Reno.', 'shocked', 'sting'),
      Line(n, 'What about Reno?', 'talk'),
      Line(r, 'Nothing. Eat your pickle.', 'caught'),
    ]),
    SearchBeat('11_attic'),
    SceneBeat('scenes/ch6_2_bea', tune: 'warm', [
      Line(r, 'Two halves of one photo. My daughter ran away with that baby thirty-five years ago. I was too proud to go after her.', 'sad'),
      Line(r, 'I looked for you my whole life. And then you walked in and insulted my begonias.', 'sad'),
      Line(b, 'You overwater them.', 'sad'),
      Line(r, 'I was scared to tell you. I thought you\'d leave. So I just... kept buying plants.', 'sad'),
      Line(b, 'I hate begonias. I stayed for you.', 'sad'),
      Line(null, 'Nobody lies for a whole minute. It is a house record.'),
    ]),
    SearchBeat('12_secret_room'),
    QuestionBeat('q_rose', r, '12_secret_room', [
      Statement('I faked my death for one reason. Science.', press: [Line(n, 'Science?', 'smug'), Line(r, 'Fine. Gossip. Gossip is a science.', 'smug')]),
      Statement('I haven\'t left this room since the party.', clue: 'pickle_brooch', also: ['black_veil'], mood: 'fake_smile', press: [Line(n, 'Not even once?', 'talk'), Line(r, 'I\'m eighty. I get tired CHEWING.', 'sad')], caught: [
        Line(n, 'There\'s clock oil on your brooch.', 'smug'),
        Line(r, 'I have a very mechanical wardrobe.', 'fake_smile'),
        Line(n, 'Four hundred steps, Aunt Rose.', 'sad'),
        Line(r, 'Four hundred and six. Somebody should sue.', 'caught'),
      ]),
      Statement('This hair is one hundred percent mine.', clue: 'wig', bonus: true, mood: 'smug', press: [Line(n, 'It\'s leaning.', 'neutral'), Line(r, 'It\'s LISTENING.', 'angry')], caught: [
        Line(n, 'Then who\'s that on the stand?', 'smug'),
        Line(r, 'That\'s Barbara. Be polite.', 'caught'),
      ]),
      Statement('I always knew you\'d find me.', press: [Line(n, 'You did?', 'sad'), Line(r, 'No. But I packed two sandwiches every night. Just in case.', 'sad')]),
    ], intro: [Line(r, 'You\'re going to question ME? I\'m the VICTIM.', 'angry')], outro: [
      Line(r, 'I saw you on screen six. Hanging off my clock.', 'sad'),
      Line(r, 'I lost a daughter by sitting in this house being proud. I wasn\'t going to sit here with popcorn and lose you too.', 'sad'),
      Line(n, 'You could have died!', 'sad'),
      Line(r, 'I was already dead, honey. It\'s very freeing.', 'smug'),
    ]),
    SceneBeat('rooms/12_secret_room', [
      Line(n, 'The tape is too dark. It shows a man, but no face. We only have the sound.', 'sad'),
      Line(r, 'Then tomorrow, we play them the sound. Every last one of them.', 'neutral'),
      Line(n, 'Grubb\'s already locked up. It\'s over.', 'fake_smile'),
      Line(r, 'Honey, it\'s not over until I make an entrance.', 'smug'),
    ]),
    SceneBeat('scenes/dognap', tune: 'chase', [
      Line(null, 'Screen nine: the pantry. The padlock is on. Nobody has gone in or out.'),
      Line(n, 'See? Safe and sound. For once, everything is...', 'fake_smile'),
      Line(null, 'Screen one flickers.', 'neutral', 'sting'),
      Line(po, 'Hm-hm-HMM?', 'smug'),
      Line(n, 'If Grubb is in the pantry... who is THAT?', 'shocked'),
      Line(r, 'Never mind who! Look what it\'s HOLDING!', 'shocked'),
      Line(n, 'BISCUIT!', 'shocked', 'bark'),
    ]),
  ]),
  Chapter(9, 'In a Pickle', 'They took the dog. That was a mistake.', cover: 'scenes/vat', mascot: 'anim/pony_sneak', [
    SceneBeat('scenes/ransom', tune: 'chapel', giveClue: 'ransom_note', [
      Line(null, 'One empty bed. One typed note. The E jumps.'),
      Line(n, '"Bring the tape to the old pickle factory. Midnight. Come alone. Or the dog goes where there are no snacks."', 'sad'),
      Line(n, 'He\'s scared of the dark. He sleeps on my foot.', 'sad'),
      Line(n, 'Okay. NOW I\'m mad.', 'angry', 'stamp'),
    ]),
    SceneBeat('rooms/04_kitchen', tune: 'tense', [
      Line(d, 'They took the DOG? I\'ll get the ham.', 'angry'),
      Line(c, 'I\'ll get the car!', 'angry'),
      Line(v, 'I\'ll get my gloves. ...My GLOVE.', 'angry'),
      Line(n, 'The note says to come alone.', 'sad'),
      Line(d, 'Honey, nobody in this family has ever followed an instruction.', 'smug'),
      Line(b, 'He never barked. Somebody put him to sleep first.', 'neutral'),
      Line(m, 'Why is everyone looking at me?', 'caught'),
    ]),
    QuestionBeat('q_marsh2', m, '04_kitchen', [
      Statement('My sleeping pills are for large animals. And Chet.', press: [Line(n, 'CHET?', 'shocked'), Line(m, 'He asked nicely. He\'s the size of a calf.', 'smug')]),
      Statement('I keep them safely locked away.', clue: 'medicine_bottle', bonus: true, mood: 'fake_smile', press: [Line(n, 'Locked with what?', 'talk'), Line(m, 'A sticker. It says "Please".', 'smug')], caught: [
        Line(n, 'I found your bottle lying around in Rose\'s bedroom.', 'smug'),
        Line(m, 'Then the sticker has failed.', 'caught'),
      ]),
      Statement('Nobody in this house ever offered me a dime.', clue: 'cheque', mood: 'smug', press: [Line(n, 'Nobody?', 'talk'), Line(m, 'I would remember a dime.', 'fake_smile')], caught: [
        Line(n, 'It\'s not a dime. It\'s five thousand dollars. With your name on it.', 'smug'),
        Line(m, 'I tore that up!', 'shocked'),
        Line(n, 'I know. I have both halves.', 'smug'),
      ]),
      Statement('I would never let anyone hurt Biscuit.', press: [Line(n, 'I believe you.', 'sad'), Line(m, 'He\'s the only one who calls me Doctor with his eyes.', 'sad')]),
    ], intro: [Line(m, 'I LOVE that dog! I\'ve done his teeth! Twice!', 'sad')], outro: [
      Line(m, 'It came a week BEFORE the party. A check, and a death certificate. "Natural causes." Rose\'s name was already on it.', 'sad'),
      Line(n, 'He had the paperwork ready while she was still ALIVE?', 'shocked'),
      Line(m, 'I tore it up. I should have told someone. I was afraid he\'d tell the whole town about the cows.', 'sad'),
      Line(n, 'Who gave it to you, Doctor?', 'angry'),
      Line(m, 'Mr. Grubb.', 'neutral', 'sting'),
      Line(n, 'But Grubb is locked in the pantry.', 'shocked'),
      Line(m, 'Then who has the DOG?', 'shocked'),
    ]),
    SceneBeat('rooms/17_pickle_factory', tune: 'tense', storm: true, [
      Line(n, 'The old Hargrove factory. Closed since the Great Relish Fire.', 'neutral'),
      Line(null, 'Somewhere in the dark: a small, sleepy snore.'),
      Line(n, 'Hold on, buddy. I\'m coming.', 'angry'),
    ]),
    SearchBeat('17_pickle_factory'),
    SceneBeat('scenes/vat', tune: 'chase', [
      Line(po, 'Hm-hm-HMM?', 'neutral'),
      Line(n, 'You\'ve got your tape! Let him go!', 'angry'),
      Line(null, 'The Pony holds the tape over the brine. And drops it.', 'neutral', 'splash'),
      Line(n, 'That was the only proof!', 'shocked'),
      Line(null, 'The Pony pulls the lever.', 'neutral', 'stamp'),
      Line(n, 'I do NOT want to die CRUNCHY!', 'shocked'),
      Line(null, 'Ten feet. Eight. Six.', 'neutral', 'heart'),
    ]),
    SceneBeat('scenes/crash', tune: 'chase', [
      Line(c, 'FOOOORE!', 'angry', 'crash'),
      Line(c, 'Did you SEE that? I finally hit something on PURPOSE!', 'smug'),
      Line(v, 'Nobody pickles a Hargrove! Nobody!', 'angry'),
      Line(d, 'WHERE\'S THE HORSE? I BROUGHT THE BIG HAM!', 'angry'),
      Line(null, 'The Pony looks at the ham. The Pony remembers something about hams. The Pony runs.'),
    ]),
    SceneBeat('scenes/reunion', tune: 'warm', [
      Line(n, 'You\'re okay. You\'re okay. You smell TERRIBLE.', 'sad'),
      Line(null, 'Biscuit licks your entire face. Then he checks your pockets for ham.', 'biscuit'),
      Line(c, 'I\'m not crying. It\'s the vinegar.', 'sad'),
      Line(ps, 'But the tape, bro. It\'s SOUP.', 'sad'),
      Line(n, 'That was Chet\'s golf lesson. The real tape is in my sock.', 'smug'),
      Line(c, 'My LESSON?!', 'shocked'),
    ]),
    SceneBeat('scenes/pantry', tune: 'tense', [
      Line(null, 'Home. 1:15 in the morning. Nobody has touched the padlock.'),
      Line(s, 'Told you. I watched that door all night. With my eyes closed, but still.', 'smug'),
      Line(g, 'Good evening, my dear. You smell of vinegar. Is something the matter?', 'fake_smile'),
      Line(n, 'You\'ve been in here this whole time?', 'shocked'),
      Line(g, 'Ask the padlock. I hear it\'s very honest. Lemon drop?', 'smug'),
      Line(n, '...Then who is the Pony?', 'caught', 'sting'),
    ]),
  ]),
  Chapter(10, 'Everyone Lied', 'Ten liars. One library. No more ponies.', cover: 'scenes/ch6_3_gathering', [
    SceneBeat('rooms/04_kitchen', [
      Line(n, 'One door. One padlock. It hums like Grubb, but it can\'t BE Grubb.', 'sad'),
      Line(p, 'One door that you can SEE, Miss.', 'neutral'),
      Line(n, 'Pemberton!', 'shocked'),
      Line(p, 'I said nothing. I merely leaned on the wall. It happens to open.', 'fake_smile'),
    ]),
    SearchBeat('18_servants_passage'),
    SceneBeat('rooms/18_servants_passage', tune: 'tense', [
      Line(n, 'A dumbwaiter. It runs from the pantry to the laundry room. And the walls are covered in butter.', 'talk'),
      Line(n, 'He greased himself up and took the ELEVATOR.', 'shocked', 'sting'),
      Line(d, 'THAT\'S where my butter went?!', 'angry'),
      Line(n, 'And this old photo. Reno. A tiny bride with enormous hair. And the groom is...', 'neutral'),
      Line(n, 'Oh no. Oh, he doesn\'t even KNOW.', 'shocked'),
    ]),
    SceneBeat('rooms/12_secret_room', [
      Line(r, 'You\'ve got him. Call them all to the library.', 'smug'),
      Line(n, 'And you?', 'talk'),
      Line(r, 'I\'ll make my entrance. I\'ve been practicing in the mirror.', 'smug'),
      Line(r, 'And Nell? He\'ll come for you first. Whatever you\'re hiding, he knows it.', 'neutral'),
      Line(null, 'She looks at your coat pocket. She doesn\'t say a word.'),
    ]),
    SceneBeat('scenes/ch6_3_gathering', tune: 'tense', [
      Line(null, 'Every liar in one room. Including the one telling you the story.'),
      Line(n, 'Nobody leaves. The Sheriff is parked in front of the gate again.', 'smug'),
      Line(v, 'Is this going to take long? I have a facial.', 'angry'),
      Line(d, 'I made snacks! ...I BOUGHT snacks!', 'talk'),
      Line(dk, 'Am I late? I was doing my tongue twisters.', 'smug'),
      Line(s, 'I let the lawyer out of the pantry. He said please.', 'neutral'),
      Line(n, 'Every one of you lied to me. But only one of you poisoned Aunt Rose. And dressed up as a horse about it.', 'angry'),
      Line(v, 'It was a PONY, darling.', 'smug'),
    ], storm: true),
    AccuseBeat(),
  ]),
  ...caseTwo,
];

/// Lines after the right person and the right proof.
const counterAttack = [
  Line(g, 'I was locked in a pantry! How could I be anywhere else?', 'smug'),
  Line(n, 'The dumbwaiter. You buttered yourself like a biscuit. You ARE the Pony.', 'angry', 'stamp'),
  Line(n, 'You left a mustard thread, a shoe buckle, and half a bag of lemon drops.', 'smug'),
  Line(d, 'He asked me for LEMON! TWICE!', 'shocked'),
  Line(g, 'Charming. Truly. But who is our little detective? A girl who lied to the police.', 'smug'),
];

/// Grubb repeats the exact answer the player gave on the first night.
String firstAnswer(String? id) => switch (id) {
      'excuse' => '"Late. My bus broke down." That\'s what you told the Sheriff.',
      'dodge' => '"Why, am I a suspect?" That\'s what you told the Sheriff. Such a good question.',
      _ => '"Around 10:15." That\'s what you told the Sheriff.',
    };

const ticketLine = Line(g, 'Your bus ticket. 9:12 p.m. You were here an HOUR early. Where were you when the lights went out, my dear?', 'angry');

const _defenders = {
  'vivian': Line(v, 'I believe her. She kept my secret. It\'s very annoying, having to respect someone.', 'smug'),
  'dolly': Line(d, 'I believe her! And I\'ll fight anyone who doesn\'t! With a HAM!', 'angry'),
  'marsh': Line(m, 'As her doctor... as her DOG\'S doctor... I believe her.', 'neutral'),
  'chet': Line(c, 'Kid\'s solid. She could\'ve sunk me, and she didn\'t. I\'d bet on her. ...Not money.', 'neutral'),
  'preston': Line(ps, 'She could\'ve gone viral with my secret. Zero posts. ZERO, bro. That\'s love.', 'sad'),
  'duke': Line(dk, 'I have shared a stage with liars all my life, child. She is not acting.', 'neutral'),
};

/// Nell confesses. The people whose secrets the player kept stand up for her.
List<Line> truthLines(Map<String, String> choices) {
  final kept = [for (final e in _defenders.entries) if (choices['secret_${e.key}'] == 'keep') e.value];
  return [
    const Line(n, 'He\'s right. I got here at nine-thirty. I was broke. I climbed in a window, and I stole a spoon.', 'sad'),
    const Line(n, 'And I saw a man at the fuse box. I said nothing, because then I\'d have to say where I was standing.', 'sad'),
    const Line(g, 'A thief AND a liar! Who in this room would believe her?', 'smug'),
    if (kept.isEmpty) ...const [
      Line(null, 'Nobody says a word. Then Biscuit walks across the room and sits down on your foot.', 'biscuit'),
      Line(n, 'Thanks, buddy.', 'sad'),
    ] else ...[
      const Line(null, 'Silence. Then a chair scrapes.'),
      ...kept,
      if (kept.length == _defenders.length) const Line(p, 'I also believe Miss Nell. Kindly note that I am raising my voice.', 'neutral'),
    ],
    const Line(n, 'The man wore a mustard bow tie. That\'s every man in this house. But he was HUMMING.', 'angry'),
    const Line(n, 'Somebody hum the pickle jingle. All of you.', 'neutral'),
    const Line(d, 'Hm-hm-hmm.', 'neutral'),
    const Line(c, 'Hm-hm-hmm.', 'neutral'),
    const Line(g, 'This is ridiculous. Hm-hm-HMM?', 'angry'),
    const Line(null, 'The last note goes up. The room goes quiet.'),
    const Line(g, 'Oh, fiddlesticks.', 'caught'),
  ];
}

const returnLines = [
  Line(r, 'Forty years, Silas. The last note goes DOWN.', 'smug'),
  Line(g, 'You\'re DEAD!', 'shocked'),
  Line(r, 'I got better. And you\'re fired. Sheriff, arrest this man. If you\'re awake.', 'angry'),
  Line(s, 'I\'m awake! I solved it!', 'shocked'),
  Line(n, 'Aunt Rose... about the spoon. I\'m sorry. Here.', 'sad'),
  Line(r, 'Turn it over, honey. Read the handle.', 'neutral'),
  Line(n, '"N.H."', 'neutral'),
  Line(r, 'Nell Hargrove. You were six. You ate a whole jar of pickles with it. I\'ve been keeping it for you.', 'sad'),
  Line(r, 'You broke into my house and stole your own spoon.', 'smug'),
  Line(n, 'I\'m not fine, Aunt Rose. I haven\'t been fine in a while.', 'sad'),
  Line(r, 'There it is. First true thing anybody\'s said in ten days. Come here.', 'sad'),
];

/// The hired husband turns out to be the real one.
const renoLines = [
  Line(dk, '...Rosie?', 'shocked'),
  Line(r, 'DUKE DEVEREAUX?!', 'shocked', 'crash'),
  Line(dk, 'I was hired to play your husband!', 'caught'),
  Line(n, 'About that. The chapel in Reno was real. You two have been married for fifty-five years.', 'smug'),
  Line(c, 'HA! Longest marriage in the family!', 'shocked'),
  Line(r, 'Fifty-five years, and you never CALLED?', 'angry'),
  Line(dk, 'I thought I dreamed you, Rosie. You were the only one who ever laughed in the right places.', 'sad'),
  Line(r, '...You still have the hair.', 'sad'),
  Line(dk, 'So do you.', 'smug'),
  Line(null, 'Nobody in the room mentions the wig.'),
];

const epilogue = [
  Line(null, 'Vivian sells fake pearls now. The sign says FAKE. She has never been richer.'),
  Line(null, 'Chet told her about the cards on a Friday. She already knew. He works at a mini golf course and is losing to the windmill.'),
  Line(null, 'Dr. Marsh opened an animal clinic. The sign says DOCTOR. He dusts it every morning.'),
  Line(null, 'Dolly took her 412 vacation days. She was back in two. The hotel ham was dry.'),
  Line(null, 'Preston\'s new show is about gardening. Bea hosts it. He is not allowed to speak. It has three million followers.'),
  Line(null, 'Sheriff Boone got a medal for bravery. He slept through the ceremony.'),
  Line(null, 'Duke moved in. He does two shows a week in the library. Rose heckles both.'),
  Line(null, 'Mr. Grubb joined the prison choir. They have asked him to stop.'),
  Line(n, 'So... do I still get the house?', 'fake_smile'),
  Line(r, 'When I die. For real this time. Don\'t rush me.', 'smug'),
  Line(null, 'And that is the whole truth. Well. Almost.'),
  Line(null, 'You may have wondered how I knew it all. Every room. Every secret. Every snack.'),
  Line(null, 'Nobody ever looks under the table.'),
  Line(null, 'Hello. I\'m the dog.', 'biscuit'),
  Line(null, 'Yes, I narrated my own kidnapping. I slept through most of it.'),
  Line(null, 'And yes, I saw Nell climb through that window. On the very first night, I looked RIGHT at you.'),
  Line(null, 'Everyone lied. I simply have the better voice.'),
  Line(null, 'CRUNCH.'),
];

/// The bow tie is a trap here: every man in the house owns one.
const accuseQuestions = [
  ('How was it done?', {'tea_tin', 'poison_vial', 'foxglove', 'teacup_rose'}),
  ('Why did he do it?', {'ledger', 'second_will'}),
  ('What puts him in the dark?', {'video_tape', 'broken_phone'}),
  ('How did he leave a locked pantry?', {'dumbwaiter_rope'}),
];

/// Two stars for each room and one for each clean interrogation.
final int totalStars = [
  for (final chapter in story)
    for (final beat in chapter.beats)
      switch (beat) { SearchBeat _ => 2, QuestionBeat _ => 1, _ => 0 },
].fold(0, (a, b) => a + b);
