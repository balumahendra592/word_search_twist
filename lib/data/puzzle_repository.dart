import 'dart:math';
import '../models/puzzle_model.dart';

class PuzzleRepository {
  static const categories = ['Animals', 'Foods', 'Sports', 'Nature', 'Technology'];

  static final List<WordPuzzle> _all = _buildAll();

  static List<WordPuzzle> get all => _all;

  static List<WordPuzzle> byCategory(String category) =>
      _all.where((p) => p.category == category).toList();

  static WordPuzzle byId(int id) => _all.firstWhere((p) => p.id == id);

  // ── Word lists (20 levels per category, 10–15 words each) ────────────────

  static const _animalWords = [
    // 1 – 3-letter animals
    ['DOG', 'CAT', 'COW', 'HEN', 'PIG', 'RAT', 'EMU', 'YAK', 'GNU', 'EEL'],
    // 2 – more 3-letter animals
    ['FOX', 'OWL', 'ANT', 'BEE', 'FLY', 'EWE', 'APE', 'JAY', 'COD', 'RAM'],
    // 3 – 4-letter animals
    ['BEAR', 'WOLF', 'DEER', 'FROG', 'MOLE', 'CRAB', 'PUMA', 'LYNX', 'IBIS', 'VOLE'],
    // 4 – more 4-letter animals
    ['LION', 'FISH', 'DUCK', 'TOAD', 'WORM', 'WASP', 'MOTH', 'DOVE', 'SWAN', 'BOAR'],
    // 5 – 5-letter animals
    ['HORSE', 'SNAKE', 'TIGER', 'WHALE', 'EAGLE', 'SHARK', 'LLAMA', 'BISON', 'OTTER', 'RAVEN'],
    // 6 – more 5-letter animals
    ['VIPER', 'HYENA', 'TAPIR', 'EGRET', 'HERON', 'QUAIL', 'GECKO', 'MOOSE', 'CRANE', 'KOALA'],
    // 7 – 6-letter animals (12 words)
    ['RABBIT', 'PARROT', 'DONKEY', 'MONKEY', 'SPIDER', 'LIZARD', 'SALMON', 'FALCON', 'BADGER', 'TOUCAN', 'WALRUS', 'GIBBON'],
    // 8 – more 6-letter animals (12 words)
    ['JAGUAR', 'BOBCAT', 'MAGPIE', 'CONDOR', 'PYTHON', 'FERRET', 'WEASEL', 'GOPHER', 'PIGEON', 'MARMOT', 'OSPREY', 'IMPALA'],
    // 9 – 7-letter animals (12 words)
    ['HAMSTER', 'LOBSTER', 'SPARROW', 'LEOPARD', 'PENGUIN', 'PANTHER', 'GORILLA', 'CHEETAH', 'VULTURE', 'GAZELLE', 'BUFFALO', 'OSTRICH'],
    // 10 – mixed 7-8-letter animals (12 words)
    ['DOLPHIN', 'GIRAFFE', 'PELICAN', 'WARTHOG', 'MANDRILL', 'REINDEER', 'PLATYPUS', 'MONGOOSE', 'FLAMINGO', 'SQUIRREL', 'PARAKEET', 'HORNBILL'],
    // 11 – 8-letter animals (12 words)
    ['ANTELOPE', 'HEDGEHOG', 'SCORPION', 'TORTOISE', 'ANACONDA', 'CHIPMUNK', 'AARDVARK', 'MANATEE', 'SEAHORSE', 'STARFISH', 'BLUEBIRD', 'MACKEREL'],
    // 12 – 9-letter animals (12 words)
    ['CROCODILE', 'BUTTERFLY', 'PORCUPINE', 'WOLVERINE', 'CHAMELEON', 'ARMADILLO', 'ALLIGATOR', 'ORANGUTAN', 'TARANTULA', 'DRAGONFLY', 'CENTIPEDE', 'EARTHWORM'],
    // 13 – 8-10-letter animals (12 words)
    ['RHINOCEROS', 'ALBATROSS', 'SALAMANDER', 'BARRACUDA', 'COCKATIEL', 'CASSOWARY', 'CUTTLEFISH', 'ROADRUNNER', 'KOOKABURRA', 'STONEFISH', 'ANGLERFISH', 'MUDPUPPY'],
    // 14 – advanced animals (12 words)
    ['PLATYHELMINTH', 'NAUTILUS', 'OCELOT', 'NUMBAT', 'QUETZAL', 'CAPYBARA', 'AXOLOTL', 'PANGOLIN', 'NARWHAL', 'MANTA', 'WALLAROO', 'BINTURONG'],
    // 15 – more advanced animals (13 words)
    ['BOMBARDIER', 'MUDSKIPPER', 'GLASSFROG', 'SUNBIRD', 'LORIKEET', 'KINKAJOU', 'SERVAL', 'CARACAL', 'DHOLE', 'FOSSA', 'OLINGO', 'TENREC', 'POTOO'],
    // 16 – variety mix (13 words)
    ['MEERKAT', 'FENNEC', 'DINGO', 'COYPU', 'NUTRIA', 'YAPOK', 'JERBOA', 'AGAMA', 'SKINK', 'KAKAPO', 'QUOKKA', 'WOMBAT', 'BILBY'],
    // 17 – 15-word challenge (15 words)
    ['WOLF', 'BEAR', 'HAWK', 'LYNX', 'COBRA', 'MAMBA', 'BISON', 'PANDA', 'KUDU', 'IBEX', 'OKAPI', 'TAPIR', 'ZEBRA', 'HYENA', 'JACKAL'],
    // 18 – 15-word challenge (15 words)
    ['PYTHON', 'IGUANA', 'TOUCAN', 'PARROT', 'JAGUAR', 'COUGAR', 'OCELOT', 'BADGER', 'MARTEN', 'ERMINE', 'FISHER', 'MUSKOX', 'ADDAX', 'GEMSBOK', 'BLESBOK'],
    // 19 – 15-word challenge (15 words)
    ['DOLPHIN', 'OCTOPUS', 'LOBSTER', 'SEAHORSE', 'PENGUIN', 'PELICAN', 'FLAMINGO', 'MANATEE', 'WALRUS', 'NARWHAL', 'DUGONG', 'MARLIN', 'TARPON', 'DORADO', 'WAHOO'],
    // 20 – grand finale (15 words)
    ['ORANGUTAN', 'CHIMPANZEE', 'MANDRILL', 'CAPUCHIN', 'TAMARIN', 'MARMOSET', 'BABOON', 'MACAQUE', 'GIBBON', 'SIAMANG', 'LEMUR', 'AYE', 'LORIS', 'GALAGO', 'TARSIER'],
  ];

