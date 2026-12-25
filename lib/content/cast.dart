import '../core/models.dart';

const cast = <String, Person>{
  'nell': Person('nell', 'Nell', 'You. Unemployed. Suspicious.'),
  'rose': Person('rose', 'Aunt Rose', 'The deceased'),
  'vivian': Person('vivian', 'Vivian', 'The glamorous niece', wrong: ['Darling, that\'s a spoon.', 'How sweet. You brought me garbage.', 'I don\'t know what that is, and I resent it.']),
  'chet': Person('chet', 'Chet', 'Golf legend, retired by request', wrong: ['HA! Ha ha! ...What am I looking at?', 'Swing and a miss, sweetheart.', 'You want me to autograph that?']),
  'pemberton': Person('pemberton', 'Pemberton', 'The butler', wrong: ['Shall I throw that away for you, Miss?', 'Fascinating. In the sense that it is not.', 'I will pretend this did not happen.']),
  'marsh': Person('marsh', 'Dr. Marsh', 'Definitely a doctor', wrong: ['Medically speaking... no.', 'Have you been getting enough water?', 'That is a classic symptom of being wrong.']),
  'dolly': Person('dolly', 'Dolly', 'The cook', wrong: ['Honey, put that down and eat something.', 'What\'s that got to do with the price of ham?', 'You look thin. And wrong.']),
  'preston': Person('preston', 'Preston', 'Ghost hunter, 2M followers', wrong: ['Bro. That\'s not even spooky.', 'Zero views. That\'s what that gets.', 'I\'m gonna edit this part out for you.']),
  'bea': Person('bea', 'Bea', 'The gardener', wrong: ['Nope.', 'You done?', 'I\'ve met smarter turnips.']),
  'grubb': Person('grubb', 'Mr. Grubb', 'The family lawyer', wrong: ['Objection, my dear. On grounds of pity.', 'That will be ninety dollars.', 'Charming. Irrelevant, but charming.']),
  'boone': Person('boone', 'Sheriff Boone', 'The law, technically', wrong: ['I\'m gonna write that down as "no".', 'That evidence? Or lunch?', 'Case closed. Oh, you\'re still going.']),
  'duke': Person('duke', 'Duke', 'The husband. Allegedly.', wrong: ['Bravo. What is it?', 'I don\'t know that prop, child.', 'Try it again. With feeling.']),
  'violet': Person('violet', 'Violet', 'The twin nobody mentioned', wrong: ['That\'s nice, lampshade. Put it back.', 'I\'ve wrestled sharks with better questions.', 'Is that evidence, or did the dog bring it?']),
  'captain': Person('captain', 'Captain Cross', 'Tall, tan, trustworthy', wrong: ['Charming. But no.', 'I\'d frame that. As a mistake.', 'You\'re cute when you\'re wrong.']),
  'pony': Person('pony', 'The Pony', 'Nobody knows'),
};

const suspects = ['vivian', 'chet', 'preston', 'dolly', 'duke', 'marsh', 'bea', 'boone', 'pemberton', 'grubb'];
