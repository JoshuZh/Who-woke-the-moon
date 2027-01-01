class_name Stars
extends RefCounted





const PAGES: Array = [
	["In Bed", "Once upon a night, somebody rang a gong and the moon woke up. So somebody had to stay up with her.", "back", ["pillow", "clock", "slipper", "piggy", "book", "owl"]],
	["Under the Bed", "There was somebody down there. It had seen everything, and was waiting for someone to ask.", "back2", ["monster", "musicbox", "horse", "teddy"]],
	["Out of the Window", "So they all climbed out and followed the noise. It was much further than it looked.", "back3", ["plane", "umbrella", "bicycle", "rooster"]],
	["Up There", "It was the moon, wide awake and cross. Nobody had ever told her a bedtime story before.", "back4", ["whale", "crown", "lighthouse", "key"]],
]


const FIGURES: Dictionary = {
	"pillow": ["The Pillow", Vector2(50, 78), "Staying alive", Color("ff9ec0"), "Nobody ever got hurt in a pillow"],
	"clock": ["The Alarm Clock", Vector2(860, 78), "Hitting hard", Color("ff9a6a"), "It rings for them, not for you"],
	"slipper": ["The Bunny Slipper", Vector2(50, 340), "Moving", Color("7ae8c8"), "The other one is under the sofa"],
	"piggy": ["The Piggy Bank", Vector2(860, 340), "Coins and luck", Color("ffd66a"), "Heavier every night"],
	"book": ["The Bedtime Book", Vector2(480, 74), "Learning", Color("c0a4ff"), "Just one more page"],
	"owl": ["The Night Owl", Vector2(480, 432), "The moon", Color("9fd0ff"), "Sees everything, says nothing"],
	"monster": ["The Monster Under There", Vector2(50, 78), "Scaring them", Color("c4a4ff"), "It has a name now. It is Kevin"],
	"musicbox": ["The Music Box", Vector2(860, 78), "Skills", Color("ff9cd8"), "It plays the one song you cannot forget"],
	"horse": ["The Rocking Horse", Vector2(50, 340), "Speed", Color("8adcf0"), "It has been everywhere, twice"],
	"teddy": ["The One-Eared Teddy", Vector2(860, 340), "Being looked after", Color("ffc090"), "He gave the other ear to someone who needed it"],
	"plane": ["The Paper Plane", Vector2(50, 78), "Shots", Color("a8e4ff"), "It was homework once"],
	"umbrella": ["The Umbrella", Vector2(860, 78), "Bad weather", Color("ff9ca6"), "Indoors, on purpose"],
	"bicycle": ["The Bicycle", Vector2(50, 340), "Getting better at it", Color("b4f4a4"), "Look, no hands"],
	"rooster": ["The Weathercock", Vector2(860, 340), "Finding things", Color("ffd68a"), "He points at breakfast"],
	"whale": ["The Sky Whale", Vector2(50, 78), "Being enormous", Color("90c0ff"), "It took a wrong turn at the sea"],
	"crown": ["The Paper Crown", Vector2(860, 78), "Bosses", Color("ffdc74"), "It fits whoever is still awake"],
	"lighthouse": ["The Night Lighthouse", Vector2(50, 340), "The moon", Color("d0c0ff"), "So that dreams find the way home"],
	"key": ["The Moon Key", Vector2(860, 340), "The end of the story", Color("ffc0a0"), "It was under the pillow the whole time"],
}
const DEMO: PackedStringArray = ["pillow", "clock", "slipper"]