  static const _foodWords = [
    // 1 – 3-letter foods
    ['EGG', 'HAM', 'RYE', 'OAT', 'JAM', 'FIG', 'YAM', 'PEA', 'NUT', 'SOY'],
    // 2 – more 3-letter foods
    ['TEA', 'OIL', 'COD', 'RUM', 'GIN', 'LOX', 'ROE', 'NAN', 'PIE', 'BUN'],
    // 3 – 4-letter foods
    ['MILK', 'CORN', 'RICE', 'CAKE', 'PEAR', 'PLUM', 'LIME', 'KALE', 'TOFU', 'BEET'],
    // 4 – more 4-letter foods
    ['SOUP', 'BEEF', 'LAMB', 'PORK', 'TARO', 'LEEK', 'CLAM', 'CRAB', 'TUNA', 'BASS'],
    // 5 – 5-letter foods
    ['APPLE', 'BREAD', 'PIZZA', 'JUICE', 'OLIVE', 'ONION', 'CREAM', 'SAUCE', 'FLOUR', 'MAPLE'],
    // 6 – more 5-letter foods
    ['SUGAR', 'LEMON', 'GRAPE', 'PASTA', 'MANGO', 'BASIL', 'THYME', 'PEACH', 'GUAVA', 'MELON'],
    // 7 – 6-letter foods (12 words)
    ['BUTTER', 'GARLIC', 'PEPPER', 'TOMATO', 'WALNUT', 'CASHEW', 'MUFFIN', 'ALMOND', 'YOGURT', 'COOKIE', 'WAFFLE', 'NOODLE'],
    // 8 – more 6-letter foods (12 words)
    ['CARROT', 'POTATO', 'CELERY', 'FENNEL', 'GINGER', 'TURNIP', 'RADISH', 'CHERRY', 'PAPAYA', 'LYCHEE', 'BANANA', 'MILLET'],
    // 9 – 7-letter foods (12 words)
    ['CHICKEN', 'SPINACH', 'AVOCADO', 'PAPRIKA', 'SAFFRON', 'MUSTARD', 'VINEGAR', 'TAPIOCA', 'APRICOT', 'CABBAGE', 'LETTUCE', 'PARSLEY'],
    // 10 – 8-letter foods (12 words)
    ['BROCCOLI', 'CINNAMON', 'MUSHROOM', 'COUSCOUS', 'EGGPLANT', 'ZUCCHINI', 'TURMERIC', 'CARDAMOM', 'ROSEMARY', 'HAZELNUT', 'AMARANTH', 'TAMARIND'],
    // 11 – 8-9-letter foods (12 words)
    ['BLUEBERRY', 'CRANBERRY', 'RASPBERRY', 'PINEAPPLE', 'ARTICHOKE', 'ASPARAGUS', 'TANGERINE', 'MARMALADE', 'CROISSANT', 'MERINGUE', 'TIRAMISU', 'MARZIPAN'],
    // 12 – 9-10-letter foods (12 words)
    ['STRAWBERRY', 'WATERMELON', 'BLACKBERRY', 'GRAPEFRUIT', 'CLEMENTINE', 'CANTALOUPE', 'CHEESECAKE', 'CHOCOLATE', 'SHORTBREAD', 'BUTTERMILK', 'PERSIMMON', 'STARFRUIT'],
    // 13 – complex foods (12 words)
    ['MANGOSTEEN', 'JACKFRUIT', 'RAMBUTAN', 'DURIAN', 'SOURSOP', 'CARAMBOLA', 'TAMARILLO', 'FEIJOA', 'CHERIMOYA', 'LOQUAT', 'KUMQUAT', 'ACKEE'],
    // 14 – advanced foods (12 words)
    ['CHOUCROUTE', 'HOLLANDAISE', 'BECHAMEL', 'CARBONARA', 'BOLOGNESE', 'STROGANOFF', 'RATATOUILLE', 'GAZPACHO', 'MINESTRONE', 'BOUILLABAISSE', 'VELOUTE', 'BISQUE'],
    // 15 – spices and herbs (13 words)
    ['OREGANO', 'CILANTRO', 'LAVENDER', 'TARRAGON', 'MARJORAM', 'FENUGREEK', 'ASAFOETIDA', 'GALANGAL', 'LEMONGRASS', 'KAFFIR', 'SUMAC', 'HARISSA', 'BERBERE'],
    // 16 – cheeses and dairy (13 words)
    ['CHEDDAR', 'GOUDA', 'BRIE', 'CAMEMBERT', 'GRUYERE', 'EMMENTAL', 'PARMESAN', 'MOZZARELLA', 'RICOTTA', 'MASCARPONE', 'HALLOUMI', 'MANCHEGO', 'PECORINO'],
    // 17 – 15-word mix (15 words)
    ['RICE', 'BEAN', 'PEAS', 'CORN', 'OATS', 'WHEAT', 'BARLEY', 'SORGHUM', 'MILLET', 'QUINOA', 'SPELT', 'TEFF', 'KAMUT', 'FARRO', 'BUCKWHEAT'],
    // 18 – 15-word mix (15 words)
    ['OLIVE', 'ALMOND', 'CASHEW', 'WALNUT', 'PECAN', 'PISTACHIO', 'HAZELNUT', 'MACADAMIA', 'CHESTNUT', 'PINE', 'PEANUT', 'FLAXSEED', 'HEMP', 'CHIA', 'SESAME'],
    // 19 – 15-word mix (15 words)
    ['SALMON', 'TUNA', 'HALIBUT', 'SARDINE', 'ANCHOVY', 'HERRING', 'TILAPIA', 'CATFISH', 'SNAPPER', 'GROUPER', 'MAHI', 'SWORDFISH', 'TROUT', 'POLLOCK', 'FLOUNDER'],
    // 20 – grand finale (15 words)
    ['BEEF', 'PORK', 'LAMB', 'VEAL', 'DUCK', 'QUAIL', 'VENISON', 'BISON', 'TURKEY', 'CHICKEN', 'PHEASANT', 'GOOSE', 'RABBIT', 'LOBSTER', 'SCALLOP'],
  ];

