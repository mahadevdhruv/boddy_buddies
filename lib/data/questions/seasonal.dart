import '../models.dart';
import '../seasons.dart';
import 'helpers.dart';

/// Seven questions for each season, written for the seasonal quiz.
///
/// The quiz is a little extra, not a subject: it gives bonus stars only, so a
/// child can enjoy the season without it changing any subject's score. Each
/// season has its own seven, so the quiz changes by itself as the year turns.
///
/// Everything is tap only and the answers stay close enough to make the child
/// think. No question ever mentions a religious belief; festivals are named as
/// things people share, not as things anyone must do.

List<Question> seasonalQuestions(Season season) => switch (season) {
  Season.spring => _spring,
  Season.summer => _summer,
  Season.monsoon => _monsoon,
  Season.autumn => _autumn,
  Season.winter => _winter,
};

final List<Question> _spring = [
  q('In spring, what do the trees grow?', 'New leaves', [
    'Snow',
    'Ice',
    'Dry twigs',
  ], topic: 'Spring'),
  q('Which flower often opens in spring?', 'A rose', [
    'A snowflake',
    'An icicle',
    'A dry leaf',
  ], topic: 'Spring'),
  q('What do bees visit in spring?', 'Flowers', [
    'Snowmen',
    'Caves',
    'Dry stones',
  ], topic: 'Spring'),
  qi(
    'Which one is a butterfly?',
    ('🦋', 'Butterfly'),
    [('❄️', 'Snowflake'), ('🍂', 'Dry leaf'), ('🧊', 'Ice cube')],
    topic: 'Spring',
  ),
  q('What do birds build in spring?', 'Nests', [
    'Snowballs',
    'Ice houses',
    'Sand castles',
  ], topic: 'Spring'),
  q('What is spring weather often like?', 'Mild and breezy', [
    'Freezing and dark',
    'Always stormy',
    'Always snowy',
  ], topic: 'Spring'),
  q('What do seeds need to start growing?', 'Water and warmth', [
    'Ice and salt',
    'Only darkness',
    'Only wind',
  ], topic: 'Spring'),
];

final List<Question> _summer = [
  q('In summer, what is the weather often like?', 'Hot and sunny', [
    'Cold and snowy',
    'Foggy and freezing',
    'Icy and dark',
  ], topic: 'Summer'),
  q('What should you drink a lot of in summer?', 'Water', [
    'Ice cubes only',
    'Hot soup',
    'Salt',
  ], topic: 'Summer'),
  q('When is the sun hottest in summer?', 'Around midday', [
    'At midnight',
    'Before sunrise',
    'At bedtime',
  ], topic: 'Summer'),
  qi(
    'Which one is a sun hat?',
    ('👒', 'Sun hat'),
    [('🧣', 'Scarf'), ('🧤', 'Gloves'), ('🥾', 'Boots')],
    topic: 'Summer',
  ),
  q('What do we use to stay cool in summer?', 'A fan', [
    'A blanket',
    'A heater',
    'A scarf',
  ], topic: 'Summer'),
  q('Which fruit is full of water in summer?', 'Watermelon', [
    'A turnip',
    'A potato',
    'An onion',
  ], topic: 'Summer'),
  q('Why do we wear light clothes in summer?', 'They keep us cool', [
    'They keep us warm',
    'They soak up rain',
    'They glow in the dark',
  ], topic: 'Summer'),
];

final List<Question> _monsoon = [
  q('What falls from the clouds in the monsoon?', 'Rain', [
    'Sand',
    'Snow',
    'Leaves',
  ], topic: 'Monsoon'),
  q('What do we carry to stay dry in the rain?', 'An umbrella', [
    'A fan',
    'A paper hat',
    'A spoon',
  ], topic: 'Monsoon'),
  q('What do frogs do in the monsoon?', 'Croak loudly', [
    'Sleep in snow',
    'Fly south',
    'Build nests in the sun',
  ], topic: 'Monsoon'),
  qi(
    'Which one is an umbrella?',
    ('☂️', 'Umbrella'),
    [('🌵', 'Cactus'), ('🔥', 'Fire'), ('🧊', 'Ice cube')],
    topic: 'Monsoon',
  ),
  q('What should you wear on your feet in the rain?', 'Waterproof boots', [
    'Cloth sandals',
    'Socks only',
    'Paper shoes',
  ], topic: 'Monsoon'),
  q(
    'Where is it safest to stand during lightning?',
    'Indoors, away from windows',
    ['Under a tall tree', 'In an open field', 'On a rooftop'],
    topic: 'Monsoon',
  ),
  q('What happens to rivers in the monsoon?', 'They fill with water', [
    'They dry up',
    'They freeze solid',
    'They turn to sand',
  ], topic: 'Monsoon'),
];

final List<Question> _autumn = [
  q('What happens to many leaves in autumn?', 'They change colour', [
    'They turn to stone',
    'They turn into snow',
    'They grow bigger',
  ], topic: 'Autumn'),
  q('Which festival of lights comes in autumn?', 'Diwali', [
    'Easter',
    'Christmas',
    'A tree-planting day',
  ], topic: 'Autumn'),
  qi(
    'Which lamp do we light at Diwali?',
    ('🪔', 'Diya'),
    [('🎃', 'Pumpkin'), ('🎄', 'Christmas tree'), ('🥚', 'Egg')],
    topic: 'Autumn',
  ),
  q('What do farmers gather in autumn?', 'Ripe crops', [
    'Snowballs',
    'Ice blocks',
    'Nothing at all',
  ], topic: 'Autumn'),
  q('What is the weather often like in autumn?', 'Cool and clear', [
    'Freezing and dark',
    'Hot and humid',
    'Snowy all day',
  ], topic: 'Autumn'),
  q('What might you need on a cool autumn evening?', 'A light jacket', [
    'A swimsuit',
    'Sunglasses only',
    'A bucket of ice',
  ], topic: 'Autumn'),
  q('Which animal might gather food in autumn?', 'A squirrel', [
    'A whale',
    'A penguin',
    'A dolphin',
  ], topic: 'Autumn'),
];

final List<Question> _winter = [
  q('What is the weather often like in winter?', 'Cold', [
    'Hot and humid',
    'Always rainy',
    'Always warm',
  ], topic: 'Winter'),
  q('What do we wear to keep our hands warm?', 'Gloves', [
    'Sandals',
    'Shorts',
    'Sunglasses',
  ], topic: 'Winter'),
  q('What do we drink to warm up in winter?', 'Hot milk', [
    'Iced water',
    'Cold juice',
    'An ice lolly',
  ], topic: 'Winter'),
  qi(
    'Which one is a scarf?',
    ('🧣', 'Scarf'),
    [('🩳', 'Shorts'), ('👡', 'Sandals'), ('🕶️', 'Sunglasses')],
    topic: 'Winter',
  ),
  q('What can fall from the sky in very cold places in winter?', 'Snow', [
    'Sand',
    'Leaves',
    'Flowers',
  ], topic: 'Winter'),
  q('How can we help birds in winter?', 'Leave out seeds and water', [
    'Chase them away',
    'Take their nests',
    'Fill the birdbath with ice',
  ], topic: 'Winter'),
  q('Why do we wear layers in winter?', 'Layers trap warmth', [
    'Layers make us wet',
    'Layers cool us down',
    'Layers are always shiny',
  ], topic: 'Winter'),
];