const ALL: Dictionary = {
	"hp": ["pillow", "Bigger Breakfast", "+8 health", 5, 20, Vector2(308, 186), "lasttoast", ["", "regen", "armor"], "hp", 8.0],
	"regen": ["pillow", "Early Night", "+0.1 healing a second", 5, 25, Vector2(316, 66), "nightcap", ["hp", "f_regen"], "regen", 0.1],
	"armor": ["pillow", "Extra Blanket", "+2 armour", 4, 30, Vector2(188, 206), "blanket", ["hp", "shield", "hearts"], "armor", 2.0],
	"shield": ["pillow", "Night Light", "A shield of 3% of your health", 3, 50, Vector2(64, 190), "lantern", ["armor", "evade"], "shield", 0.03],
	"hearts": ["pillow", "Warm Milk", "Hearts heal 20% more", 3, 40, Vector2(186, 126), "warmmilk", ["armor", "f_regen"], "", 0.0],
	"evade": ["pillow", "Side Sleeper", "2% of all hits miss you", 3, 60, Vector2(48, 124), "pillowfort", ["shield", "f_hp"], "evade", 0.02],
	"f_regen": ["pillow", "Fresh Sheets", "Every gate makes you as good as new", 1, 220, Vector2(186, 44), "tea", ["regen", "hearts", "f_hp"], "", 0.0],
	"f_hp": ["pillow", "Five More Minutes", "Once a night, you get back up", 1, 450, Vector2(60, 62), "nurse", ["evade", "f_regen"], "", 0.0],

	"dmg": ["clock", "Louder Voice", "+4% damage", 5, 30, Vector2(112, 172), "megaphone", ["", "size", "haste"], "dmg", 0.04],
	"haste": ["clock", "Quick Hands", "+3% attack speed", 5, 30, Vector2(186, 212), "mitts", ["dmg", "crit"], "haste", 0.03],
	"size": ["clock", "Big Dreams", "+3% size", 4, 35, Vector2(104, 100), "growth", ["dmg", "f_dmg"], "size", 0.03],
	"crit": ["clock", "Sharp Corners", "+2% crit chance", 4, 35, Vector2(260, 172), "domino", ["haste", "critmul", "count"], "crit", 0.02],
	"critmul": ["clock", "Right on the Toe", "+10% crit damage", 3, 45, Vector2(268, 100), "anvil", ["crit", "boss"], "critmul", 0.1],
	"boss": ["clock", "Monday Morning", "+5% damage to bosses", 4, 45, Vector2(248, 40), "crown", ["critmul", "f_haste"], "boss", 0.05],
	"f_dmg": ["clock", "Old Trick", "Your first weapon starts with a trick", 1, 240, Vector2(124, 40), "magicball", ["size", "f_haste"], "", 0.0],
	"f_haste": ["clock", "Head Start", "You start the night with a card to pick", 1, 260, Vector2(186, 18), "eggtimer", ["f_dmg", "boss"], "", 0.0],
	"count": ["clock", "Snooze Is Off", "Every weapon has 1 more shot", 1, 900, Vector2(186, 136), "metronome", ["crit"], "count", 1.0],

	"speed": ["slipper", "Comfy Shoes", "+2% speed", 5, 20, Vector2(324, 134), "slippers", ["", "magnet", "jump"], "speed", 0.18],
	"magnet": ["slipper", "Long Arms", "+0.6 m pickup range", 5, 15, Vector2(330, 202), "grabber", ["speed", "knock"], "magnet", 0.6],
	"knock": ["slipper", "Pillow Hands", "Your hits push 8% harder", 3, 25, Vector2(196, 210), "bubblewrap", ["magnet", "skill"], "knock", 0.08],
	"skill": ["slipper", "Second Wind", "Skills are ready 4% sooner", 4, 45, Vector2(58, 204), "fizz", ["knock", "f_speed"], "skill", 0.04],
	"jump": ["slipper", "Pogo Practice", "Jump 3% higher", 3, 20, Vector2(262, 36), "pogo", ["speed", "f_magnet", "jumps"], "jump", 0.32],
	"f_speed": ["slipper", "Heavy Landing", "Landing a hop pushes foes away", 1, 200, Vector2(38, 116), "kneepads", ["skill", "f_magnet"], "", 0.0],
	"f_magnet": ["slipper", "Come Here, All of You", "Once a minute, all the stars come to you", 1, 200, Vector2(144, 100), "vacuum", ["f_speed", "jump"], "", 0.0],
	"jumps": ["slipper", "On the Bed, Again", "1 more jump", 1, 800, Vector2(330, 22), "pogo", ["jump"], "jumps", 1.0],

	"coins": ["piggy", "Pocket Money", "+6% coins", 5, 20, Vector2(44, 134), "piggybank", ["", "luck", "skip"], "coins", 0.06],
	"luck": ["piggy", "Heads Up Penny", "+4% luck", 5, 30, Vector2(104, 48), "penny", ["coins", "f_coins", "f_banish"], "luck", 0.04],
	"skip": ["piggy", "Sleep On It", "+1 skip a night", 5, 25, Vector2(126, 216), "bookmark", ["coins", "cheap", "f_skip", "redeal"], "", 0.0],
	"cheap": ["piggy", "Good Haggler", "Chests cost 4% less", 3, 60, Vector2(262, 216), "coupon", ["skip", "f_luck"], "", 0.0],
	"purse": ["piggy", "Under the Mattress", "Start the night with 8 coins", 3, 25, Vector2(204, 12), "receipt", ["f_coins"], "", 0.0],
	"zs": ["piggy", "Interest", "Every night pays 5% more Zs", 3, 70, Vector2(292, 66), "zed", ["f_coins", "f_luck"], "", 0.0],
	"f_coins": ["piggy", "On the House", "The first chest of every place is free", 1, 240, Vector2(200, 58), "chest", ["luck", "purse", "zs"], "", 0.0],
	"f_luck": ["piggy", "Blue Ribbon", "The first chest holds something Rare", 1, 300, Vector2(332, 122), "goldstars", ["zs", "cheap"], "", 0.0],
	"f_skip": ["piggy", "Beauty Sleep", "Skipping a card also heals you", 1, 160, Vector2(196, 138), "snooze", ["skip"], "", 0.0],
	"redeal": ["piggy", "Shuffle", "+1 reroll a night", 3, 30, Vector2(52, 214), "magicball", ["skip"], "", 0.0],
	"f_banish": ["piggy", "Never Again", "+1 banish a night", 1, 220, Vector2(40, 60), "handmirror", ["luck"], "", 0.0],

	"xp": ["book", "Night School", "+4% experience", 5, 35, Vector2(160, 152), "pencil", ["", "dur", "pspeed"], "xp", 0.04],
	"dur": ["book", "Long Story", "+5% duration", 3, 30, Vector2(24, 130), "lavalamp", ["xp", "gadget"], "dur", 0.05],
	"pspeed": ["book", "Page Turner", "+5% shot speed", 3, 25, Vector2(296, 130), "crank", ["xp", "charm"], "pspeed", 0.05],
	"gadget": ["book", "Read the Manual", "Your gadget is ready 6% sooner", 3, 40, Vector2(18, 36), "loosescrew", ["dur", "f_xp"], "", 0.0],
	"charm": ["book", "Lucky Dip", "Start the night with a charm, picked by chance", 1, 260, Vector2(302, 36), "wishbone", ["pspeed", "f_xp"], "", 0.0],
	"f_xp": ["book", "Teacher's Pet", "You start every new place with a level", 1, 400, Vector2(160, 52), "blackbook", ["gadget", "charm"], "", 0.0],

	"sleeper": ["owl", "Tiptoe", "+10% damage to foes that sleep", 4, 30, Vector2(160, 20), "slippers", ["", "liar", "nap"], "", 0.0],
	"liar": ["owl", "Good Excuse", "Being caught hurts a quarter less", 2, 45, Vector2(96, 28), "handmirror", ["sleeper", "yawn"], "", 0.0],
	"nap": ["owl", "Power Nap", "Lying still heals 25% more", 3, 30, Vector2(224, 28), "teddy", ["sleeper", "back"], "", 0.0],
	"yawn": ["owl", "She Yawns First", "The moon warns you 0.5 seconds longer", 2, 40, Vector2(66, 118), "whistle", ["liar", "f_owl"], "", 0.0],
	"back": ["owl", "Back to Sleep", "Being caught does not wake the moon any further", 1, 220, Vector2(254, 118), "cheese", ["nap", "f_owl"], "", 0.0],
	"f_owl": ["owl", "Who, Me?", "Once in every place, the moon does not see you", 1, 350, Vector2(160, 104), "shades", ["yawn", "back"], "", 0.0],


	"teeth": ["monster", "Bigger Teeth", "+5% damage", 4, 45, Vector2(312, 152), "badteeth", ["", "boo", "touch"], "dmg", 0.05],
	"boo": ["monster", "Boo!", "Foes give up with 3% more of their health left", 3, 60, Vector2(228, 134), "whoopee", ["teeth", "scare", "two"], "", 0.0],
	"scare": ["monster", "Jump Scare", "The first hit on a foe does 40% more", 1, 500, Vector2(144, 134), "underbed", ["boo", "shadow"], "", 0.0],
	"touch": ["monster", "Do Not Touch", "Foes that touch you get hurt too", 3, 45, Vector2(284, 206), "hedgehog", ["teeth", "cold"], "", 0.0],
	"cold": ["monster", "Cold Hands", "+3% crit chance", 4, 45, Vector2(186, 206), "claw", ["touch", "shadow"], "crit", 0.03],
	"shadow": ["monster", "A Very Big Shadow", "+4% size", 3, 50, Vector2(80, 204), "nightmare", ["cold", "scare"], "size", 0.04],
	"two": ["monster", "There Are Two of Them", "You start the night with a second weapon", 1, 900, Vector2(186, 80), "horns", ["boo"], "", 0.0],

	"dance": ["musicbox", "Quick Little Steps", "Skills are ready 5% sooner", 4, 45, Vector2(88, 128), "redshoes", ["", "wind", "notes"], "skill", 0.05],
	"wind": ["musicbox", "Wind It Up", "+6% duration", 4, 40, Vector2(80, 218), "crank", ["dance", "trinket"], "dur", 0.06],
	"trinket": ["musicbox", "Secret Drawer", "Your gadget is ready 6% sooner", 3, 50, Vector2(186, 174), "loosescrew", ["wind", "loud"], "", 0.0],
	"loud": ["musicbox", "Louder, Please", "Your hits push 10% harder", 3, 40, Vector2(300, 212), "speaker", ["trinket", "encore"], "knock", 0.1],
	"encore": ["musicbox", "Encore", "Every skill makes your weapons 30% faster for 4 seconds", 1, 600, Vector2(286, 126), "kazoo", ["loud", "twice"], "", 0.0],
	"twice": ["musicbox", "Play It Again", "Both skills can be saved up once more", 1, 900, Vector2(262, 26), "sparebatt", ["encore"], "charges", 1.0],
	"notes": ["musicbox", "Humming Along", "+4% attack speed", 4, 50, Vector2(74, 36), "metronome", ["dance"], "haste", 0.04],

	"trot": ["horse", "Trot", "+2% speed", 4, 40, Vector2(334, 78), "rockhorse", ["", "hop", "reins"], "speed", 0.18],
	"hop": ["horse", "Over the Fence", "Jump 4% higher", 3, 30, Vector2(284, 26), "wings", ["trot", "saddle"], "jump", 0.42],
	"saddle": ["horse", "Side Saddle", "2% of all hits miss you", 3, 60, Vector2(186, 108), "pillowfort", ["hop", "gallop", "tail"], "evade", 0.02],
	"reins": ["horse", "Long Reins", "+0.8 m pickup range", 3, 35, Vector2(284, 212), "jumprope", ["trot", "sugar"], "magnet", 0.8],
	"sugar": ["horse", "Sugar Lumps", "Every level heals 4% of your health", 3, 50, Vector2(186, 226), "gumball", ["reins", "tail"], "", 0.0],
	"tail": ["horse", "Tail Wind", "+5% shot speed", 3, 40, Vector2(82, 190), "whitefeather", ["sugar", "saddle"], "pspeed", 0.05],
	"gallop": ["horse", "Full Gallop", "The faster you run, the harder you hit, up to +20%", 1, 700, Vector2(108, 110), "flipflops", ["saddle"], "", 0.0],

	"hug": ["teddy", "A Big Hug", "+12 health", 4, 40, Vector2(96, 152), "teddy", ["", "paw", "ear"], "hp", 12.0],
	"paw": ["teddy", "Hold My Paw", "+0.12 healing a second", 4, 45, Vector2(128, 204), "plasters", ["hug", "stuffing"], "regen", 0.12],
	"stuffing": ["teddy", "Extra Stuffing", "+3 armour", 4, 45, Vector2(244, 204), "starquilt", ["paw", "patch"], "armor", 3.0],
	"patch": ["teddy", "Well Patched", "A shield of 3% of your health", 3, 60, Vector2(272, 152), "oddbutton", ["stuffing", "held"], "shield", 0.03],
	"held": ["teddy", "Held Tight", "When you are badly hurt, hits hurt a third less", 1, 600, Vector2(212, 66), "nightlight", ["patch", "ear"], "", 0.0],
	"ear": ["teddy", "The Good Ear", "+4% luck", 3, 45, Vector2(132, 36), "clover", ["hug", "held", "lunch"], "luck", 0.04],
	"lunch": ["teddy", "Packed Lunch", "+15 health for every new place, all night long", 1, 800, Vector2(186, 128), "lunch", ["ear"], "", 0.0],


	"fold": ["plane", "Sharp Folds", "+6% damage", 4, 60, Vector2(178, 186), "planes", ["", "nose", "loop", "cloud"], "dmg", 0.06],
	"nose": ["plane", "Pointy Nose", "+6% shot speed", 3, 50, Vector2(330, 48), "dart", ["fold", "wing"], "pspeed", 0.06],
	"wing": ["plane", "Wide Wings", "+4% size", 4, 60, Vector2(212, 92), "wings", ["nose", "swarm"], "size", 0.04],
	"loop": ["plane", "Loop the Loop", "Shots bounce to 1 more foe", 1, 700, Vector2(50, 146), "superball", ["fold", "swarm"], "", 0.0],
	"swarm": ["plane", "One Becomes Three", "One hit in 8 splits your shot", 1, 700, Vector2(88, 78), "prism", ["wing", "loop"], "", 0.0],
	"cloud": ["plane", "Through the Clouds", "Every weapon has 1 more shot", 1, 1300, Vector2(276, 200), "magicball", ["fold"], "count", 1.0],

	"handle": ["umbrella", "Sturdy Handle", "+4 armour", 4, 55, Vector2(186, 206), "brolly", ["", "ice", "bolt"], "armor", 4.0],
	"ice": ["umbrella", "Cold Drops", "Hits chill 4% more foes", 3, 60, Vector2(96, 200), "lolly", ["handle", "dry"], "", 0.0],
	"dry": ["umbrella", "Nice and Dry", "A shield of 3% of your health", 3, 65, Vector2(62, 122), "bubblewrap", ["ice", "heat"], "shield", 0.03],
	"heat": ["umbrella", "Red Sky at Night", "Hits set 4% more foes alight", 3, 60, Vector2(116, 52), "matches", ["dry", "bang"], "", 0.0],
	"bolt": ["umbrella", "Struck Twice", "Hits throw sparks 4% more often", 3, 60, Vector2(290, 200), "thunderjar", ["handle", "gust"], "", 0.0],
	"gust": ["umbrella", "Gust", "Your hits push 10% harder", 3, 45, Vector2(312, 122), "balloon", ["bolt", "bang"], "knock", 0.1],
	"bang": ["umbrella", "The Thunder After", "One beaten foe in 10 goes off with a bang", 1, 900, Vector2(186, 20), "popcorn", ["heat", "gust"], "", 0.0],

	"pedal": ["bicycle", "Pedal", "+5% experience", 4, 60, Vector2(284, 164), "skates", ["", "basket", "chain"], "xp", 0.05],
	"basket": ["bicycle", "Three Cabbages", "+1 skip a night", 3, 40, Vector2(300, 80), "wagon", ["pedal", "bell"], "", 0.0],
	"bell": ["bicycle", "Ring Ring", "+4% attack speed", 4, 60, Vector2(236, 44), "smallbell", ["basket", "seat"], "haste", 0.04],
	"chain": ["bicycle", "Oiled Chain", "Skills are ready 5% sooner", 4, 55, Vector2(178, 168), "butterfingers", ["pedal", "wheel"], "skill", 0.05],
	"wheel": ["bicycle", "Training Wheels", "New weapons join two levels higher", 1, 700, Vector2(92, 164), "sentry", ["chain", "seat"], "", 0.0],
	"seat": ["bicycle", "A Comfy Seat", "Every night pays 5% more Zs", 3, 80, Vector2(134, 58), "zed", ["bell", "wheel", "downhill"], "", 0.0],
	"downhill": ["bicycle", "All Downhill", "You start the night with 2 more cards", 1, 1000, Vector2(72, 30), "eggtimer", ["seat"], "", 0.0],

	"arrow": ["rooster", "Follow the Arrow", "+5% luck", 4, 55, Vector2(56, 186), "pedometer", ["", "north", "tailf"], "luck", 0.05],
	"north": ["rooster", "North, Probably", "+8% coins", 4, 50, Vector2(118, 222), "seashell", ["arrow", "south"], "coins", 0.08],
	"south": ["rooster", "South, Maybe", "Chests cost 4% less", 3, 70, Vector2(256, 216), "receipt", ["north", "point"], "", 0.0],
	"point": ["rooster", "Straight to It", "Every 4th small chest holds two things", 1, 800, Vector2(318, 186), "matryoshka", ["south", "crow"], "", 0.0],
	"crow": ["rooster", "First Crow", "+12% crit damage", 3, 60, Vector2(256, 62), "cuckoo", ["point", "feather"], "critmul", 0.12],
	"feather": ["rooster", "Loose Feather", "2% of all hits miss you", 3, 70, Vector2(182, 126), "whitefeather", ["crow", "tailf"], "evade", 0.02],
	"tailf": ["rooster", "Early Bird", "You start the night with an item", 1, 1100, Vector2(84, 52), "bigchest", ["arrow", "feather"], "", 0.0],


	"song": ["whale", "Whale Song", "+6% size", 4, 75, Vector2(290, 176), "s_under", ["", "belly", "fluke"], "size", 0.06],
	"belly": ["whale", "Room for More", "+20 health", 4, 70, Vector2(180, 184), "bathplug", ["song", "smile"], "hp", 20.0],
	"smile": ["whale", "Slow Smile", "+0.2 healing a second", 3, 75, Vector2(66, 176), "tea", ["belly", "spout"], "regen", 0.2],
	"spout": ["whale", "Tidal Wave", "Every level washes away the crowd around you", 1, 900, Vector2(146, 58), "goldfish", ["smile", "giant"], "", 0.0],
	"giant": ["whale", "Too Big to Sleep", "+1% damage for every 15 health you have", 1, 1500, Vector2(240, 100), "growth", ["spout", "fluke"], "", 0.0],
	"fluke": ["whale", "Tail Slap", "+6% damage", 4, 75, Vector2(330, 74), "fish", ["song", "giant"], "dmg", 0.06],

	"band": ["crown", "Made of Cardboard", "+8% damage to bosses", 4, 75, Vector2(74, 196), "crown", ["", "gem", "point1"], "boss", 0.08],
	"gem": ["crown", "Glued-On Jewel", "+15% crit damage", 4, 70, Vector2(186, 206), "goldstars", ["band", "gem2"], "critmul", 0.15],
	"gem2": ["crown", "Another Jewel", "+4% crit chance", 3, 80, Vector2(298, 196), "disco", ["gem", "point4"], "crit", 0.04],
	"point1": ["crown", "Bow, Please", "+5% attack speed", 4, 80, Vector2(52, 62), "tophat", ["band", "point2"], "haste", 0.05],
	"point2": ["crown", "By Royal Order", "Bosses leave a second gift", 1, 1000, Vector2(136, 40), "wishbone", ["point1", "point3"], "", 0.0],
	"point3": ["crown", "Nobody Upstairs", "Bosses you meet start with a tenth less health", 1, 1100, Vector2(236, 40), "anvil", ["point2", "point4"], "", 0.0],
	"point4": ["crown", "Crown Jewels", "+6% luck", 3, 80, Vector2(320, 62), "jackpot", ["gem2", "point3"], "luck", 0.06],

	"door": ["lighthouse", "Leave a Light On", "+4% speed", 3, 80, Vector2(186, 204), "lantern", ["", "stairs", "rocks"], "speed", 0.36],
	"rocks": ["lighthouse", "Solid Rock", "+5 armour", 4, 75, Vector2(100, 216), "bedknob", ["door"], "armor", 5.0],
	"stairs": ["lighthouse", "200 Steps", "A shield of 4% of your health", 3, 70, Vector2(186, 142), "torch", ["door", "lamp"], "shield", 0.04],
	"lamp": ["lighthouse", "The Big Lamp", "+15% damage to foes that sleep", 3, 75, Vector2(186, 58), "nightlight", ["stairs", "beam", "beam2"], "", 0.0],
	"beam": ["lighthouse", "Her Turn to Look", "After the moon has looked, you hit 30% harder for 12 seconds", 1, 1100, Vector2(66, 60), "monocle", ["lamp"], "", 0.0],
	"beam2": ["lighthouse", "Old Friends", "Being caught by the moon does not hurt any more", 1, 900, Vector2(310, 60), "moonasleep", ["lamp"], "", 0.0],

	"ringk": ["key", "On a String", "+6% experience", 4, 80, Vector2(28, 122), "moonkey", ["", "eye", "eye2"], "xp", 0.06],
	"eye": ["key", "Man in the Moon", "Evolved weapons hit 10% harder", 3, 120, Vector2(104, 52), "magicball", ["ringk", "sleepk"], "", 0.0],
	"eye2": ["key", "Practised in Your Sleep", "Your first weapon starts at level 3", 1, 1000, Vector2(104, 192), "pocketwatch", ["ringk", "sleepk"], "", 0.0],
	"sleepk": ["key", "Twice Is Nice", "You can get back up a second time", 1, 1300, Vector2(182, 122), "nurse", ["eye", "eye2", "shaft"], "", 0.0],
	"shaft": ["key", "Fits Every Lock", "Chests cost 5% less", 3, 90, Vector2(266, 123), "attickey", ["sleepk", "bit"], "", 0.0],
	"bit": ["key", "The Last Page", "Every weapon has 1 more shot, and you 1 more jump", 1, 2500, Vector2(334, 176), "wishstar", ["shaft"], "count", 1.0],
}