  static const _sportWords = [
    // 1 – 3-letter sports terms
    ['RUN', 'JOG', 'SKI', 'WIN', 'GYM', 'BOW', 'ROW', 'HIT', 'ACE', 'SET'],
    // 2 – more 3-letter sports terms
    ['LAP', 'REP', 'NET', 'CAP', 'TIE', 'TAP', 'JAB', 'DIG', 'LOB', 'RIM'],
    // 3 – 4-letter sports terms
    ['GOLF', 'SWIM', 'KICK', 'RACE', 'DIVE', 'PUNT', 'DUNK', 'SAVE', 'PASS', 'FOUL'],
    // 4 – more 4-letter sports terms
    ['SHOT', 'SLAM', 'SPIN', 'FLIP', 'LEAP', 'LUGE', 'SURF', 'BUNT', 'CHIP', 'JUDO'],
    // 5 – 5-letter sports terms
    ['COACH', 'SCORE', 'RELAY', 'TRACK', 'SERVE', 'SHOOT', 'GUARD', 'SPIKE', 'BLOCK', 'PITCH'],
    // 6 – more 5-letter sports terms
    ['MATCH', 'ROUND', 'COURT', 'FIELD', 'VAULT', 'HURRY', 'REACH', 'PUNCH', 'DODGE', 'FEINT'],
    // 7 – 6-7-letter sports (12 words)
    ['BOXING', 'TENNIS', 'HOCKEY', 'ROWING', 'RACING', 'SKIING', 'DIVING', 'BIKING', 'SOCCER', 'KARATE', 'SQUASH', 'FENCING'],
    // 8 – more sports names (12 words)
    ['CRICKET', 'ARCHERY', 'SURFING', 'CYCLING', 'SKATING', 'BOWLING', 'JOGGING', 'JAVELIN', 'HURDLES', 'FISHING', 'JUMPING', 'RUNNING'],
    // 9 – 8-letter sports (12 words)
    ['BASEBALL', 'FOOTBALL', 'HANDBALL', 'LACROSSE', 'SHOOTING', 'CLIMBING', 'TRIATHLON', 'MARATHON', 'BIATHLON', 'DECATHLON', 'SWIMMING', 'TRAMPING'],
    // 10 – advanced sports (12 words)
    ['BADMINTON', 'WRESTLING', 'TAEKWONDO', 'WATERPOLO', 'CANOEING', 'KAYAKING', 'BOBSLEIGH', 'SNOWBOARD', 'MOTOCROSS', 'LUGE', 'SKELETON', 'CURLING'],
    // 11 – 9-10-letter sports (12 words)
    ['GYMNASTICS', 'BASKETBALL', 'VOLLEYBALL', 'SKATEBOARD', 'EQUESTRIAN', 'TRAMPOLINE', 'SKYDIVING', 'PARAGLIDING', 'KITESURFING', 'WAKEBOARD', 'WINDSURFING', 'BOBSLEDDING'],
    // 12 – championship sports (12 words)
    ['CHAMPIONSHIP', 'COMPETITION', 'PENTATHLON', 'TOURNAMENT', 'MARATHON', 'TRIATHLON', 'DECATHLON', 'HEPTATHLON', 'BIATHLON', 'QUADRATHLON', 'SUPERBOWL', 'WORLDCUP'],
    // 13 – combat sports (12 words)
    ['BOXING', 'KARATE', 'JUDO', 'WRESTLING', 'FENCING', 'TAEKWONDO', 'KICKBOXING', 'MUAYTHAI', 'JIUJITSU', 'AIKIDO', 'HAPKIDO', 'KENDO'],
    // 14 – water sports (12 words)
    ['SWIMMING', 'DIVING', 'SURFING', 'ROWING', 'KAYAKING', 'CANOEING', 'WATERPOLO', 'SAILING', 'WINDSURFING', 'KITESURFING', 'WAKEBOARD', 'SNORKELING'],
    // 15 – winter sports (13 words)
    ['SKIING', 'SNOWBOARD', 'BOBSLEIGH', 'LUGE', 'SKELETON', 'CURLING', 'BIATHLON', 'SKATING', 'ICEHOCKEY', 'FREESTYLE', 'SLALOM', 'DOWNHILL', 'MOGULS'],
    // 16 – ball sports (13 words)
    ['FOOTBALL', 'BASKETBALL', 'BASEBALL', 'VOLLEYBALL', 'TENNIS', 'BADMINTON', 'CRICKET', 'RUGBY', 'HOCKEY', 'LACROSSE', 'SQUASH', 'HANDBALL', 'POLO'],
    // 17 – 15-word challenge (15 words)
    ['RUN', 'JUMP', 'SWIM', 'KICK', 'TOSS', 'SHOOT', 'BLOCK', 'SERVE', 'VOLLEY', 'DRIBBLE', 'TACKLE', 'SPRINT', 'HURDLE', 'VAULT', 'PIVOT'],
    // 18 – 15-word challenge (15 words)
    ['GOLD', 'SILVER', 'BRONZE', 'MEDAL', 'TROPHY', 'PODIUM', 'RECORD', 'TITLE', 'CHAMPION', 'WINNER', 'FINALIST', 'QUALIFIER', 'ATHLETE', 'COACH', 'REFEREE'],
    // 19 – 15-word challenge (15 words)
    ['OFFENSE', 'DEFENSE', 'FORWARD', 'BACKWARD', 'LATERAL', 'DIAGONAL', 'OVERHEAD', 'UNDERHAND', 'SIDEARM', 'BACKHAND', 'FOREHAND', 'OVERARM', 'UNDERARM', 'SIDELINE', 'BASELINE'],
    // 20 – grand finale (15 words)
    ['MARATHON', 'TRIATHLON', 'PENTATHLON', 'DECATHLON', 'HEPTATHLON', 'BIATHLON', 'QUADRATHLON', 'IRONMAN', 'ULTRAMAN', 'CROSSFIT', 'PARKOUR', 'FREERUN', 'OBSTACLE', 'ADVENTURE', 'ENDURANCE'],
  ];

  static const _natureWords = [
    // 1 – 3-letter nature
    ['SUN', 'SKY', 'SEA', 'ICE', 'FOG', 'DEW', 'MUD', 'ASH', 'BAY', 'CAP'],
    // 2 – more 3-letter nature
    ['BOG', 'FEN', 'LEA', 'PIT', 'TOR', 'COL', 'CAY', 'SPA', 'GAP', 'RIF'],
    // 3 – 4-letter nature
    ['RAIN', 'WIND', 'LEAF', 'ROCK', 'SNOW', 'HAIL', 'TIDE', 'WAVE', 'MIST', 'GUST'],
    // 4 – more 4-letter nature
    ['TREE', 'SAND', 'HILL', 'LAKE', 'SOIL', 'PEAT', 'CLAY', 'LAVA', 'REEF', 'DUNE'],
    // 5 – 5-letter nature
    ['RIVER', 'STORM', 'CLOUD', 'FROST', 'OCEAN', 'CLIFF', 'CREEK', 'BROOK', 'MARSH', 'PLAIN'],
    // 6 – more 5-letter nature
    ['RIDGE', 'GROVE', 'GULLY', 'BLUFF', 'FJORD', 'DELTA', 'ATOLL', 'GORGE', 'BAYOU', 'STEPPE'],
    // 7 – 6-letter nature (12 words)
    ['FLOWER', 'FOREST', 'DESERT', 'VALLEY', 'CANYON', 'MEADOW', 'JUNGLE', 'RAPIDS', 'TUNDRA', 'LAGOON', 'PRAIRIE', 'CAVERN'],
    // 8 – more 6-letter nature (12 words)
    ['GEYSER', 'SPRING', 'CRATER', 'GROTTO', 'RAPIDS', 'STREAM', 'SIERRA', 'STEPPE', 'SAVANNA', 'WETLAND', 'GLACIER', 'ICEBERG'],
    // 9 – 7-letter nature (12 words)
    ['TORNADO', 'TSUNAMI', 'MONSOON', 'VOLCANO', 'ESTUARY', 'PLATEAU', 'CREVICE', 'WETLAND', 'MINERAL', 'GRANITE', 'BEDROCK', 'THERMAL'],
    // 10 – 8-letter nature (12 words)
    ['MOUNTAIN', 'HIGHLAND', 'LOWLANDS', 'SAVANNAH', 'PENINSULA', 'WATERSHED', 'SANDSTORM', 'AVALANCHE', 'LIMESTONE', 'STALACTITE', 'STALAGMITE', 'QUICKSAND'],
    // 11 – 9-letter nature (12 words)
    ['EARTHQUAKE', 'ATMOSPHERE', 'PERMAFROST', 'FLOODPLAIN', 'RAINFOREST', 'MANGROVES', 'GEOTHERMAL', 'SEDIMENTARY', 'METAMORPHIC', 'IGNEOUS', 'TECTONIC', 'SUBDUCTION'],
    // 12 – complex nature (12 words)
    ['ARCHIPELAGO', 'CONTINENTAL', 'SUBTROPICAL', 'EQUATORIAL', 'BIODIVERSITY', 'PHOTOSYNTHESIS', 'MAGNETOSPHERE', 'STRATOSPHERE', 'TROPOSPHERE', 'HYDROSPHERE', 'LITHOSPHERE', 'BIOSPHERE'],
    // 13 – weather phenomena (12 words)
    ['HURRICANE', 'TYPHOON', 'CYCLONE', 'BLIZZARD', 'THUNDERSTORM', 'LIGHTNING', 'WHIRLPOOL', 'WATERSPOUT', 'SANDSTORM', 'ICESTORM', 'HEATWAVE', 'DROUGHT'],
    // 14 – geology (12 words)
    ['BASALT', 'GRANITE', 'QUARTZ', 'MARBLE', 'OBSIDIAN', 'FELDSPAR', 'MICA', 'SCHIST', 'GNEISS', 'SHALE', 'SANDSTONE', 'LIMESTONE'],
    // 15 – ecosystems (13 words)
    ['TAIGA', 'TUNDRA', 'BOREAL', 'TEMPERATE', 'TROPICAL', 'SAVANNA', 'CHAPARRAL', 'DESERT', 'GRASSLAND', 'WETLAND', 'ESTUARY', 'MANGROVE', 'CORAL'],
    // 16 – bodies of water (13 words)
    ['OCEAN', 'SEA', 'LAKE', 'RIVER', 'STREAM', 'POND', 'LAGOON', 'ESTUARY', 'FJORD', 'INLET', 'STRAIT', 'CHANNEL', 'COVE'],
    // 17 – 15-word mix (15 words)
    ['SUN', 'MOON', 'STAR', 'COMET', 'METEOR', 'AURORA', 'ECLIPSE', 'SOLSTICE', 'EQUINOX', 'ZENITH', 'NADIR', 'APOGEE', 'PERIGEE', 'TRANSIT', 'OCCULT'],
    // 18 – 15-word mix (15 words)
    ['OAK', 'ELM', 'ASH', 'YEW', 'FIR', 'PINE', 'CEDAR', 'MAPLE', 'BIRCH', 'BEECH', 'ALDER', 'WILLOW', 'POPLAR', 'SPRUCE', 'LARCH'],
    // 19 – 15-word mix (15 words)
    ['ROSE', 'LILY', 'IRIS', 'DAISY', 'TULIP', 'ORCHID', 'VIOLET', 'PEONY', 'ASTER', 'CLOVER', 'POPPY', 'PANSY', 'DAHLIA', 'ZINNIA', 'COSMOS'],
    // 20 – grand finale (15 words)
    ['CARBON', 'OXYGEN', 'NITROGEN', 'HYDROGEN', 'SULFUR', 'PHOSPHORUS', 'CALCIUM', 'POTASSIUM', 'SODIUM', 'MAGNESIUM', 'CHLORINE', 'IRON', 'ZINC', 'COPPER', 'MANGANESE'],
  ];