static func page(id: String) -> int:
	for k: int in PAGES.size():
		if (PAGES[k][3] as Array).has(figure(id)):
			return k
	return 0



static func opened(k: int, mine: Dictionary) -> bool:
	return k == 0 or not Edition.demo() and opened(k - 1, mine) and count(k - 1, mine).x * 5 >= count(k - 1, mine).y * 2
static func done(k: int, mine: Dictionary) -> bool:
	return (PAGES[k][3] as Array).all(func(f: String) -> bool: return of(f).all(func(id: String) -> bool: return int(mine.get(id, 0)) >= steps(id)))

static func count(k: int, mine: Dictionary) -> Vector2i:
	var n: = Vector2i.ZERO
	for f: String in PAGES[k][3]:
		for id: String in of(f):
			n += Vector2i(mini(int(mine.get(id, 0)), steps(id)), steps(id))
	return n


static func has(id: String) -> bool:
	return ALL.has(id)
static func figure(id: String) -> String:
	return ALL[id][0]
static func steps(id: String) -> int:
	return ALL[id][3]
static func place(id: String) -> Vector2:
	return (FIGURES[ALL[id][0]][1] as Vector2) + (ALL[id][5] as Vector2)



static func price(id: String, have: int) -> int:
	return -1 if have >= steps(id) else roundi(int(ALL[id][4]) * (1.0 + 0.5 * have) * (0.6 if page(id) == 0 else 0.8) / 5.0) * 5