  static const _techWords = [
    // 1 – 3-letter tech terms
    ['CPU', 'RAM', 'USB', 'APP', 'BIT', 'HEX', 'GIG', 'NET', 'BOT', 'API'],
    // 2 – more 3-letter tech terms
    ['DNS', 'SSH', 'FTP', 'VPN', 'LAN', 'WAN', 'MAC', 'URL', 'TCP', 'UDP'],
    // 3 – 4-letter tech terms
    ['CHIP', 'DISK', 'CODE', 'DATA', 'BYTE', 'WIRE', 'FILE', 'ICON', 'CORE', 'PORT'],
    // 4 – more 4-letter tech terms
    ['HASH', 'LOOP', 'VOID', 'NULL', 'BOOL', 'CHAR', 'TYPE', 'SORT', 'SCAN', 'PING'],
    // 5 – 5-letter tech terms
    ['CACHE', 'EMAIL', 'LOGIN', 'PIXEL', 'CLOUD', 'DEBUG', 'VIRUS', 'PATCH', 'FRAME', 'QUEUE'],
    // 6 – more 5-letter tech terms
    ['ARRAY', 'CLASS', 'STACK', 'QUERY', 'TOKEN', 'PARSE', 'FETCH', 'SPAWN', 'MUTEX', 'PROXY'],
    // 7 – 6-letter tech terms (12 words)
    ['ROUTER', 'SERVER', 'PYTHON', 'CURSOR', 'BINARY', 'KERNEL', 'SOCKET', 'THREAD', 'MODULE', 'OBJECT', 'SCRIPT', 'SYNTAX'],
    // 8 – more 6-letter tech terms (12 words)
    ['DOCKER', 'SUBNET', 'CIPHER', 'BUFFER', 'BRANCH', 'COMMIT', 'DEPLOY', 'LAMBDA', 'STRUCT', 'VECTOR', 'MATRIX', 'TENSOR'],
    // 9 – 7-letter tech terms (12 words)
    ['BROWSER', 'NETWORK', 'PROGRAM', 'WEBSITE', 'ANDROID', 'COMPILE', 'RUNTIME', 'POINTER', 'PACKAGE', 'LIBRARY', 'BOOLEAN', 'INTEGER'],
    // 10 – 8-letter tech terms (12 words)
    ['DATABASE', 'DOWNLOAD', 'SOFTWARE', 'HARDWARE', 'KEYBOARD', 'PROTOCOL', 'VARIABLE', 'FUNCTION', 'ITERATOR', 'TEMPLATE', 'PIPELINE', 'ENDPOINT'],
    // 11 – 9-letter tech terms (12 words)
    ['ALGORITHM', 'BLUETOOTH', 'INTERFACE', 'FIREWALL', 'PROCESSOR', 'MAINFRAME', 'DEVELOPER', 'FRAMEWORK', 'CONTAINER', 'NAMESPACE', 'EXCEPTION', 'RECURSION'],
    // 12 – 10-letter tech terms (12 words)
    ['PROGRAMMING', 'JAVASCRIPT', 'ENCRYPTION', 'BLOCKCHAIN', 'CYBERNETICS', 'SIMULATION', 'AUTOMATION', 'CRYPTOLOGY', 'MIDDLEWARE', 'KUBERNETES', 'MICROCHIPS', 'NETWORKING'],
    // 13 – advanced tech (12 words)
    ['DISTRIBUTED', 'SERVERLESS', 'CONCURRENT', 'PARALLELISM', 'CRYPTOGRAPHY', 'ORCHESTRATE', 'COMPILATION', 'ABSTRACTION', 'ENCAPSULATION', 'INHERITANCE', 'POLYMORPHISM', 'COMPOSITION'],
    // 14 – AI and ML (12 words)
    ['NEURAL', 'TENSOR', 'GRADIENT', 'BACKPROP', 'CONVOLUTION', 'ACTIVATION', 'SOFTMAX', 'SIGMOID', 'DROPOUT', 'BATCHNORM', 'EMBEDDING', 'ATTENTION'],
    // 15 – cloud and devops (13 words)
    ['DOCKER', 'KUBERNETES', 'TERRAFORM', 'ANSIBLE', 'JENKINS', 'GITHUB', 'GITLAB', 'BITBUCKET', 'CIRCLECI', 'TRAVISCI', 'NGINX', 'APACHE', 'HAPROXY'],
    // 16 – programming languages (13 words)
    ['PYTHON', 'JAVA', 'SWIFT', 'KOTLIN', 'GOLANG', 'RUST', 'SCALA', 'ERLANG', 'ELIXIR', 'HASKELL', 'CLOJURE', 'OCAML', 'PROLOG'],
    // 17 – 15-word mix (15 words)
    ['BIT', 'BYTE', 'WORD', 'DWORD', 'QWORD', 'FLOAT', 'DOUBLE', 'STRING', 'CHAR', 'BOOLEAN', 'INTEGER', 'LONG', 'SHORT', 'DECIMAL', 'COMPLEX'],
    // 18 – 15-word mix (15 words)
    ['HTTP', 'HTTPS', 'REST', 'SOAP', 'GRPC', 'GRAPHQL', 'WEBSOCKET', 'WEBHOOK', 'OAUTH', 'JWT', 'CORS', 'CSP', 'CSRF', 'XSS', 'SQLI'],
    // 19 – 15-word mix (15 words)
    ['HASH', 'SORT', 'MERGE', 'QUICK', 'BUBBLE', 'INSERT', 'RADIX', 'HEAP', 'SHELL', 'BUCKET', 'COUNTING', 'TIMSORT', 'INTRO', 'CYCLE', 'SMOOTH'],
    // 20 – grand finale (15 words)
    ['LINEAR', 'BINARY', 'SEARCH', 'DEPTH', 'BREADTH', 'DIJKSTRA', 'BELLMAN', 'FLOYD', 'KRUSKAL', 'PRIMS', 'HUFFMAN', 'DYNAMIC', 'GREEDY', 'BACKTRACK', 'DIVIDECONQUER'],
  ];