static func price_then(id: String, have: int) -> int:
	return int(ALL[id][4]) * (1 + have)



static func open(id: String, mine: Dictionary) -> bool:
	return not (Edition.demo() and not DEMO.has(figure(id))) and opened(page(id), mine) and (ALL[id][7] as Array).any(func(o: String) -> bool: return o.is_empty() or int(mine.get(o, 0)) > 0)


static func of(fig: String) -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return ALL[id][0] == fig)



static func lit(fig: String, mine: Dictionary) -> float:
	var n: float = 0.0
	for id: String in of(fig):
		n += float(mine.get(id, 0)) / steps(id)
	return n / of(fig).size()



static func spent(mine: Dictionary) -> int:
	var sum: int = 0
	for id: String in mine:
		if has(id):
			for k: int in mini(int(mine[id]), steps(id)):
				sum += price(id, k)
	return sum



static func over_paid(mine: Dictionary) -> int:
	var sum: int = - spent(mine)
	for id: String in mine:
		if has(id):
			for k: int in mini(int(mine[id]), steps(id)):
				sum += price_then(id, k)
	return maxi(0, sum)



static func old_money(perks: Dictionary) -> int:
	var sum: int = 0
	for id: String in perks:
		var first: int = {"hp": 20, "dmg": 30, "haste": 30, "speed": 20, "regen": 25, "magnet": 15, "xp": 35, "coins": 20, "luck": 30, "skip": 25, "reroll": 25}.get(id, 0)
		for k: int in mini(int(perks[id]), 5):
			sum += first * (1 + 2 * k)
	return sum