  // ── Builder ───────────────────────────────────────────────────────────────

  static List<WordPuzzle> _buildAll() {
    final puzzles = <WordPuzzle>[];
    int id = 1;
    for (final pair in [
      ('Animals', _animalWords),
      ('Foods', _foodWords),
      ('Sports', _sportWords),
      ('Nature', _natureWords),
      ('Technology', _techWords),
    ]) {
      final category = pair.$1;
      final wordMatrix = pair.$2;
      for (int lvl = 0; lvl < 20; lvl++) {
        puzzles.add(_build(id++, category, lvl + 1, wordMatrix[lvl]));
      }
    }
    return puzzles;
  }

  static WordPuzzle _build(
      int id, String category, int levelNumber, List<String> words) {
    // Grid grows with level to fit more words
    final int size;
    if (levelNumber <= 5) {
      size = 10;
    } else if (levelNumber <= 10) {
      size = 12;
    } else if (levelNumber <= 15) {
      size = 14;
    } else {
      size = 16;
    }

    final rng = Random(id * 31337);
    final grid =
        List.generate(size, (_) => List<String>.filled(size, '', growable: false));
    final placements = <WordPlacement>[];

    const dirs = [
      (0, 1), (0, -1), (1, 0), (-1, 0),
      (1, 1), (1, -1), (-1, 1), (-1, -1),
    ];

    // Filter out any words too long for the grid
    final validWords = words.where((w) => w.length <= size).toList();

    for (final word in validWords) {
      bool placed = false;
      for (int attempt = 0; attempt < 1000 && !placed; attempt++) {
        final dir = dirs[rng.nextInt(8)];
        final r = rng.nextInt(size);
        final c = rng.nextInt(size);

        bool ok = true;
        for (int i = 0; i < word.length && ok; i++) {
          final nr = r + dir.$1 * i;
          final nc = c + dir.$2 * i;
          if (nr < 0 || nr >= size || nc < 0 || nc >= size) {
            ok = false;
            break;
          }
          final ex = grid[nr][nc];
          if (ex.isNotEmpty && ex != word[i]) {
            ok = false;
            break;
          }
        }

        if (ok) {
          for (int i = 0; i < word.length; i++) {
            grid[r + dir.$1 * i][c + dir.$2 * i] = word[i];
          }
          placements.add(WordPlacement(
            word: word,
            startRow: r,
            startCol: c,
            dirRow: dir.$1,
            dirCol: dir.$2,
          ));
          placed = true;
        }
      }
    }

    const alpha = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (grid[r][c].isEmpty) {
          grid[r][c] = alpha[rng.nextInt(26)];
        }
      }
    }

    return WordPuzzle(
      id: id,
      category: category,
      levelNumber: levelNumber,
      gridSize: size,
      grid: List.unmodifiable(grid.map(List<String>.unmodifiable).toList()),
      placements: List.unmodifiable(placements),
      coinReward: levelNumber * 10 + 10,
    );
  }
}
