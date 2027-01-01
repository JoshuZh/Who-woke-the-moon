class_name Db
extends RefCounted


const RARITY: PackedStringArray = ["Common", "Uncommon", "Rare", "Legendary", "Relic", "Bargain", "Blessing"]
const RARITY_COLOR: PackedColorArray = [Color("e8e4f5"), Color("6fe07a"), Color("58b4ff"), Color("ffb52e"), Color("d58aff"), Color("ff4f62"), Color("d9f6ff")]
const RELIC: int = 4
const DEVIL: int = 5
const ANGEL: int = 6
const MOODS: PackedStringArray = ["Dozing", "Drowsy", "Grumpy", "Cranky", "Awake", "Wide awake", "Livid", "Lunatic"]
const MOOD_MIN: float = 2.6



const ODDS: Dictionary = {"butterfingers": 0.25, "popcorn": 0.1, "jumper": 0.1, "lolly": 0.12, "prism": 0.15, "pepper": 0.15, "lightsleep": 0.18}
const BASE: Dictionary = {"dmg": 1.0, "haste": 1.0, "size": 1.0, "count": 0.0, "pspeed": 1.0, "dur": 1.0, "crit": 0.05, "critmul": 2.0, "magnet": 4.0, "armor": 0.0, "hp": 100.0, "regen": 0.3,
	"luck": 0.0, "speed": 9.0, "jumps": 1.0, "jump": 10.5, "xp": 1.0, "coins": 1.0, "knock": 1.0, "leech": 0.0, "evade": 0.0, "thorns": 0.0, "shield": 0.0, "boss": 1.0, "skill": 1.0, "moon": 1.0, "charges": 0.0}

const HEROES: Array[Dictionary] = [
	{"id": "goose", "name": "Dennis", "what": "A goose. Loud.", "weapon": "honk", "cost": 0, "stats": {"jumps": 1.0, "speed": 0.7, "hp": 45.0, "armor": 4.0}, "perk": "One extra jump. Hold jump to glide. You can't be hit during Big Flap.",
		"skill": "Big Flap", "skill_what": "Shoot up and forward, and blow away everything below.", "skill2": "Fresh Loaf", "skill2_what": "Throw a loaf of bread. Foes run to it, and then it explodes.", "cd2": 12.0, "cd": 6.0, "color": Color("fbf7ee")},
	{"id": "knight", "name": "Sir Clank", "what": "The armour is a bucket.", "weapon": "spoon", "cost": 0, "stats": {"armor": 12.0, "hp": 30.0, "speed": -0.5}, "perk": "More health and armour.",
		"skill": "Bucket Charge", "skill_what": "Charge through the crowd. Nothing hurts you on the way.", "skill2": "Bucket Toss", "skill2_what": "Throw your bucket through the crowd. It comes back.", "cd2": 5.0, "cd": 7.0, "color": Color("9fb0d4")},
	{"id": "frog", "name": "Croak", "what": "A frog. Always too loud.", "weapon": "bass", "cost": 120, "stats": {"jump": 3.0, "dur": 0.1, "hp": 40.0, "armor": 4.0}, "perk": "Jumps higher, and landing hurts what is under you.",
		"skill": "Stage Dive", "skill_what": "Leap, then slam down on the crowd.", "skill2": "Tongue Tied", "skill2_what": "Your tongue grabs what you look at and pulls you there.", "cd2": 4.5, "cd": 7.0, "color": Color("57c45e")},
	{"id": "nan", "name": "Nan", "what": "You woke her up. Bad idea.", "weapon": "needles", "cost": 260, "dare": "MOON_5", "stats": {"regen": 0.6, "luck": 0.15, "speed": -0.4, "hp": 25.0, "armor": 4.0}, "perk": "Heals over time, and finds better things.",
		"skill": "Quilt Fort", "skill_what": "A dome that stops shots, slows foes and heals you.", "skill2": "Hush Now", "skill2_what": "Everything in front of you falls asleep for 3 seconds.", "cd2": 11.0, "cd": 14.0, "color": Color("7a4fb8")},
	{"id": "raccoon", "name": "Fuse", "what": "A raccoon with stolen fireworks.", "weapon": "crackers", "cost": 420, "stats": {"coins": 0.35, "crit": 0.05, "hp": 60.0, "armor": 4.0, "dmg": 0.1}, "perk": "More coins, more crits.",
		"skill": "Short Fuse", "skill_what": "Dash, and leave explosions behind you.", "skill2": "Bin Day", "skill2_what": "Throw a bin full of fireworks. Stand close and it launches you too.", "cd2": 6.0, "cd": 8.0, "color": Color("ff5a36")},
	{"id": "fish", "name": "Captain Gil", "what": "The first fish on the moon.", "weapon": "bubble", "cost": 600, "stats": {"size": 0.1, "haste": 0.05, "hp": 55.0, "armor": 6.0}, "perk": "Everything is a bit bigger and faster.",
		"skill": "Whirlpool", "skill_what": "Throw a ball of water that pulls foes in, then bursts.", "skill2": "Jet Stream", "skill2_what": "Surf forward on a wave that washes foes away.", "cd2": 9.0, "cd": 10.0, "color": Color("ff7a1e")},
	{"id": "sloth", "name": "Monday", "what": "A sloth. Would rather not.", "weapon": "mousetrap", "cost": 700, "dare": "MOON_60", "stats": {"hp": 45.0, "speed": -1.0, "dmg": 0.18}, "perk": "Slow, hard to hurt, and hits harder than anybody.",
		"skill": "Five Minutes", "skill_what": "Take a nap: you heal and nothing can hurt you. Then you wake up with a huge yawn. Jump to wake up early.", "skill2": "Pillow Ride", "skill2_what": "Ride a giant pillow through the crowd. When you get off, it keeps rolling.", "cd2": 7.0, "cd": 13.0, "color": Color("5fc9b8")},
	{"id": "mole", "name": "Dot", "what": "A mole. Digs first, asks later.", "weapon": "torch", "cost": 850, "dare": "MOONCHEST", "stats": {"crit": 0.08, "luck": 0.1, "speed": 0.2, "hp": 25.0, "armor": 4.0}, "perk": "More crits, and a nose for good things.",
		"skill": "Dig Down", "skill_what": "Dig under the ground, where nothing can hurt you, and burst out again. Jump to come up early.", "skill2": "Row of Molehills", "skill2_what": "Seven molehills explode in a row and throw foes into the air.", "cd2": 6.0, "cd": 8.0, "color": Color("ff7fa0")},
	{"id": "octo", "name": "Octavia", "what": "An octopus. She is the whole band.", "weapon": "cymbals", "cost": 1000, "dare": "EVOLVE_4", "stats": {"haste": 0.08, "magnet": 3.0, "hp": 20.0, "armor": 4.0}, "perk": "Eight arms: faster attacks, and picks things up from further away.",
		"skill": "Ink Cloud", "skill_what": "Dash away and leave a cloud of ink. Foes inside cannot see and stand still.", "skill2": "Eight Slaps", "skill2_what": "Eight quick slaps in front of you. The last one sends foes flying.", "cd2": 6.0, "cd": 9.0, "color": Color("f0568a")},
	{"id": "bill", "name": "Bill", "what": "A cuckoo. Left the clock to become a cowboy.", "weapon": "popgun", "cost": 300, "dare": "THIEF_3", "stats": {"crit": 0.08, "hp": 20.0, "armor": 6.0, "pspeed": 0.15}, "perk": "You aim: hold {fire} and all you carry fires where you point. You hit 30% harder while you aim, and up to 130% harder if you keep hitting.",
		"skill": "High Noon", "skill_what": "Look at foes to mark them. Then he shoots them all at once. A moment of safety as you draw.", "skill2": "Trick Shot", "skill2_what": "A cork that jumps from foe to foe. Ready again twice as fast if you hit somebody.", "cd2": 5.0, "cd": 12.0, "color": Color("58aede")},
	{"id": "bruno", "name": "Bruno", "what": "A retired boxer. He likes being hit.", "weapon": "mitts", "cost": 400, "stats": {"hp": 75.0, "armor": 8.0, "speed": -0.6, "regen": 0.4}, "perk": "Hits hurt him 40% less. Every hit makes him angrier: up to +165% damage.",
		"skill": "Give It Back", "skill_what": "One huge punch with all his anger. The angrier he is, the bigger it gets, and the more it heals him.", "skill2": "Is That All?", "skill2_what": "For 3 seconds he pulls foes in, hits hardly hurt him, and every one makes him twice as angry.", "cd2": 13.0, "cd": 5.0, "color": Color("d8283c")},
	{"id": "toot", "name": "Toot", "what": "A night train without brakes.", "weapon": "kettle", "cost": 800, "stats": {"speed": 0.6, "hp": 10.0, "jumps": 0.0}, "perk": "Never stops. Beaten foes become wagons that run others over. Drive a circle and touch your last wagon to crush everybody inside. Big hits break a wagon and hurt less.",
		"skill": "Full Steam", "skill_what": "3 seconds at top speed. Nothing hurts you, and the whole train hits three times as hard.", "skill2": "Uncouple", "skill2_what": "Half of your wagons drive off, find foes, and explode.", "cd2": 7.0, "cd": 10.0, "color": Color("5a78f0")},
	{"id": "ben", "name": "Benedict", "what": "An egg. Very brave, very breakable.", "weapon": "planes", "cost": 900, "stats": {"speed": 0.8, "luck": 0.1}, "perk": "He has four shells, and every hit breaks one. One grows back after 11 seconds unhurt, and beating foes mends them too. Extra health becomes damage. Near misses make him braver: up to +175% damage, until he is hit.",
		"skill": "Roll Out", "skill_what": "Roll through everybody. Nothing can break you, and it makes you braver.", "skill2": "Sunny Side Up", "skill2_what": "A giant fried egg on the ground. It burns foes and slows them.", "cd2": 8.0, "cd": 6.0, "color": Color("ffcf6a")},
	{"id": "shep", "name": "Shep", "what": "A sheepdog. Cannot see a thing, has never lost a sheep.", "weapon": "wool", "cost": 500, "stats": {"hp": 40.0, "speed": 0.4, "magnet": 1.0}, "perk": "Starts with 6 lambs. Beaten foes turn into lambs, up to 24. They follow him and headbutt whatever comes close.",
		"skill": "Off You Go", "skill_what": "The whole flock charges where you look, straight through the crowd.", "skill2": "Round Up", "skill2_what": "The flock circles you for 4 seconds, stops shots and keeps foes away.", "cd2": 11.0, "cd": 7.0, "color": Color("506a98")},
	{"id": "wick", "name": "Wick", "what": "A candle. Has one night left and plans to use it.", "weapon": "disco", "cost": 950, "stats": {"haste": 0.05, "speed": 0.3, "hp": 20.0}, "perk": "He melts. The less health he has, the smaller he gets and the harder he hits: up to +75%. Beating foes gives him wax back.",
		"skill": "Flare Up", "skill_what": "Burn a bit of your own health for a huge burst of fire. It never takes your last bit of health.", "skill2": "Blown Out", "skill2_what": "Turn into smoke: nothing can touch you. Then you light up again with a bang.", "cd2": 8.0, "cd": 4.0, "color": Color("ffb84a")},
	{"id": "tuck", "name": "Tuck", "what": "A tortoise in a quilt. In no hurry, and in everybody's way.", "weapon": "marble", "cost": 350, "stats": {"hp": 65.0, "armor": 8.0, "regen": 0.4, "speed": -0.8}, "perk": "He walks right into foes: bites do less than half the harm, and he shoves them aside. Bump into enough of them and his quilt bursts, throws them back and heals him. His weapons do 25% less.",
		"skill": "Loose Shell", "skill_what": "Head in, and off he spins. He bounces from foe to foe and off walls, faster and harder every time. You can steer.", "skill2": "Tucked In", "skill2_what": "Inside the shell for 2.5 seconds. Hits hurt a third less, and shots bounce back. Then out he pops and they all fly.", "cd2": 12.0, "cd": 6.0, "color": Color("62b070")},
]

enum Mv {CHASE, HOP, DASH, RANGED, EXPLODE, FLY, FLYRANGED, CASTER, BOSS, ROLLER, SWOOP, LEAP, BURROW, CIRCLE, STATUE, BOMBER}
const FOES: Array[Dictionary] = [
	{"id": "sheep", "name": "Counting Sheep", "move": Mv.CHASE, "hp": 12.0, "speed": 4.6, "dmg": 7.0, "radius": 0.45, "height": 1.0, "xp": 1.0, "cost": 1.0, "blood": Color("fffaf0"), "bounce": 0.1},
	{"id": "bones", "name": "Bones in Bed", "move": Mv.CHASE, "hp": 8.0, "speed": 7.0, "dmg": 5.0, "radius": 0.45, "height": 1.1, "xp": 1.0, "cost": 1.0, "blood": Color("f2e8cc"), "stride": 7.0, "bounce": 0.05},
	{"id": "ghost", "name": "Pillowcase Ghost", "move": Mv.HOP, "hp": 20.0, "speed": 5.4, "dmg": 9.0, "radius": 0.45, "height": 0.8, "xp": 2.0, "cost": 1.6, "every": 0.9, "blood": Color("dfe8ff"), "bounce": 0.03},
	{"id": "clock", "name": "Alarm Clock", "move": Mv.EXPLODE, "hp": 16.0, "speed": 6.2, "dmg": 13.0, "radius": 0.4, "height": 1.1, "xp": 2.0, "cost": 2.2, "blood": Color("f7c23c"), "stride": 8.0, "bounce": 0.08},
	{"id": "bat", "name": "Belfry Bat", "move": Mv.FLY, "hp": 10.0, "speed": 6.4, "dmg": 6.0, "radius": 0.5, "height": 0.6, "xp": 1.0, "cost": 1.3, "fly": 1.3, "blood": Color("a37df0"), "bounce": 0.03},
	{"id": "owl", "name": "Night Owl", "move": Mv.FLYRANGED, "hp": 32.0, "speed": 5.0, "dmg": 9.0, "radius": 0.5, "height": 1.2, "xp": 4.0, "cost": 4.0, "fly": 4.5, "range": 17.0, "every": 3.4, "shot_speed": 13.0, "bolt": 0, "blood": Color("8a6242"), "bounce": 0.03},
	{"id": "tooth", "name": "Loose Tooth", "move": Mv.DASH, "hp": 38.0, "speed": 5.2, "dmg": 13.0, "radius": 0.5, "height": 0.8, "xp": 4.0, "cost": 3.5, "range": 10.0, "every": 3.0, "blood": Color("f0567a"), "bounce": 0.05},
	{"id": "teddy", "name": "Unloved Teddy", "move": Mv.CHASE, "hp": 170.0, "speed": 3.6, "dmg": 20.0, "radius": 0.75, "height": 2.0, "xp": 12.0, "cost": 11.0, "mass": 4.0, "blood": Color("8fae4a"), "stride": 3.4, "bounce": 0.07},
	{"id": "candle", "name": "Night Light", "move": Mv.RANGED, "hp": 30.0, "speed": 4.0, "dmg": 9.0, "radius": 0.4, "height": 1.2, "xp": 3.0, "cost": 3.2, "range": 15.0, "every": 3.2, "shot_speed": 12.0, "bolt": 1, "burst": 3, "blood": Color("ffae2e"), "bounce": 0.08},
	{"id": "snail", "name": "Slumber Snail", "move": Mv.CHASE, "hp": 120.0, "speed": 2.8, "dmg": 16.0, "radius": 0.7, "height": 1.2, "xp": 8.0, "cost": 7.0, "mass": 5.0, "blood": Color("8fd88a"), "bounce": 0.0, "trail": 4},
	{"id": "eyeling", "name": "Peeper", "move": Mv.RANGED, "hp": 44.0, "speed": 4.6, "dmg": 12.0, "radius": 0.45, "height": 1.1, "xp": 5.0, "cost": 4.5, "range": 20.0, "every": 2.8, "shot_speed": 19.0, "bolt": 2, "blood": Color("fff6ec"), "bounce": 0.12},
	{"id": "sandman", "name": "Sandman", "move": Mv.CASTER, "hp": 80.0, "speed": 3.8, "dmg": 16.0, "radius": 0.5, "height": 1.8, "xp": 9.0, "cost": 7.0, "range": 19.0, "every": 4.0, "bolt": 1, "blood": Color("e8b64c"), "bounce": 0.03},
	{"id": "baaron", "name": "The Baaron", "title": "Count of the Counting Sheep", "move": Mv.BOSS, "hp": 2600.0, "speed": 7.0, "dmg": 22.0, "radius": 1.6, "height": 3.8, "xp": 14.0, "cost": 0.0, "mass": 99.0, "blood": Color("f3f1fb"), "stride": 1.6, "bounce": 0.04},
	{"id": "bedthing", "name": "The Thing Under the Bed", "title": "It was real all along", "move": Mv.BOSS, "hp": 4200.0, "speed": 6.0, "dmg": 26.0, "radius": 2.2, "height": 3.4, "xp": 18.0, "cost": 0.0, "mass": 99.0, "blood": Color("5a3f94"), "stride": 1.4, "bounce": 0.03},
	{"id": "oldtock", "name": "Old Tock", "title": "Past your bedtime", "move": Mv.BOSS, "hp": 6200.0, "speed": 4.6, "dmg": 30.0, "radius": 1.5, "height": 6.4, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("e8b64c"), "stride": 1.6, "bounce": 0.04},
	{"id": "moon", "name": "The Moon", "title": "Who woke me?", "move": Mv.BOSS, "hp": 16000.0, "speed": 6.0, "dmg": 34.0, "radius": 2.9, "height": 9.0, "xp": 30.0, "cost": 0.0, "mass": 99.0, "skin": 0.009, "blood": Color("f7e6a8"), "stride": 0.5, "bounce": 0.0},
	{"id": "jack", "name": "Jack", "title": "He is not allowed out of the box", "move": Mv.BOSS, "hp": 4600.0, "speed": 5.0, "dmg": 26.0, "radius": 1.8, "height": 5.6, "xp": 18.0, "cost": 0.0, "mass": 99.0, "blood": Color("ff5a78"), "stride": 1.6, "bounce": 0.03},
	{"id": "leftovers", "name": "The Leftovers", "title": "Best before: a long time ago", "move": Mv.BOSS, "hp": 6600.0, "speed": 5.4, "dmg": 30.0, "radius": 1.8, "height": 5.4, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("8fd03a"), "stride": 1.5, "bounce": 0.05},
	{"id": "catcher", "name": "The Dream Catcher", "title": "It catches the good ones too", "move": Mv.BOSS, "hp": 25000.0, "speed": 6.5, "dmg": 34.0, "radius": 2.2, "height": 6.6, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("f4e4ff"), "stride": 0.8, "bounce": 0.02},
	{"id": "oddsock", "name": "The Odd Sock", "title": "Nobody ever found the other one", "move": Mv.BOSS, "hp": 25000.0, "speed": 9.0, "dmg": 34.0, "radius": 1.7, "height": 5.6, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("b07af0"), "stride": 1.2, "bounce": 0.0},
	{"id": "sun", "name": "The Sun", "title": "Rise and shine", "move": Mv.BOSS, "hp": 48000.0, "speed": 6.5, "dmg": 38.0, "radius": 3.0, "height": 9.4, "xp": 50.0, "cost": 0.0, "mass": 99.0, "skin": 0.006, "blood": Color("ffd23e"), "stride": 0.5, "bounce": 0.0},
	{"id": "tin", "name": "Tin Drummer", "move": Mv.RANGED, "hp": 34.0, "speed": 4.4, "dmg": 9.0, "radius": 0.45, "height": 1.3, "xp": 4.0, "cost": 3.4, "range": 14.0, "every": 3.8, "shot_speed": 11.0, "bolt": 4, "burst": 3, "blood": Color("e23a4a"), "stride": 7.0, "bounce": 0.1, "drill": 1},
	{"id": "toast", "name": "Jammy Toast", "move": Mv.HOP, "hp": 34.0, "speed": 6.4, "dmg": 11.0, "radius": 0.45, "height": 1.1, "xp": 3.0, "cost": 2.2, "every": 0.8, "blood": Color("e02a50"), "bounce": 0.05},
	{"id": "puff", "name": "Grumpy Cloud", "move": Mv.BOMBER, "hp": 46.0, "speed": 5.4, "dmg": 11.0, "radius": 0.6, "height": 1.0, "xp": 5.0, "cost": 4.0, "fly": 4.4, "range": 15.0, "every": 3.0, "shot_speed": 14.0, "bolt": 4, "blood": Color("ffffff"), "bounce": 0.02},
	{"id": "socky", "name": "Lost Sock", "move": Mv.DASH, "hp": 48.0, "speed": 5.8, "dmg": 14.0, "radius": 0.5, "height": 0.9, "xp": 4.0, "cost": 3.4, "range": 11.0, "every": 2.7, "blood": Color("8a4fd0"), "bounce": 0.06},
	{"id": "mug", "name": "First Coffee", "move": Mv.EXPLODE, "hp": 44.0, "speed": 7.4, "dmg": 17.0, "radius": 0.45, "height": 1.2, "xp": 4.0, "cost": 3.0, "blood": Color("8a4a2a"), "stride": 8.0, "bounce": 0.09},
	{"id": "kite", "name": "Runaway Kite", "move": Mv.FLY, "hp": 11.0, "speed": 7.4, "dmg": 6.0, "radius": 0.5, "height": 0.9, "xp": 1.0, "cost": 1.4, "fly": 1.6, "bounce": 0.03, "blood": Color("ffd23e")},
	{"id": "bunny", "name": "Dust Bunny", "move": Mv.BURROW, "hp": 15.0, "speed": 7.2, "dmg": 6.0, "radius": 0.42, "height": 0.9, "xp": 1.0, "cost": 1.3, "every": 2.2, "bounce": 0.05, "blood": Color("b8a8cc")},
	{"id": "carpet", "name": "Flying Bath Mat", "move": Mv.FLYRANGED, "hp": 36.0, "speed": 6.0, "dmg": 10.0, "radius": 0.6, "height": 0.7, "xp": 4.0, "cost": 3.8, "fly": 3.4, "range": 15.0, "every": 3.2, "shot_speed": 13.0, "bolt": 0, "burst": 3, "bounce": 0.02, "blood": Color("d8304a")},
	{"id": "firefly", "name": "Fat Firefly", "move": Mv.FLYRANGED, "hp": 24.0, "speed": 5.8, "dmg": 8.0, "radius": 0.42, "height": 0.8, "xp": 3.0, "cost": 2.6, "fly": 2.8, "range": 13.0, "every": 2.8, "shot_speed": 12.0, "bolt": 4, "bounce": 0.03, "blood": Color("d8ff5a")},
	{"id": "saucer", "name": "Little Visitor", "move": Mv.BOMBER, "hp": 56.0, "speed": 6.6, "dmg": 13.0, "radius": 0.6, "height": 0.8, "xp": 6.0, "cost": 5.0, "fly": 5.0, "range": 18.0, "every": 3.0, "shot_speed": 17.0, "bolt": 10, "burst": 3, "bounce": 0.01, "blood": Color("5ff0b8")},
	{"id": "plane", "name": "Paper Plane", "move": Mv.SWOOP, "hp": 20.0, "speed": 9.4, "dmg": 9.0, "radius": 0.45, "height": 0.6, "xp": 2.0, "cost": 1.9, "fly": 4.4, "bounce": 0.01, "blood": Color("fffdf4"), "range": 15.0, "every": 3.4},
	{"id": "flytoast", "name": "Flying Toaster", "move": Mv.FLYRANGED, "hp": 52.0, "speed": 5.0, "dmg": 12.0, "radius": 0.5, "height": 0.8, "xp": 5.0, "cost": 4.2, "fly": 3.6, "range": 15.0, "every": 3.0, "shot_speed": 13.0, "bolt": 1, "burst": 3, "bounce": 0.03, "blood": Color("c8d0e4")},
	{"id": "pig", "name": "Pig in the Sky", "move": Mv.FLY, "hp": 130.0, "speed": 5.2, "dmg": 18.0, "radius": 0.7, "height": 1.1, "xp": 8.0, "cost": 7.0, "fly": 1.2, "mass": 3.0, "bounce": 0.04, "blood": Color("ff9ab8")},
	{"id": "moth", "name": "Jumper Moth", "move": Mv.CIRCLE, "hp": 26.0, "speed": 7.8, "dmg": 9.0, "radius": 0.5, "height": 0.7, "xp": 2.0, "cost": 1.8, "fly": 1.5, "bounce": 0.03, "blood": Color("d8b088"), "range": 10.0, "every": 7.0},
	{"id": "earlybird", "name": "Early Bird", "move": Mv.SWOOP, "hp": 40.0, "speed": 10.0, "dmg": 13.0, "radius": 0.45, "height": 0.9, "xp": 3.0, "cost": 2.6, "fly": 4.6, "bounce": 0.03, "blood": Color("2f8fe8"), "range": 14.0, "every": 2.8},
	{"id": "duck", "name": "Rubber Duck", "move": Mv.HOP, "hp": 26.0, "speed": 5.8, "dmg": 9.0, "radius": 0.5, "height": 1.0, "xp": 2.0, "cost": 1.8, "every": 0.8, "bounce": 0.06, "blood": Color("ffcf2e")},
	{"id": "soap", "name": "Slippery Soap", "move": Mv.DASH, "hp": 34.0, "speed": 5.6, "dmg": 12.0, "radius": 0.45, "height": 0.7, "xp": 4.0, "cost": 3.0, "range": 12.0, "every": 2.4, "bounce": 0.03, "blood": Color("ff8ac8")},
	{"id": "bubblefish", "name": "Bubble Fish", "move": Mv.FLYRANGED, "hp": 34.0, "speed": 5.0, "dmg": 10.0, "radius": 0.5, "height": 1.0, "xp": 4.0, "cost": 3.6, "fly": 3.0, "range": 14.0, "every": 3.2, "shot_speed": 9.0, "bolt": 2, "burst": 3, "bounce": 0.02, "blood": Color("9ff0ff")},
	{"id": "spider", "name": "Sock Spider", "move": Mv.LEAP, "hp": 34.0, "speed": 8.6, "dmg": 10.0, "radius": 0.5, "height": 0.8, "xp": 2.0, "cost": 2.2, "stride": 8.0, "bounce": 0.03, "blood": Color("4a2a7a"), "range": 10.0, "every": 2.2, "bolt": 5},
	{"id": "portrait", "name": "Great-Grandfather", "move": Mv.FLYRANGED, "hp": 60.0, "speed": 5.0, "dmg": 13.0, "radius": 0.5, "height": 1.1, "xp": 6.0, "cost": 4.8, "fly": 2.8, "range": 17.0, "every": 3.4, "shot_speed": 16.0, "bolt": 5, "bounce": 0.02, "blood": Color("ffc83a")},
	{"id": "snowman", "name": "Snow Bully", "move": Mv.RANGED, "hp": 46.0, "speed": 4.4, "dmg": 12.0, "radius": 0.5, "height": 1.6, "xp": 4.0, "cost": 3.6, "range": 16.0, "every": 3.0, "shot_speed": 14.0, "bolt": 2, "burst": 3, "stride": 5.0, "bounce": 0.1, "blood": Color("ffffff")},
	{"id": "penguin", "name": "Sliding Penguin", "move": Mv.ROLLER, "hp": 44.0, "speed": 5.6, "dmg": 14.0, "radius": 0.45, "height": 1.2, "xp": 4.0, "cost": 3.4, "range": 15.0, "every": 2.6, "stride": 9.0, "bounce": 0.12, "blood": Color("28336a")},
	{"id": "flake", "name": "Unique Snowflake", "move": Mv.CIRCLE, "hp": 28.0, "speed": 7.0, "dmg": 10.0, "radius": 0.5, "height": 1.0, "xp": 2.0, "cost": 1.9, "fly": 1.5, "bounce": 0.02, "blood": Color("cdeeff"), "range": 11.0, "every": 8.0},
	{"id": "scarecrow", "name": "The Scarecrow", "title": "The crows work for him now", "move": Mv.BOSS, "hp": 2600.0, "speed": 6.2, "dmg": 22.0, "radius": 1.5, "height": 5.4, "xp": 14.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("ffd45a"), "stride": 1.5, "bounce": 0.03},
	{"id": "hotbottle", "name": "The Hot Water Bottle", "title": "It has started to leak", "move": Mv.BOSS, "hp": 4200.0, "speed": 5.6, "dmg": 26.0, "radius": 1.7, "height": 5.0, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("ff8a6a"), "stride": 1.5, "bounce": 0.03},
	{"id": "toadlamp", "name": "Mother Toadlight", "title": "She left a light on for you", "move": Mv.BOSS, "hp": 6200.0, "speed": 5.4, "dmg": 30.0, "radius": 2.1, "height": 4.2, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("4fc07a"), "stride": 1.5, "bounce": 0.03},
	{"id": "matryoshka", "name": "Grandmatryoshka", "title": "There is always another one inside", "move": Mv.BOSS, "hp": 4600.0, "speed": 5.2, "dmg": 26.0, "radius": 1.7, "height": 5.4, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("e8304a"), "stride": 1.5, "bounce": 0.03},
	{"id": "bigkettle", "name": "The Kettle", "title": "Do not let it boil", "move": Mv.BOSS, "hp": 6600.0, "speed": 5.6, "dmg": 30.0, "radius": 1.9, "height": 4.8, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("e8483a"), "stride": 1.5, "bounce": 0.03},
	{"id": "stork", "name": "The Stork", "title": "Express delivery. No returns", "move": Mv.BOSS, "hp": 25000.0, "speed": 8.0, "dmg": 34.0, "radius": 1.8, "height": 6.2, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("fdfbff"), "stride": 0.9, "bounce": 0.03},
	{"id": "grandmoth", "name": "The Great Moth", "title": "It ate the rest of the jumper", "move": Mv.BOSS, "hp": 25000.0, "speed": 7.6, "dmg": 34.0, "radius": 1.9, "height": 5.0, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("d8a878"), "stride": 0.8, "bounce": 0.03},
	{"id": "duke", "name": "The Rubber Duke", "title": "One does not squeak at one", "move": Mv.BOSS, "hp": 4600.0, "speed": 6.0, "dmg": 26.0, "radius": 2.2, "height": 5.4, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("ffcf2e"), "stride": 1.5, "bounce": 0.03},
	{"id": "crabtaps", "name": "Hot and Cold", "title": "Never in between", "move": Mv.BOSS, "hp": 4600.0, "speed": 6.4, "dmg": 26.0, "radius": 2.3, "height": 4.4, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("9ff0ff"), "stride": 1.5, "bounce": 0.03},
	{"id": "wardrobe", "name": "The Wardrobe", "title": "There is something in it", "move": Mv.BOSS, "hp": 6600.0, "speed": 5.0, "dmg": 30.0, "radius": 1.9, "height": 5.8, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("a8623a"), "stride": 1.5, "bounce": 0.03},
	{"id": "rockhorse", "name": "Old Rocker", "title": "Nobody has ridden him for sixty years", "move": Mv.BOSS, "hp": 6600.0, "speed": 7.6, "dmg": 30.0, "radius": 1.8, "height": 5.0, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("f4ecff"), "stride": 1.5, "bounce": 0.03},
	{"id": "nutcracker", "name": "The Nutcracker", "title": "He has cracked worse than you", "move": Mv.BOSS, "hp": 25000.0, "speed": 6.6, "dmg": 34.0, "radius": 1.6, "height": 7.0, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("e23a4a"), "stride": 1.5, "bounce": 0.03},
	{"id": "yeti", "name": "The Yeti", "title": "He was asleep too, you know", "move": Mv.BOSS, "hp": 25000.0, "speed": 6.6, "dmg": 34.0, "radius": 2.1, "height": 5.6, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("cfe4ff"), "stride": 1.5, "bounce": 0.03},
	{"id": "goldfish", "name": "Prize Goldfish", "move": Mv.FLYRANGED, "hp": 32.0, "speed": 5.4, "dmg": 10.0, "radius": 0.45, "height": 1.2, "xp": 4.0, "cost": 3.4, "fly": 3.0, "range": 14.0, "every": 3.0, "shot_speed": 11.0, "bolt": 2, "burst": 3, "bounce": 0.03, "blood": Color("ff8a3a")},
	{"id": "popbox", "name": "Angry Popcorn", "move": Mv.CHASE, "hp": 30.0, "speed": 6.8, "dmg": 10.0, "radius": 0.45, "height": 1.1, "xp": 2.0, "cost": 2.0, "stride": 8.0, "bounce": 0.12, "blood": Color("fff0c0")},
	{"id": "flybook", "name": "Overdue Book", "move": Mv.SWOOP, "hp": 34.0, "speed": 8.6, "dmg": 11.0, "radius": 0.55, "height": 0.6, "xp": 2.0, "cost": 2.2, "fly": 4.2, "bounce": 0.02, "blood": Color("f4e4c0"), "range": 13.0, "every": 3.2},
	{"id": "inkblot", "name": "Ink Blot", "move": Mv.LEAP, "hp": 44.0, "speed": 6.8, "dmg": 13.0, "radius": 0.5, "height": 0.8, "xp": 3.0, "cost": 2.6, "every": 2.4, "bounce": 0.08, "blood": Color("3a4ae0"), "range": 9.0, "bolt": 2},
	{"id": "grabber", "name": "Grabby Hand", "move": Mv.BURROW, "hp": 60.0, "speed": 7.2, "dmg": 13.0, "radius": 0.55, "height": 0.9, "xp": 4.0, "cost": 3.4, "range": 12.0, "every": 2.0, "stride": 9.0, "bounce": 0.03, "blood": Color("7a4ad8")},
	{"id": "claw", "name": "The Claw", "title": "Everybody is a winner", "move": Mv.BOSS, "hp": 6600.0, "speed": 5.6, "dmg": 30.0, "radius": 2.0, "height": 6.2, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("ff7ac0"), "stride": 1.5, "bounce": 0.03},
	{"id": "librarian", "name": "The Night Librarian", "title": "Shhhh", "move": Mv.BOSS, "hp": 25000.0, "speed": 6.4, "dmg": 34.0, "radius": 1.7, "height": 7.4, "xp": 34.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("4a8a7a"), "stride": 1.5, "bounce": 0.03},
	{"id": "underbed", "name": "The Other One", "title": "You only ever looked under the front", "move": Mv.BOSS, "hp": 40000.0, "speed": 7.0, "dmg": 38.0, "radius": 2.9, "height": 6.4, "xp": 45.0, "cost": 0.0, "mass": 99.0, "skin": 0.006, "blood": Color("6a3ad0"), "stride": 1.2, "bounce": 0.03},
	{"id": "ram", "name": "Headbutt Ram", "move": Mv.DASH, "hp": 44.0, "speed": 5.4, "dmg": 12.0, "radius": 0.55, "height": 1.0, "xp": 4.0, "cost": 3.6, "range": 11.0, "every": 3.0, "stride": 7.0, "bounce": 0.06, "blood": Color("6a5c94")},
	{"id": "raven", "name": "Field Raven", "move": Mv.SWOOP, "hp": 11.0, "speed": 6.4, "dmg": 8.0, "radius": 0.5, "height": 0.8, "xp": 1.0, "cost": 1.5, "fly": 4.2, "range": 12.0, "every": 3.4, "bounce": 0.02, "blood": Color("5a4a9a")},
	{"id": "rollkin", "name": "Rolling Pumpkin", "move": Mv.ROLLER, "hp": 40.0, "speed": 4.6, "dmg": 13.0, "radius": 0.55, "height": 1.1, "xp": 4.0, "cost": 3.4, "range": 15.0, "every": 2.6, "bounce": 0.1, "blood": Color("f07a24")},
	{"id": "strawlet", "name": "Spare Straw", "move": Mv.CHASE, "hp": 13.0, "speed": 4.9, "dmg": 7.0, "radius": 0.42, "height": 1.2, "xp": 1.0, "cost": 1.1, "bounce": 0.12, "blood": Color("f0c85a")},
	{"id": "hotpup", "name": "Leaky Little One", "move": Mv.HOP, "hp": 22.0, "speed": 5.6, "dmg": 9.0, "radius": 0.45, "height": 1.0, "xp": 2.0, "cost": 1.8, "every": 0.9, "trail": 1, "bounce": 0.05, "blood": Color("ff8a6a")},
	{"id": "cuckoo", "name": "Quarter-To Cuckoo", "move": Mv.SWOOP, "hp": 24.0, "speed": 6.6, "dmg": 10.0, "radius": 0.45, "height": 0.9, "xp": 2.0, "cost": 2.0, "fly": 4.0, "range": 12.0, "every": 3.0, "bounce": 0.02, "blood": Color("3aa08a")},
	{"id": "toadlet", "name": "Toadlight's Child", "move": Mv.LEAP, "hp": 28.0, "speed": 5.4, "dmg": 10.0, "radius": 0.48, "height": 0.8, "xp": 2.0, "cost": 1.9, "range": 10.0, "every": 2.4, "bolt": 4, "bounce": 0.04, "blood": Color("4fc07a")},
	{"id": "crater", "name": "Chip of the Moon", "move": Mv.LEAP, "hp": 48.0, "speed": 5.2, "dmg": 13.0, "radius": 0.52, "height": 0.95, "xp": 3.0, "cost": 2.8, "range": 13.0, "every": 2.8, "bolt": 0, "bounce": 0.08, "blood": Color("cdbce8")},
	{"id": "popjack", "name": "Jack's Nephew", "move": Mv.LEAP, "hp": 28.0, "speed": 5.6, "dmg": 10.0, "radius": 0.45, "height": 1.2, "xp": 2.0, "cost": 2.0, "range": 11.0, "every": 2.2, "bolt": 5, "bounce": 0.05, "blood": Color("5a6af0")},
	{"id": "dolly", "name": "Middle Sister", "move": Mv.CHASE, "hp": 34.0, "speed": 5.0, "dmg": 11.0, "radius": 0.5, "height": 1.1, "xp": 2.0, "cost": 2.6, "splits": 75, "many": 2, "bounce": 0.12, "blood": Color("e8304a")},
	{"id": "dollette", "name": "Little Sister", "move": Mv.CHASE, "hp": 9.0, "speed": 7.2, "dmg": 7.0, "radius": 0.34, "height": 0.68, "scale": 0.62, "xp": 1.0, "cost": 0.8, "bounce": 0.14, "blood": Color("3a8ae0")},
	{"id": "pea", "name": "Frozen Pea", "move": Mv.CHASE, "hp": 8.0, "speed": 7.6, "dmg": 6.0, "radius": 0.36, "height": 0.7, "xp": 1.0, "cost": 0.8, "stride": 9.0, "bounce": 0.14, "blood": Color("6ad04a")},
	{"id": "teabag", "name": "Stewed Teabag", "move": Mv.BOMBER, "hp": 30.0, "speed": 5.8, "dmg": 11.0, "radius": 0.48, "height": 1.0, "xp": 3.0, "cost": 2.6, "fly": 4.2, "every": 2.6, "bolt": 1, "bounce": 0.03, "blood": Color("a86a3a")},
	{"id": "bundle", "name": "Special Delivery", "move": Mv.BOMBER, "hp": 40.0, "speed": 6.4, "dmg": 14.0, "radius": 0.5, "height": 1.0, "xp": 4.0, "cost": 3.0, "fly": 4.8, "every": 2.6, "bolt": 3, "bounce": 0.03, "blood": Color("8ac8ff")},
	{"id": "pincushion", "name": "Pincushion", "move": Mv.RANGED, "hp": 50.0, "speed": 4.6, "dmg": 11.0, "radius": 0.52, "height": 0.9, "xp": 4.0, "cost": 3.4, "range": 12.0, "every": 3.0, "shot_speed": 15.0, "bolt": 5, "burst": 5, "bounce": 0.06, "blood": Color("e83a6a")},
	{"id": "grubby", "name": "Jumper Grub", "move": Mv.CHASE, "hp": 58.0, "speed": 4.0, "dmg": 13.0, "radius": 0.55, "height": 0.8, "xp": 3.0, "cost": 2.8, "trail": 4, "stride": 9.0, "bounce": 0.03, "blood": Color("e8d098")},
	{"id": "nipper", "name": "Tap Crab", "move": Mv.CIRCLE, "hp": 26.0, "speed": 7.2, "dmg": 10.0, "radius": 0.52, "height": 0.8, "xp": 2.0, "cost": 1.9, "range": 9.0, "every": 5.0, "stride": 10.0, "bounce": 0.04, "blood": Color("ff6a4a")},
	{"id": "coat", "name": "Empty Coat", "move": Mv.STATUE, "hp": 52.0, "speed": 6.0, "dmg": 16.0, "radius": 0.5, "height": 1.8, "xp": 4.0, "cost": 3.2, "stride": 3.0, "bounce": 0.02, "blood": Color("4a7a7a")},
	{"id": "hobby", "name": "Hobby Horse", "move": Mv.DASH, "hp": 44.0, "speed": 6.4, "dmg": 13.0, "radius": 0.45, "height": 1.4, "xp": 3.0, "cost": 2.8, "range": 12.0, "every": 2.6, "bounce": 0.14, "blood": Color("e0c49a")},
	{"id": "walnut", "name": "One That Got Away", "move": Mv.ROLLER, "hp": 54.0, "speed": 5.0, "dmg": 14.0, "radius": 0.5, "height": 0.95, "xp": 3.0, "cost": 2.8, "range": 15.0, "every": 2.4, "bounce": 0.1, "blood": Color("c88a4a")},
	{"id": "dodgem", "name": "Dodgem", "move": Mv.ROLLER, "hp": 56.0, "speed": 5.4, "dmg": 14.0, "radius": 0.62, "height": 1.0, "xp": 4.0, "cost": 3.4, "range": 17.0, "every": 2.2, "slides": true, "bounce": 0.02, "blood": Color("e8304a")},
	{"id": "bookworm", "name": "Bookworm", "move": Mv.BURROW, "hp": 46.0, "speed": 6.0, "dmg": 13.0, "radius": 0.48, "height": 1.0, "xp": 3.0, "cost": 2.6, "every": 2.2, "bounce": 0.04, "blood": Color("e89ab0")},

	{"id": "baaron2", "name": "The Baaron, Shorn", "title": "You owe him a coat", "move": Mv.BOSS, "hp": 2600.0, "speed": 9.5, "dmg": 22.0, "radius": 1.3, "height": 4.6, "xp": 14.0, "cost": 0.0, "mass": 99.0, "blood": Color("ffc8cc"), "stride": 1.6, "bounce": 0.09, "second": true},
	{"id": "scarecrow2", "name": "What Was in the Coat", "title": "Crows, all the way down", "move": Mv.BOSS, "hp": 2600.0, "speed": 8.5, "dmg": 22.0, "radius": 1.6, "height": 5.6, "xp": 14.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("4a3f86"), "stride": 1.5, "bounce": 0.07, "second": true},
	{"id": "bedthing2", "name": "The Thing Without the Bed", "title": "It never needed one", "move": Mv.BOSS, "hp": 4200.0, "speed": 8.0, "dmg": 26.0, "radius": 2.0, "height": 5.4, "xp": 18.0, "cost": 0.0, "mass": 99.0, "blood": Color("5a3f94"), "stride": 1.4, "bounce": 0.05, "second": true},
	{"id": "oldtock2", "name": "Tock, Unwound", "title": "Time is up. And down. And up", "move": Mv.BOSS, "hp": 6200.0, "speed": 6.5, "dmg": 30.0, "radius": 1.5, "height": 6.2, "xp": 22.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("ffcf3f"), "stride": 1.6, "bounce": 0.1, "second": true},
	{"id": "jack2", "name": "Jack, Out of the Box", "title": "Now you have done it", "move": Mv.BOSS, "hp": 4600.0, "speed": 7.5, "dmg": 26.0, "radius": 1.8, "height": 6.6, "xp": 18.0, "cost": 0.0, "mass": 99.0, "blood": Color("c7cfdf"), "stride": 1.6, "bounce": 0.08, "second": true},

	{"id": "thief", "scale": 1.4, "name": "Coin Thief", "move": Mv.BOSS, "hp": 85.0, "speed": 9.0, "dmg": 3.0, "radius": 0.5, "height": 1.2, "xp": 6.0, "cost": 0.0, "stride": 8.0, "bounce": 0.08, "blood": Color("8a8fa8")},
	{"id": "snoozer", "scale": 1.35, "name": "Snooze Alarm", "move": Mv.BOSS, "hp": 90.0, "speed": 7.0, "dmg": 6.0, "radius": 0.6, "height": 1.5, "xp": 6.0, "cost": 0.0, "stride": 6.0, "bounce": 0.08, "blood": Color("ff6a5a")},
	{"id": "hoover", "scale": 1.3, "name": "Star Hoover", "move": Mv.BOSS, "hp": 170.0, "speed": 7.0, "dmg": 9.0, "radius": 0.8, "height": 1.3, "xp": 8.0, "cost": 0.0, "mass": 5.0, "stride": 5.0, "bounce": 0.03, "blood": Color("c8a0e8")},
	{"id": "brolly", "scale": 1.35, "name": "Bad Umbrella", "move": Mv.BOSS, "hp": 110.0, "speed": 5.5, "dmg": 5.0, "radius": 0.8, "height": 1.8, "xp": 7.0, "cost": 0.0, "fly": 2.6, "stride": 3.0, "bounce": 0.05, "blood": Color("6a5ac8")},
	{"id": "yawner", "scale": 1.3, "name": "Yawning Pillow", "move": Mv.BOSS, "hp": 200.0, "speed": 4.6, "dmg": 9.0, "radius": 0.9, "height": 1.7, "xp": 9.0, "cost": 0.0, "mass": 6.0, "stride": 3.0, "bounce": 0.06, "blood": Color("fff4e8")},
	{"id": "mirror", "scale": 1.25, "name": "Your Reflection", "move": Mv.BOSS, "hp": 130.0, "speed": 9.0, "dmg": 10.0, "radius": 0.6, "height": 2.2, "xp": 9.0, "cost": 0.0, "stride": 4.0, "bounce": 0.04, "blood": Color("bfe8ff")},
	{"id": "foal", "name": "Night Foal", "move": Mv.DASH, "hp": 24.0, "speed": 6.8, "dmg": 9.0, "radius": 0.5, "height": 1.3, "xp": 2.0, "cost": 1.8, "range": 11.0, "every": 2.8, "stride": 7.0, "bounce": 0.1, "blood": Color("7a6af0")},
	{"id": "crane", "name": "Paper Crane", "move": Mv.SWOOP, "hp": 30.0, "speed": 8.4, "dmg": 10.0, "radius": 0.55, "height": 0.7, "xp": 2.0, "cost": 2.0, "fly": 4.0, "range": 13.0, "every": 3.2, "bounce": 0.03, "blood": Color("fff0dc")},
	{"id": "nightmare", "name": "The Night Mare", "title": "She comes by every night", "move": Mv.BOSS, "hp": 2600.0, "speed": 8.0, "dmg": 22.0, "radius": 1.7, "height": 4.6, "xp": 14.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("7a6af0"), "stride": 1.6, "bounce": 0.04},
	{"id": "popup", "name": "The Pop-Up Dragon", "title": "Chapter one: you lose", "move": Mv.BOSS, "hp": 4600.0, "speed": 6.0, "dmg": 26.0, "radius": 2.0, "height": 5.6, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("ff7a4a"), "stride": 1.5, "bounce": 0.03},

	{"id": "peg", "name": "Pinchy Peg", "move": Mv.LEAP, "hp": 30.0, "speed": 5.8, "dmg": 11.0, "radius": 0.45, "height": 1.1, "xp": 2.0, "cost": 2.0, "range": 10.0, "every": 2.2, "bolt": 1, "stride": 8.0, "bounce": 0.1, "blood": Color("f0c080")},
	{"id": "mushling", "name": "Mushling", "move": Mv.BURROW, "hp": 26.0, "speed": 5.4, "dmg": 9.0, "radius": 0.5, "height": 1.0, "xp": 2.0, "cost": 1.9, "every": 2.4, "bounce": 0.1, "blood": Color("ff4a6a")},
	{"id": "pencil", "name": "Sharp Pencil", "move": Mv.DASH, "hp": 34.0, "speed": 6.0, "dmg": 13.0, "radius": 0.42, "height": 1.4, "xp": 3.0, "cost": 2.6, "range": 12.0, "every": 2.7, "stride": 9.0, "bounce": 0.06, "blood": Color("ffc83a")},
	{"id": "washer", "name": "The Spin Cycle", "title": "It has eaten one of every pair", "move": Mv.BOSS, "hp": 9500.0, "speed": 5.6, "dmg": 32.0, "radius": 2.1, "height": 6.2, "xp": 26.0, "cost": 0.0, "mass": 99.0, "skin": 0.01, "blood": Color("9ff0ff"), "stride": 1.4, "bounce": 0.04},
	{"id": "gnome", "name": "Gnorman", "title": "He was never made of clay", "move": Mv.BOSS, "hp": 4600.0, "speed": 6.4, "dmg": 26.0, "radius": 1.6, "height": 6.8, "xp": 18.0, "cost": 0.0, "mass": 99.0, "skin": 0.012, "blood": Color("ee3f5a"), "stride": 1.5, "bounce": 0.05},
	{"id": "exam", "name": "The Final Exam", "title": "You did not study for this", "move": Mv.BOSS, "hp": 40000.0, "speed": 6.4, "dmg": 37.0, "radius": 1.9, "height": 7.6, "xp": 45.0, "cost": 0.0, "mass": 99.0, "skin": 0.006, "blood": Color("fff6d0"), "stride": 1.5, "bounce": 0.04},
	{"id": "puffer", "name": "Mr. Puff", "move": Mv.HOP, "hp": 30.0, "speed": 5.2, "dmg": 10.0, "radius": 0.5, "height": 1.0, "xp": 2.0, "cost": 1.8, "every": 1.1, "bounce": 0.12, "blood": Color("ffc84a")},
	{"id": "pawn", "name": "Lost Pawn", "move": Mv.DASH, "hp": 38.0, "speed": 5.0, "dmg": 12.0, "radius": 0.48, "height": 1.4, "xp": 2.0, "cost": 2.1, "range": 9.0, "every": 2.3, "stride": 7.0, "bounce": 0.08, "blood": Color("fbeedd")},
	{"id": "dish", "name": "Runaway Dish", "move": Mv.CIRCLE, "hp": 42.0, "speed": 8.4, "dmg": 12.0, "radius": 0.5, "height": 1.4, "xp": 3.0, "cost": 2.3, "range": 12.0, "every": 5.0, "bolt": 4, "stride": 9.0, "bounce": 0.08, "blood": Color("d8e4ff")},
	{"id": "goldie", "name": "Goldie", "title": "She has forgotten you already", "move": Mv.BOSS, "hp": 15000.0, "speed": 7.4, "dmg": 32.0, "radius": 2.0, "height": 5.4, "xp": 28.0, "cost": 0.0, "mass": 99.0, "skin": 0.009, "blood": Color("ff9a3a"), "stride": 1.2, "bounce": 0.06},
	{"id": "queen", "name": "The Black Queen", "title": "It is always her move", "move": Mv.BOSS, "hp": 38000.0, "speed": 7.8, "dmg": 37.0, "radius": 1.7, "height": 7.6, "xp": 44.0, "cost": 0.0, "mass": 99.0, "skin": 0.006, "blood": Color("a884ff"), "stride": 1.0, "bounce": 0.03},
	{"id": "cow", "name": "Clementine", "title": "She jumped over the moon. It was easy", "move": Mv.BOSS, "hp": 30000.0, "speed": 7.2, "dmg": 35.0, "radius": 2.1, "height": 6.4, "xp": 50.0, "cost": 0.0, "mass": 99.0, "skin": 0.007, "blood": Color("fff6e0"), "stride": 1.6, "bounce": 0.06},
]


const WEAPONS: Array[Dictionary] = [
	{"id": "honk", "r": 0, "name": "Honk", "what": "A wall of noise in front of you.", "evo": "Air Raid Goose", "evo_what": "Honks in every direction at once.", "charm": "megaphone",
		"dmg": 20.0, "cd": 1.05, "count": 1, "size": 7.0, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.13, "x", "reach"], ["count", 1, "+", "honk"]]},
	{"id": "spoon", "r": 0, "name": "Big Spoon", "what": "Swings a very big spoon.", "evo": "Ladle of Legend", "evo_what": "Every swing throws a spoon across the field.", "charm": "dumbbells",
		"dmg": 33.0, "cd": 1.15, "count": 1, "size": 4.6, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "reach"], ["count", 1, "+", "swing"]]},
	{"id": "bass", "r": 0, "name": "Bass Drop", "what": "A beat that hits everything around you.", "evo": "Subwoofer", "evo_what": "Hits twice, and stuns.", "charm": "trampoline",
		"dmg": 16.0, "cd": 1.35, "count": 1, "size": 6.0, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.11, "/", "speed"], ["size", 0.12, "x", "reach"]]},
	{"id": "needles", "r": 0, "name": "Knitting Needles", "what": "Fast needles that fly straight ahead.", "evo": "Extreme Knitting", "evo_what": "Needles go through everything, and there are more.", "charm": "socks",
		"dmg": 12.5, "cd": 0.72, "count": 2, "size": 1.0, "pierce": 1, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["pierce", 1, "+", "pierce"], ["count", 1, "+", "needle"]]},
	{"id": "crackers", "r": 1, "name": "Firecrackers", "what": "Lobbed at the thickest part of the crowd.", "evo": "Grand Finale", "evo_what": "Every blast throws out five more.", "charm": "clover",
		"dmg": 29.0, "cd": 1.7, "count": 1, "size": 3.0, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "blast"], ["count", 1, "+", "cracker"]]},
	{"id": "bubble", "r": 0, "name": "Bubble Blaster", "what": "Bubbles that bounce from foe to foe.", "evo": "Deep Breath", "evo_what": "Huge bubbles that hardly ever stop.", "charm": "bigsoap",
		"dmg": 12.5, "cd": 0.95, "count": 1, "size": 1.0, "pierce": 3, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["pierce", 2, "+", "bounces"], ["count", 1, "+", "bubble"]]},
	{"id": "cymbals", "r": 1, "name": "Crash Cymbals", "what": "Circle around you, edge first.", "evo": "Crash Course", "evo_what": "They never stop, and there is a second ring.", "charm": "battery",
		"dmg": 21.0, "cd": 6.0, "count": 3, "size": 4.3, "life": 4.2, "up": [["dmg", 0.18, "x", "damage"], ["size", 0.1, "x", "reach"], ["life", 0.15, "x", "time"], ["count", 1, "+", "cymbal"]]},
	{"id": "wool", "r": 1, "name": "Woolly Static", "what": "Lightning that jumps from foe to foe.", "evo": "Tumble Dryer", "evo_what": "Three bolts at once, and each one blasts.", "charm": "coffee",
		"dmg": 16.0, "cd": 1.65, "count": 1, "size": 1.0, "pierce": 4, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["pierce", 2, "+", "jumps"], ["count", 1, "+", "bolt"]]},
	{"id": "banana", "r": 1, "name": "Boomerbanana", "what": "Goes out, comes back, hits both ways.", "evo": "The Big Split", "evo_what": "Twice the size, twice the bananas.", "charm": "skates",
		"dmg": 26.0, "cd": 1.5, "count": 1, "size": 1.0, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.14, "x", "size"], ["count", 1, "+", "banana"]]},
	{"id": "marble", "r": 2, "name": "Lost Marble", "what": "A big marble that rolls over foes.", "evo": "Lost All Marbles", "evo_what": "A marble the size of a car.", "charm": "pan", "dare": "SLIDER",
		"dmg": 29.0, "cd": 2.2, "count": 1, "size": 1.0, "pierce": 7, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "size"], ["count", 1, "+", "marble"]]},
	{"id": "kettle", "r": 2, "name": "Angry Kettle", "what": "Leaves clouds of scalding steam.", "evo": "Tea Time Is Over", "evo_what": "Clouds are huge, and slow everything inside.", "charm": "plasters", "dare": "MOOD_4",
		"dmg": 8.0, "cd": 2.5, "count": 1, "size": 2.3, "life": 3.6, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "size"], ["count", 1, "+", "cloud"]]},
	{"id": "disco", "r": 3, "name": "Disco Ball", "what": "Spinning beams of light.", "evo": "Saturday Night", "evo_what": "The beams never go out, and there are two more.", "charm": "lunch", "dare": "BOSS_2",
		"dmg": 21.0, "cd": 6.0, "count": 2, "size": 10.0, "life": 3.8, "up": [["dmg", 0.18, "x", "damage"], ["size", 0.11, "x", "reach"], ["life", 0.15, "x", "time"], ["count", 1, "+", "beam"]]},
	{"id": "planes", "r": 2, "name": "Paper Planes", "what": "They circle, pick somebody, and go for them.", "evo": "First Class", "evo_what": "Three more planes, and every one of them goes off.", "charm": "straw", "dare": "AIRTIME",
		"dmg": 15.0, "cd": 1.35, "count": 2, "size": 1.0, "pierce": 1, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["pierce", 1, "+", "pierce"], ["count", 1, "+", "plane"]]},
	{"id": "torch", "r": 3, "name": "Under-cover Torch", "what": "A beam of light that burns whatever you look at.", "evo": "Lighthouse", "evo_what": "Shines behind you too, and a lot further.", "charm": "pencil", "dare": "BOSS_3",
		"dmg": 7.8, "cd": 0.25, "count": 1, "size": 10.0, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.09, "/", "speed"], ["size", 0.12, "x", "reach"], ["count", 1, "+", "beam"]]},
	{"id": "mousetrap", "r": 1, "name": "Mousetrap", "what": "Leaves traps behind you. Snap.", "evo": "Rat Race", "evo_what": "Bigger traps that snap three times each.", "charm": "beads",
		"dmg": 42.0, "cd": 1.15, "count": 1, "size": 3.1, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "reach"], ["count", 1, "+", "trap"]]},
	{"id": "popgun", "r": 0, "name": "Popgun", "what": "One cork, very fast, straight through.", "evo": "Pop Goes Everything", "evo_what": "Three corks at once, and every one of them goes off.", "charm": "bigsoap",
		"dmg": 28.0, "cd": 0.78, "count": 1, "size": 1.0, "pierce": 2, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["pierce", 1, "+", "pierce"], ["count", 1, "+", "cork"]]},
	{"id": "mitts", "r": 0, "name": "Boxing Mitts", "what": "One, two. They are on springs.", "evo": "Knockout", "evo_what": "Punches both ways at once, and whoever is hit sees stars.", "charm": "lunch",
		"dmg": 15.0, "cd": 0.95, "count": 1, "size": 4.9, "up": [["dmg", 0.18, "x", "damage"], ["cd", 0.1, "/", "speed"], ["size", 0.12, "x", "reach"], ["count", 1, "+", "round"]]},
]


const CHARMS: Array[Dictionary] = [
	{"id": "dumbbells", "r": 0, "name": "Dumbbells", "stat": "dmg", "by": 0.12, "fmt": "%", "words": "damage"},
	{"id": "coffee", "r": 0, "name": "Fourth Coffee", "stat": "haste", "by": 0.1, "fmt": "%", "words": "attack speed"},
	{"id": "megaphone", "r": 1, "name": "Megaphone", "stat": "size", "by": 0.09, "fmt": "%", "words": "size and reach"},
	{"id": "bigsoap", "r": 1, "name": "Slippery Soap", "stat": "pspeed", "by": 0.15, "fmt": "%", "words": "shot speed", "extra": ["dmg", 0.4]},
	{"id": "battery", "r": 1, "name": "Fat Battery", "stat": "dur", "by": 0.15, "fmt": "%", "words": "duration", "extra": ["skill", 0.6]},
	{"id": "socks", "r": 0, "name": "Lucky Socks", "stat": "crit", "by": 0.08, "fmt": "%", "words": "crit chance"},
	{"id": "straw", "r": 1, "name": "Bendy Straw", "stat": "magnet", "by": 1.6, "fmt": "m", "words": "pickup range", "extra": ["xp", 0.03]},
	{"id": "pan", "r": 0, "name": "Frying Pan", "stat": "armor", "by": 6.0, "fmt": "", "words": "armour"},
	{"id": "lunch", "r": 0, "name": "Big Lunch", "stat": "hp", "by": 21.0, "fmt": "", "words": "health"},
	{"id": "plasters", "r": 1, "name": "Plasters", "stat": "regen", "by": 0.3, "fmt": "/s", "words": "healing"},
	{"id": "clover", "r": 2, "name": "Five-leaf Clover", "stat": "luck", "by": 0.14, "fmt": "%", "words": "luck"},
	{"id": "skates", "r": 0, "name": "Roller Skates", "stat": "speed", "by": 0.65, "fmt": "m/s", "words": "speed"},
	{"id": "trampoline", "r": 1, "name": "Pocket Trampoline", "stat": "jump", "by": 1.2, "fmt": "", "words": "jump power", "extra": ["knock", 0.1]},
	{"id": "echo", "r": 3, "name": "Echo", "stat": "count", "by": 0.53, "fmt": "n", "words": "of an extra shot", "dare": "KILLS_1000"},
	{"id": "pencil", "r": 1, "name": "Sharp Pencil", "stat": "critmul", "by": 0.2, "fmt": "%", "words": "crit damage", "extra": ["crit", 0.15]},
	{"id": "beads", "r": 1, "name": "Worry Beads", "stat": "skill", "by": 0.13, "fmt": "%", "words": "skill recharge", "extra": ["haste", 0.25]},
	{"id": "string", "r": 2, "name": "Gap in the Curtains", "stat": "moon", "by": 0.22, "fmt": "%", "words": "more often the moon looks, and harder hits on sleepers"},
]


const ITEMS: Array[Dictionary] = [
	{"id": "espresso", "name": "Moon-roasted Bean", "r": 0, "what": "+5% attack speed, and 15% more while the moon looks", "add": {"haste": 0.05}},
	{"id": "vitamin", "name": "Chalk Moon", "r": 0, "what": "+5% damage. The moon looks 10% more often, and sleeping foes take 6% more damage", "add": {"dmg": 0.05, "moon": 0.1}},
	{"id": "wellies", "name": "Left Welly", "r": 0, "what": "+4% speed. More for every foe that stands on another foe's head", "add": {"speed": 0.36}},
	{"id": "tea", "name": "Cold Tea", "r": 0, "what": "Heals 0.2 a second, and 1 a second while you are in the air", "add": {"regen": 0.2}},
	{"id": "sponge", "name": "Sponge Cake", "r": 0, "what": "+13 health, and 4 more every time you fool the moon", "add": {"hp": 13.0}},
	{"id": "lid", "name": "Bin Lid", "r": 0, "what": "+4 armour, and 13 more while the moon looks", "add": {"armor": 4.0}},
	{"id": "monocle", "name": "Balcony Glasses", "r": 0, "what": "+4% crit chance, and 3% more for every metre you are off the ground", "add": {"crit": 0.04}},
	{"id": "cocktail", "name": "Tower Skewer", "r": 0, "what": "Hit one foe in a stack and the whole stack takes 35% of the damage"},
	{"id": "piggy", "name": "Piggy Bank", "r": 0, "what": "+10% coins. Foes you beat while they sleep drop a few extra", "add": {"coins": 0.1}},
	{"id": "vacuum", "name": "Hand Vacuum", "r": 0, "what": "+1.2 m pickup range. While the moon looks, everything flies to you", "add": {"magnet": 1.2}},
	{"id": "matches", "name": "Damp Matches", "r": 0, "what": "8% chance to set foes on fire. Three times that while the moon looks"},
	{"id": "kneepads", "name": "Knee Pads", "r": 0, "what": "Sliding into foes hurts them more and knocks them away"},
	{"id": "pocketwatch", "name": "Moon Dial", "r": 0, "what": "Your skills come back 6% sooner, and the moon looks 8% more often", "add": {"skill": 0.06, "moon": 0.08}},
	{"id": "jumper", "name": "Loose Thread", "r": 1, "what": "10% of hits tie 3 more foes to the one you hit and hurt them too"},
	{"id": "pogo", "name": "Pogo Stick", "r": 1, "what": "+1 jump. The moon cannot see you in the first second of a jump", "add": {"jumps": 1.0}},
	{"id": "blanket", "name": "Safety Blanket", "r": 1, "what": "A shield of 7% of your health. It takes half of every hit. Fool the moon and it is full again", "add": {"shield": 0.07}},
	{"id": "popcorn", "name": "Hot Popcorn", "r": 1, "what": "10% of beaten foes explode and throw the others into the air"},
	{"id": "lolly", "name": "Ice Lolly", "r": 1, "what": "12% chance to chill foes to half speed. Twice that while the moon looks"},
	{"id": "dentures", "name": "The Moon's Dentures", "r": 1, "what": "Every 3 foes you beat in their sleep heal you for 1", "add": {"leech": 1.0}},
	{"id": "hedgehog", "name": "Grumpy Hedgehog", "r": 1, "what": "Foes that hurt you are thrown up high and take 5 times that damage", "add": {"thorns": 5.0}},
	{"id": "cuckoo", "name": "Cuckoo Clock", "r": 1, "what": "Every 6 seconds, 3 cuckoos attack foes. 8 of them when the moon opens her eyes"},
	{"id": "tophat", "name": "Ringmaster's Hat", "r": 1, "what": "+8% size and reach. The moon's light is 13% smaller", "add": {"size": 0.08}},
	{"id": "seconds", "name": "Second Helping", "r": 1, "what": "Every third well-timed hop fires one of your weapons an extra time"},
	{"id": "flipflops", "name": "Racing Flip-flops", "r": 1, "what": "The faster you move, the more damage you do. Counts double downhill"},
	{"id": "snooze", "name": "Snooze Button", "r": 1, "what": "When you get hurt, foes nearby fall asleep for a moment. Every 8 seconds"},
	{"id": "whistle", "name": "Referee's Whistle", "r": 1, "what": "+8% damage to bosses. Fool the moon in a boss fight: 58% for 8 seconds", "add": {"boss": 0.08}, "dare": "BOSS_1"},
	{"id": "nurse", "name": "Night Nurse", "r": 3, "what": "Saves you once when you run out of health, and sends all foes near you to sleep"},
	{"id": "plughole", "name": "Plughole", "r": 2, "what": "Every 9 seconds it pulls foes together and hurts them"},
	{"id": "gravy", "name": "Gravy Boat", "r": 3, "what": "+1 shot for every weapon", "add": {"count": 1.0}, "dare": "EVOLVE_1"},
	{"id": "cheese", "name": "Moon Cheese", "r": 2, "what": "+5% damage every time you fool the moon, up to 10 times"},
	{"id": "piano", "name": "Grand Piano", "r": 2, "what": "Landing from high up hurts everybody around you"},
	{"id": "vinyl", "name": "Lullaby Record", "r": 3, "what": "Foes below 10% health are beaten at once", "dare": "STAGE_4"},
	{"id": "prism", "name": "Broken Prism", "r": 2, "what": "15% of shots split in two when they hit. 45% while the moon looks", "dare": "KILLS_200_MIN"},
	{"id": "kazoo", "name": "Kazoo", "r": 0, "what": "Using a skill: +28% attack speed for 4 seconds"},
	{"id": "whoopee", "name": "Whoopee Cushion", "r": 0, "what": "Every jump in the air blasts what is below you"},
	{"id": "sparebatt", "name": "Spare Batteries", "r": 1, "what": "+1 charge for both skills, and the moon looks 25% more often", "add": {"charges": 1.0}},
	{"id": "anvil", "name": "Anvil", "r": 1, "what": "Your smash hits 50% harder and 15% wider"},
	{"id": "confetti", "name": "Confetti Cannon", "r": 1, "what": "Using a skill throws 3 firecrackers"},
	{"id": "superball", "name": "Super Ball", "r": 2, "what": "Shots bounce on to 1 more foe"},
	{"id": "yeast", "name": "Sourdough Loaf", "r": 1, "what": "Your shots grow as they fly. Bigger shots hit harder"},
	{"id": "moth", "name": "Lamp Moth", "r": 1, "what": "A little moth follows you and shoots at the closest foe"},
	{"id": "duckling", "name": "Lost Duckling", "r": 1, "what": "A duckling follows you, fetches stars and coins, and sometimes finds a heart"},
	{"id": "snowglobe", "name": "Snow Globe", "r": 2, "what": "Your smash freezes everything around it"},
	{"id": "fridge", "name": "Fridge Magnet", "r": 2, "what": "Half of your shots chase foes. All of them while the moon looks"},
	{"id": "pepper", "name": "Ghost Pepper", "r": 2, "what": "15% of shots blow up where they end. Twice that while the moon looks"},
	{"id": "fizz", "name": "Shaken Fizz", "r": 2, "what": "+5% attack speed for every well-timed hop in a row, up to 12"},
	{"id": "bowling", "name": "Bowling Ball", "r": 2, "what": "+20% damage, and more against sleeping foes, but you attack 10% slower", "mul": {"dmg": 1.2, "haste": 0.9}},
	{"id": "slippers", "name": "Glass Slippers", "r": 3, "what": "+80% damage until you get hurt. Then you lose it for 8 seconds"},
	{"id": "twin", "name": "Evil Twin", "r": 3, "what": "A small copy of you fights along, with 40% of your damage"},
	{"id": "crown", "name": "Paper Crown", "r": 3, "what": "Hit 8 or more foes with one smash and both skills are ready again"},
	{"id": "crank", "name": "Jack's Crank", "r": 2, "what": "Every 6 seconds a spring punches the closest foes", "dare": "BOSS_5"},
	{"id": "leftover", "name": "Cold Leftovers", "r": 2, "what": "Beaten foes drop a heart now and then, one every 40 seconds at most", "dare": "BOSS_6"},
	{"id": "dreamnet", "name": "Dream Net", "r": 2, "what": "Every 10 seconds it catches all shots near you", "dare": "BOSS_7"},
	{"id": "oddbutton", "name": "Odd Button", "r": 3, "what": "+2% damage for every item you have only one of", "dare": "BOSS_8"},
	{"id": "shades", "name": "Sunglasses", "r": 3, "what": "Foes close to you catch fire. So do all foes in the moon's light", "dare": "BOSS_9"},
	{"id": "sentry", "name": "Night Watch", "r": 1, "toy": true, "what": "A guard that follows you and shoots. If it breaks, it is gone"},
	{"id": "tintank", "name": "Tin Tank", "r": 1, "toy": true, "what": "A tank that drives over small foes and fires exploding corks"},
	{"id": "airmouse", "name": "Mouse Copter", "r": 2, "toy": true, "what": "A helicopter that flies with you, shoots and drops bombs"},
	{"id": "milkfly", "name": "Night Feed", "r": 2, "toy": true, "what": "A flying bottle that heals you a little every 5 seconds"},
	{"id": "bathplug", "name": "Bath Plug", "r": 2, "what": "While the moon looks, foes slide into her light and burn", "dare": "BOSS_10"},
	{"id": "attickey", "name": "Attic Key", "r": 2, "what": "Chests cost 12% less", "dare": "BOSS_11"},
	{"id": "shaker", "name": "Shaken Globe", "r": 3, "what": "Every 14 seconds everything near you freezes", "dare": "BOSS_12"},
	{"id": "speaker", "name": "Blown Speaker", "r": 2, "what": "+0.3 crit damage. When the moon closes her eyes, foes near you stay stunned", "add": {"critmul": 0.3}},
	{"id": "goldstars", "name": "Gold Stars", "r": 0, "what": "+1% damage for every 4 seconds you do not get hurt, up to 25%"},
	{"id": "penny", "name": "Heads-up Penny", "r": 0, "what": "+7% luck. 1 time in 4 the moon sees you and does not notice", "add": {"luck": 0.07}},
	{"id": "pedometer", "name": "Pedometer", "r": 1, "what": "Every 30 metres you walk, a ring goes out from you and hurts foes"},
	{"id": "domino", "name": "Domino", "r": 1, "what": "A beaten foe falls onto the next one and hurts it"},
	{"id": "lantern", "name": "Paper Lanterns", "r": 2, "what": "Every 12 foes you beat, 4 lanterns fly out and hit others"},
	{"id": "jamjar", "name": "Blackberry Jam", "r": 1, "what": "Sliding leaves sticky jam behind that slows foes"},
	{"id": "balloon", "name": "Red Balloon", "r": 1, "what": "When you get hurt it pops and pushes everybody away. Back after 12 seconds", "dare": "FIRST_NIGHT"},
	{"id": "receipt", "name": "Long Receipt", "r": 1, "what": "Coins you pick up hit the closest foe first", "dare": "SHOP_8"},
	{"id": "handmirror", "name": "Hand Mirror", "r": 2, "what": "Every 4 seconds it sends the shots near you back", "dare": "PAIRS_3"},
	{"id": "eggtimer", "name": "Egg Timer", "r": 2, "what": "Every 15 seconds all foes slow down for 3 seconds", "dare": "SHRINES_4"},
	{"id": "cutlery", "name": "Cutlery Drawer", "r": 2, "what": "Every 5 seconds it rains spoons and needles on the crowd", "dare": "KILLS_20000"},
	{"id": "jackpot", "name": "One-armed Bandit", "r": 2, "what": "Every 20th foe you beat pays out: coins, stars or an explosion", "dare": "ITEMS_25"},
	{"id": "stringmoon", "name": "Spare Moon", "r": 3, "what": "A small moon circles you and hits foes. It grows every time you fool the big one", "dare": "BOSS_4"},
	{"id": "wishbone", "name": "Wishbone", "r": 3, "what": "Level ups show one more card. +10% luck", "add": {"luck": 0.1}, "dare": "LEVEL_30"},
	{"id": "airtime", "name": "Head in the Clouds", "r": 1, "trick": true, "what": "+28% damage while you are in the air"},
	{"id": "hopscotch", "name": "Hopscotch", "r": 0, "trick": true, "what": "+4% damage for every well-timed hop in a row, up to 10"},
	{"id": "cannonball", "name": "Cannonball", "r": 1, "trick": true, "what": "Jump out of a slide and it explodes"},
	{"id": "restless", "name": "Restless Legs", "r": 1, "trick": true, "what": "Attack 18% faster while you are faster than your normal running speed"},
	{"id": "doubledip", "name": "Double Dip", "r": 2, "trick": true, "what": "Your smash hits a second time", "dare": "SMASH_25"},
	{"id": "butterfingers", "name": "Butterfingers", "r": 2, "trick": true, "what": "25% chance to get a second item out of a chest", "dare": "CHESTS_12"},
	{"id": "lightsleep", "name": "Light Sleeper", "r": 1, "trick": true, "what": "18% of hits miss you while you are in the air", "dare": "NO_HIT_BOSS"},
	{"id": "nightowl", "name": "Night Owl", "r": 2, "trick": true, "what": "+4% damage for every step the moon has woken up", "dare": "MOOD_7"},
	{"id": "wishstar", "name": "Wish Upon", "r": 2, "trick": true, "what": "Every level up brings down 6 shooting stars", "dare": "LOOP"},
	{"id": "growth", "name": "Growth Spurt", "r": 3, "trick": true, "what": "You get bigger with every level: +2 health and +0.5% size each", "dare": "LEVEL_60"},
	{"id": "badteeth", "name": "Borrowed Teeth", "r": 5, "deal": 1, "what": "Everyone you beat heals you for 1. While you are at full health: +60% damage", "curse": "You no longer heal by yourself, and hearts do nothing", "mul": {"regen": 0.0}},
	{"id": "blackcandle", "name": "Black Candle", "r": 5, "deal": 0, "what": "Everyone within 9 m burns hard, all the time. +50% damage", "curse": "It gets dark: you cannot see far", "add": {"dmg": 0.5}},
	{"id": "redshoes", "name": "Red Shoes", "r": 5, "deal": 1, "what": "+35% speed. You trample foes you run past, and hits miss you 1 time in 5", "curse": "You can never stand still", "add": {"speed": 3.2, "evade": 0.2}},
	{"id": "buttondoll", "name": "Button Doll", "r": 5, "deal": 0, "what": "Every second it sticks a pin into the 10 nearest foes, and into a boss 3 pins", "curse": "You lose a third of your health", "mul": {"hp": 0.67}},
	{"id": "crackedmirror", "name": "Cracked Mirror", "r": 5, "deal": 0, "what": "Every weapon fires 2 more", "curse": "You take 50% more damage", "add": {"count": 2.0}},
	{"id": "contract", "name": "Fat Contract", "r": 5, "deal": 2, "what": "+90% damage", "curse": "You lose a coin every second, and more when you are rich", "mul": {"dmg": 1.9}},
	{"id": "nightfuel", "name": "Nightmare Fuel", "r": 5, "deal": 0, "what": "+80% attack speed, and skills come back 30% sooner", "curse": "The moon wakes up 50% faster", "add": {"skill": 0.3}, "mul": {"haste": 1.8}},
	{"id": "wolfpelt", "name": "Wolf Pelt", "r": 5, "deal": 0, "what": "+10% crit chance and 8% more for every step the moon wakes up. Crits hit for twice as much", "curse": "No armour, no shield and no blocked hits for you", "add": {"crit": 0.1}, "mul": {"critmul": 2.0, "armor": 0.0, "shield": 0.0}},
	{"id": "cardhouse", "name": "House of Cards", "r": 5, "deal": 0, "what": "It builds itself up: +140% damage after 30 seconds without a hit", "curse": "Every hit knocks it down, and hurts 20% more"},
	{"id": "firstegg", "name": "Early Breakfast", "r": 5, "deal": 2, "what": "Now: 6 levels at once", "curse": "From now on you get 30% less experience", "mul": {"xp": 0.7}},
	{"id": "doubles", "name": "Two of Everything", "r": 5, "deal": 2, "what": "Now: one more of every Common and Uncommon item you carry", "curse": "From now on chests cost three times as much"},
	{"id": "wrongname", "name": "The Wrong Name", "r": 5, "deal": 1, "what": "Bosses have 45% less health", "curse": "Everybody else has 35% more"},
	{"id": "badpenny", "name": "Bad Penny", "r": 5, "deal": 2, "what": "Every small chest has three items in it", "curse": "Everything costs twice as much"},
	{"id": "stolenhour", "name": "Stolen Hour", "r": 5, "deal": 1, "what": "Using a skill freezes everyone else for 3 seconds, and you do 50% more damage meanwhile", "curse": "Your weapons attack 20% slower", "mul": {"haste": 0.8}},
	{"id": "stamp", "name": "Rubber Stamp", "r": 5, "scarce": true, "what": "All your items turn into copies of one item, picked by chance", "curse": "From now on you never find anything else"},
	{"id": "nightlight", "name": "Little Night Light", "r": 6, "what": "Saves you once in every place when you run out of health"},
	{"id": "halo", "name": "Spare Halo", "r": 6, "what": "One hit can never take more than 15% of your health"},
	{"id": "wings", "name": "Hand-Me-Down Wings", "r": 6, "what": "+2 jumps, and in the air you take half the damage", "add": {"jumps": 2.0}},
	{"id": "harp", "name": "Lullaby Harp", "r": 6, "what": "Every 5 seconds foes within 12 m fall asleep for a moment"},
	{"id": "whitefeather", "name": "White Feather", "r": 6, "what": "+20% speed, and 1 in 4 hits misses you", "add": {"speed": 1.8, "evade": 0.25}},
	{"id": "starquilt", "name": "Quilt of Stars", "r": 6, "what": "A shield of 25% of your health. It takes half of every hit, and comes back when nothing hits you for a while", "add": {"shield": 0.25}},
	{"id": "choir", "name": "Tiny Choir", "r": 6, "what": "Every 2 seconds a beam of light hits the strongest foe near you"},
	{"id": "warmmilk", "name": "Warm Milk and Honey", "r": 6, "what": "+40% health, and you heal a little of it every second", "mul": {"hp": 1.4}},
	{"id": "moonkey", "name": "Key to the Moon", "r": 4, "what": "All your weapons turn into their strongest form, and so does every new one"},
	{"id": "lostdream", "name": "The Lost Dream", "r": 4, "what": "+1 shot, +50% damage, +25% attack speed, +15% speed, +50 health", "add": {"count": 1.0, "dmg": 0.5, "haste": 0.25, "speed": 1.35, "hp": 50.0}},
	{"id": "bedknob", "name": "Brass Bed Knob", "r": 4, "what": "Every 20 seconds everyone but you stands still for 4 seconds"},
	{"id": "ticket", "name": "Free Ride Ticket", "r": 2, "what": "Trampolines hurt everyone close to them", "dare": "BOSS_13"},
	{"id": "bookmark", "name": "Velvet Bookmark", "r": 2, "what": "+2 skips in every new place, and +12% experience", "add": {"xp": 0.12}, "dare": "BOSS_14"},
	{"id": "nightcap", "name": "Storyteller's Cap", "r": 3, "what": "+2% damage for every page you have found in the Storybook", "dare": "PAGES_ALL"},
	{"id": "horns", "name": "Paper Horns", "r": 2, "what": "+16% damage for every devil item you carry", "dare": "DEVIL_2"},
	{"id": "stardust", "name": "Jar of Stardust", "r": 2, "what": "+16% health and +10% attack speed for every angel item you carry", "dare": "ANGEL_2"},
	{"id": "bubblewrap", "name": "Bubble Wrap", "r": 0, "what": "Every hit on you does 2.5 less, and pushes foes back"},
	{"id": "elastic", "name": "Elastic Band", "r": 2, "what": "The moon looks for 2 seconds longer. +10% duration", "add": {"dur": 0.1}},
	{"id": "coupon", "name": "Coupon", "r": 0, "what": "The first chest in every place is free"},
	{"id": "gluestick", "name": "Glue Stick", "r": 0, "what": "Foes close to you walk at half speed"},
	{"id": "yoyo", "name": "Yo-yo", "r": 1, "what": "Every 2 seconds it flies out, hits a foe and comes back"},
	{"id": "magnifier", "name": "Magnifying Glass", "r": 1, "what": "The foe in the middle of your screen burns"},
	{"id": "jumprope", "name": "Skipping Rope", "r": 1, "what": "Every well-timed hop hurts everybody around you, more for every one in a row"},
	{"id": "seashell", "name": "Sea Shell", "r": 1, "what": "Every 9 seconds a wave washes foes away"},
	{"id": "metronome", "name": "Metronome", "r": 1, "what": "Every 7 seconds all your weapons fire an extra time"},
	{"id": "pillowfort", "name": "Pillow Fort", "r": 1, "what": "Stand still for a moment: +28% damage, and hits do 40% less"},
	{"id": "blackbook", "name": "Little Black Book", "r": 1, "what": "+6% damage for every hit you take, up to 12. Starts again in every new place"},
	{"id": "lavalamp", "name": "Lava Lamp", "r": 2, "what": "Leaves a burning blob behind you every 2.6 seconds"},
	{"id": "thunderjar", "name": "Storm in a Jar", "r": 2, "what": "Every 6 seconds lightning strikes 4 foes"},
	{"id": "magicball", "name": "Magic Ball", "r": 2, "what": "Every 18 seconds something good happens. You never know what"},
	{"id": "lasttoast", "name": "Last Slice", "r": 2, "what": "Below half health: +32% damage, and the moon looks three times as often"},
	{"id": "cake", "name": "Birthday Cake", "r": 2, "what": "Every level up is an explosion and heals 10%"},
	{"id": "eggcup", "name": "Egg Cup", "r": 3, "what": "Every 14 seconds it blocks one hit completely"},
	{"id": "toytrain", "name": "Clockwork Train", "r": 3, "what": "3 little wagons follow you and run over whoever they meet"},
	{"id": "nightbus", "name": "Night Bus", "r": 3, "what": "Every 9 seconds a bus drives through the foes"},
	{"id": "hiccup", "name": "Loud Hiccup", "r": 0, "what": "Every 6 seconds you hiccup. It hurts everybody close, more for each one that is there"},
	{"id": "paperplane", "name": "Homework Plane", "r": 1, "what": "Every jump in the air sends a paper plane after the foe that is furthest away"},
	{"id": "envelope", "name": "Tooth Money", "r": 1, "what": "Every new place pays you a quarter of the coins you carry"},
	{"id": "dots", "name": "Connect the Dots", "r": 1, "what": "The stars you pick up draw a line through 6 foes near you, every 2 seconds"},
	{"id": "rung", "name": "Loose Rung", "r": 2, "what": "+2% damage for every metre you climb, up to +60%. You keep it for 20 seconds after you come down"},
	{"id": "pancakes", "name": "Stack of Pancakes", "r": 2, "what": "One more pancake for every 60 foes you beat: +3 health each, up to 40"},
	{"id": "grabclaw", "name": "Claw Machine", "r": 3, "what": "Every 9 seconds a claw comes down, takes the strongest foe near you and drops it on the others"},
	{"id": "rewind", "name": "Second Dream", "r": 3, "what": "Fall below a quarter of your health and the last 5 seconds never happened. Once in 60 seconds"},
	{"id": "loosescrew", "name": "Loose Screw", "r": 3, "what": "Your damage changes every second, from half to two and a half times"},
	{"id": "moonstruck", "name": "Moonstruck", "r": 3, "keystone": true, "toy": "keystone", "pic": "stringmoon", "what": "The moon looks twice as often and never hurts you. Get caught and every foe hits 40% harder for 8 seconds. Foes asleep in her light take nearly three times the damage", "add": {"moon": 1.0}},
	{"id": "featherweight", "name": "Featherweight", "r": 3, "keystone": true, "toy": "keystone", "pic": "airtime", "what": "You hit twice as hard while you are in the air, and half as hard on the ground. Gravity pulls you a third less"},
	{"id": "fulltilt", "name": "Full Tilt", "r": 3, "keystone": true, "toy": "keystone", "pic": "flipflops", "what": "Your damage grows with your speed: half standing still, up to 2.5 times at 22 m/s. Slower than your normal running speed, you take 50% more damage"},
	{"id": "chainreaction", "name": "Chain Reaction", "r": 3, "keystone": true, "toy": "keystone", "pic": "popcorn", "what": "Every foe you beat explodes and throws the others into the air. You attack 25% slower", "mul": {"haste": 0.75}},
	{"id": "ricochet", "name": "Ricochet Rule", "r": 3, "keystone": true, "toy": "keystone", "pic": "superball", "what": "All your shots chase foes and bounce on to 3 more. Weapons that do not shoot hit 40% softer"},
	{"id": "piedpiper", "name": "Pied Piper", "r": 3, "keystone": true, "toy": "keystone", "pic": "duckling", "dare": "TOYS_4", "what": "Your pals and toys hit three times as hard, and wagons and lambs 50% harder. Your own weapons hit 35% softer"},
	{"id": "thickskin", "name": "Thick Skin", "r": 3, "keystone": true, "toy": "keystone", "pic": "bubblewrap", "what": "One hit can never take more than 8% of your health. You never heal by yourself, except lying still under the moon", "mul": {"regen": 0.0}},
	{"id": "loadeddice", "name": "Loaded Dice", "r": 3, "keystone": true, "toy": "keystone", "pic": "jackpot", "dare": "DOORS_5", "what": "Chests and big chests are free, but offer one less choice. A chest that would offer two gives you its item"},
]



const GADGETS: Array[Dictionary] = [
	{"id": "alarm", "name": "Big Red Alarm", "what": "So loud that everybody near stands still for 3 seconds, and their shots disappear", "cd": 38.0},
	{"id": "umbrella", "name": "Grandma's Umbrella", "what": "Throws you up high and everybody else away, then you float down", "cd": 20.0},
	{"id": "cannon", "name": "Pillow Cannon", "what": "Fires pillows that chase foes and burst", "cd": 30.0},
	{"id": "snooze", "name": "Five More Minutes", "what": "Every bad dream moves at half speed for 7 seconds", "cd": 42.0},
	{"id": "magnet", "name": "Fridge Magnet", "what": "Every star and coin within 60 metres flies to you, and everybody near is pulled in", "cd": 50.0},
	{"id": "cocoa", "name": "Emergency Cocoa", "what": "Heals half your health, and nothing hurts you for 2 seconds", "cd": 60.0},
	{"id": "disco", "name": "Bedroom Disco", "what": "A ball over your head shoots coloured light at everybody for 8 seconds", "cd": 45.0},
	{"id": "duck", "name": "The Duck", "what": "A rubber duck falls out of the sky. It is very big", "cd": 28.0},
	{"id": "dice", "name": "Loaded Die", "what": "Does what two other gadgets do, picked by chance", "cd": 40.0},
	{"id": "slippers", "name": "Bunny Slippers", "what": "One hop takes you 18 metres forward, with an explosion at both ends", "cd": 9.0},
	{"id": "snowglobe", "name": "Shaken Snow Globe", "what": "Everybody near flies up, falls down hard and freezes", "cd": 30.0},
	{"id": "candle", "name": "Birthday Candle", "what": "For 10 seconds you do 50% more damage and burn whoever comes near", "cd": 45.0},
]

const PAIRS: Array[Dictionary] = [
	{"id": "patrol", "name": "Toy Soldiers", "a": "sentry", "b": "tintank", "what": "All your toys shoot 50% faster"},
	{"id": "airmail", "name": "Air Mail", "a": "airmouse", "b": "milkfly", "what": "The copter drops you a heart every 45 seconds"},
	{"id": "movie", "name": "Movie Night", "a": "matches", "b": "popcorn", "what": "The popcorn hits twice as hard, and more foes catch fire"},
	{"id": "freeze", "name": "Brain Freeze", "a": "lolly", "b": "jumper", "what": "The thread ties up 3 more foes, and more foes are chilled"},
	{"id": "moving", "name": "Moving Day", "a": "piano", "b": "anvil", "what": "A smash is followed by 3 more pianos"},
	{"id": "pins", "name": "Pins and Needles", "a": "hedgehog", "b": "blanket", "what": "While your shield is up, it stings everything close to you"},
	{"id": "elevenses", "name": "Elevenses", "a": "espresso", "b": "tea", "what": "Tea break: stand still for a second to heal 6% and attack 40% faster for 5 seconds. Once every 11 seconds", "do": "tea"},
	{"id": "snack", "name": "Midnight Snack", "a": "dentures", "b": "sponge", "what": "Beating sleepers heals 3 times as much"},
	{"id": "rush", "name": "Rush Hour", "a": "cuckoo", "b": "seconds", "what": "Cuckoos come out twice as often"},
	{"id": "money", "name": "Old Money", "a": "piggy", "b": "monocle", "what": "The more coins you carry, the more you crit"},
	{"id": "odd", "name": "Odd Pair", "a": "wellies", "b": "flipflops", "what": "Speed adds twice as much damage", "add": {"speed": 1.2}},
	{"id": "rug", "name": "Rug Burn", "a": "kneepads", "b": "matches", "what": "Sliding leaves a trail of fire"},
	{"id": "ripe", "name": "Ripe", "a": "whoopee", "b": "pogo", "what": "Jumps in the air blast 3 times as hard, and 1 more jump", "add": {"jumps": 1.0}},
	{"id": "horizon", "name": "Event Horizon", "a": "plughole", "b": "vacuum", "what": "The plughole is bigger, stronger, and swallows shots"},
	{"id": "solo", "name": "Solo Night", "a": "kazoo", "b": "pocketwatch", "what": "Skills are free 30% of the time"},
	{"id": "salad", "name": "Fruit Salad", "a": "prism", "b": "cocktail", "what": "Twice as many shots split in two"},
	{"id": "snowday", "name": "Snow Day", "a": "snooze", "b": "snowglobe", "what": "The snooze button works twice as often, and freezes too"},
	{"id": "diet", "name": "Balanced Diet", "a": "cheese", "b": "vitamin", "what": "Moon Cheese counts double"},
	{"id": "stage", "name": "Main Stage", "a": "speaker", "b": "tophat", "what": "+15% size, and 8% of hits stun", "add": {"size": 0.15}},
	{"id": "fulltime", "name": "Full Time", "a": "confetti", "b": "whistle", "what": "Twice the firecrackers, and they go for the biggest foes"},
	{"id": "lava", "name": "Spicy Toast", "a": "yeast", "b": "pepper", "what": "Twice as many shots blow up, and grown shots blow up bigger"},
	{"id": "pinball", "name": "Pinball", "a": "superball", "b": "fridge", "what": "Shots bounce on to 3 more foes"},
	{"id": "soda", "name": "Soda Fountain", "a": "fizz", "b": "straw", "what": "Shaken Fizz keeps fizzing for 24 hops"},
	{"id": "family", "name": "Family Photo", "a": "twin", "b": "duckling", "what": "Your followers hit twice as hard"},
	{"id": "slush", "name": "Trampoline Park", "a": "anvil", "b": "pogo", "what": "Every bounce goes off like a small smash"},
	{"id": "brass", "name": "Brass Section", "a": "kazoo", "b": "honk", "what": "Honk: 1 more honk. Using a skill honks all around you", "w": {"count": 1}, "do": "brass"},
	{"id": "pudding", "name": "Pudding", "a": "sponge", "b": "spoon", "what": "Big Spoon: +25% reach. Every third swing throws a spoon across the field", "w": {"size": 1.25}, "do": "throw"},
	{"id": "drop", "name": "Drop It", "a": "speaker", "b": "bass", "what": "Bass Drop: 1 more beat. Every beat stuns for a moment", "w": {"count": 1}, "do": "stun"},
	{"id": "goalposts", "name": "Jumpers for Goalposts", "a": "jumper", "b": "needles", "what": "Knitting Needles: 2 more needles", "w": {"count": 2}},
	{"id": "relight", "name": "Do Not Relight", "a": "matches", "b": "crackers", "what": "Firecrackers: 1 more. Every blast leaves fire on the ground", "w": {"count": 1}, "do": "fire"},
	{"id": "slushie", "name": "Slushie", "a": "lolly", "b": "bubble", "what": "Bubble Blaster: 1 more bubble, +30% damage", "w": {"count": 1, "dmg": 1.3}},
	{"id": "circus", "name": "Three-ring Circus", "a": "tophat", "b": "cymbals", "what": "Crash Cymbals: 1 more cymbal. Every third ring flies out to the crowd and comes back", "w": {"count": 1}, "do": "throw"},
	{"id": "cling", "name": "Static Cling", "a": "blanket", "b": "wool", "what": "Woolly Static: 1 more bolt, +30% damage", "w": {"count": 1, "dmg": 1.3}},
	{"id": "slippery", "name": "Slippery", "a": "kneepads", "b": "banana", "what": "Boomerbanana: 1 more banana. Starting a slide throws two bananas out to the sides", "w": {"count": 1}, "do": "slide"},
	{"id": "strike", "name": "Strike", "a": "bowling", "b": "marble", "what": "Lost Marble: 1 more marble, +40% size", "w": {"count": 1, "size": 1.4}},
	{"id": "brew", "name": "Proper Brew", "a": "tea", "b": "kettle", "what": "Angry Kettle: 1 more cloud. Standing in your own steam heals you", "w": {"count": 1}, "do": "heal"},
	{"id": "floor", "name": "Dance Floor", "a": "flipflops", "b": "disco", "what": "Disco Ball: 1 more beam, +35% damage", "w": {"count": 1, "dmg": 1.35}},
	{"id": "origami", "name": "Origami", "a": "receipt", "b": "planes", "what": "Paper Planes: 2 more planes, +20% damage", "w": {"count": 2, "dmg": 1.2}},
	{"id": "highbeam", "name": "High Beam", "a": "sparebatt", "b": "torch", "what": "Under-cover Torch: +40% reach. Foes that stay in the beam fall asleep", "w": {"size": 1.4}, "do": "sleep"},
	{"id": "bait", "name": "Bait", "a": "cheese", "b": "mousetrap", "what": "Mousetrap: 1 more trap. Traps pull foes in before they snap", "w": {"count": 1}, "do": "pull"},
	{"id": "teaparty", "name": "Tea Party", "a": "eggtimer", "b": "tea", "what": "The Egg Timer goes off twice as often, and heals you"},
	{"id": "casino", "name": "High Roller", "a": "jackpot", "b": "penny", "what": "Every 10th foe you beat pays out"},
	{"id": "eclipse", "name": "Eclipse", "a": "stringmoon", "b": "lantern", "what": "A second moon, the other way round"},
	{"id": "victoria", "name": "Victoria Sponge", "a": "jamjar", "b": "sponge", "what": "Standing in your own jam heals you"},
	{"id": "playtime", "name": "Playtime", "a": "hopscotch", "b": "pogo", "what": "Hops count double, and 1 more jump", "add": {"jumps": 1.0}},
	{"id": "rally", "name": "Domino Rally", "a": "domino", "b": "popcorn", "what": "Dominoes fall on 3 foes at once"},
	{"id": "mirrorball", "name": "Mirror Ball", "a": "handmirror", "b": "disco", "what": "Disco Ball: 1 more beam, +30% reach", "w": {"count": 1, "size": 1.3}},
	{"id": "burning", "name": "Burning Glass", "a": "magnifier", "b": "torch", "what": "Under-cover Torch: 1 more beam, +30% damage", "w": {"count": 1, "dmg": 1.3}},
	{"id": "walkies", "name": "Walk the Dog", "a": "yoyo", "b": "superball", "what": "2 more yo-yos every time"},
	{"id": "poppop", "name": "Pop Pop", "a": "popcorn", "b": "popgun", "what": "Popgun: 1 more cork. Every cork goes off where it stops", "w": {"count": 1}, "do": "blast"},
	{"id": "montage", "name": "Training Montage", "a": "jumprope", "b": "mitts", "what": "Boxing Mitts: every hop you land in time throws a punch both ways", "do": "hop"},
	{"id": "soldiers", "name": "Egg and Soldiers", "a": "eggcup", "b": "lasttoast", "what": "The Egg Cup is back twice as fast"},
	{"id": "seventies", "name": "Seventies Night", "a": "lavalamp", "b": "disco", "what": "Disco Ball: 1 more beam, +30% damage", "w": {"count": 1, "dmg": 1.3}},
	{"id": "forecast", "name": "Shipping Forecast", "a": "thunderjar", "b": "seashell", "what": "Lightning strikes 4 more foes"},
	{"id": "onbeat", "name": "On the Beat", "a": "metronome", "b": "bass", "what": "Bass Drop: 1 more beat, +20% damage", "w": {"count": 1, "dmg": 1.2}},
	{"id": "surprise", "name": "Surprise!", "a": "cake", "b": "confetti", "what": "The Birthday Cake goes off twice"},
	{"id": "steamtrain", "name": "Steam Railway", "a": "toytrain", "b": "kettle", "what": "Angry Kettle: 1 more cloud, +25% size", "w": {"count": 1, "size": 1.25}},
]


const SETS: Dictionary = {
	"breakfast": {"name": "The Full English", "what": "You grow. +40 health, +15% size, 0.8 more healing a second", "hat": "i_pan", "hat_size": 0.55, "scale": 1.28, "add": {"hp": 40.0, "size": 0.15, "regen": 0.8}, "of": ["espresso", "tea", "vitamin", "sponge", "gravy", "popcorn", "seconds", "yeast", "fizz", "cheese", "jamjar", "eggtimer", "cutlery", "eggcup", "lasttoast"]},
	"bed": {"name": "Sleepwalker", "what": "Nothing hurts you for 1.2 seconds after a skill, and foes near you are slower", "hat": "i_cap", "hat_size": 0.75, "scale": 1.0, "of": ["blanket", "snooze", "nurse", "pocketwatch", "lolly", "jumper", "snowglobe", "lantern", "stringmoon", "lightsleep"]},
	"band": {"name": "One-man Band", "what": "You play a loud note every 3 seconds", "hat": "i_tophat", "hat_size": 0.6, "scale": 1.0, "of": ["kazoo", "whistle", "speaker", "confetti", "piano", "vinyl", "tophat", "metronome"]},
	"zoo": {"name": "Zookeeper", "what": "2 more moths, and followers hit twice as hard", "hat": "i_duckling", "hat_size": 0.5, "scale": 1.0, "of": ["hedgehog", "moth", "duckling", "twin", "piggy", "cuckoo", "nightowl", "butterfingers"]},
	"feet": {"name": "Happy Feet", "what": "+2 speed, 1 more jump, and smash after smash hits at full strength", "hat": "i_wellies", "hat_size": 0.5, "scale": 1.0, "add": {"speed": 2.0, "jumps": 1.0}, "of": ["wellies", "flipflops", "kneepads", "pogo", "whoopee", "anvil", "slippers", "pedometer", "hopscotch", "cannonball", "restless", "airtime", "jumprope"]},
	"party": {"name": "Birthday Kid", "what": "+30% luck, 1 more shot from every weapon, and a present every 25 seconds", "hat": "i_crown", "hat_size": 0.6, "scale": 1.0, "add": {"luck": 0.3, "count": 1.0}, "of": ["balloon", "crown", "confetti", "jackpot", "goldstars", "penny", "wishbone", "wishstar", "growth", "cake"]},
}

const STAGES: Array[Dictionary] = [
	{"id": "downs", "shape": "hills", "name": "Dewy Downs", "line": "Where the sheep are supposed to stay", "bosses": [12, 44, 100],
		"foes": [[0, 0.0, 9.0], [1, 1.0, 3.0], [26, 0.8, 2.5]],
		"crew": {12: [[4, 0.7, 4.0], [65, 1.6, 3.0], [2, 2.0, 3.0], [7, 3.6, 1.4]], 44: [[68, 0.2, 6.0], [66, 0.7, 5.0], [67, 1.8, 3.0], [5, 4.2, 1.6]], 100: [[98, 0.5, 5.0], [1, 1.0, 3.0], [2, 2.6, 2.5]]},
		"big": ["mesa1", "mesa2", "arch"], "rocks": ["mesa3"], "trees": ["oak", "oak", "pine", "pine", "shroom", "grave", "pumpkin"],
		"grass": [Color("2a8a86"), Color("62c088")], "bloom": Color("9c7ae0"), "flower": Color("fff0fa"), "soil": [Color("e07cb4"), Color("43368e")], "path": Color("d89aa4"), "fog": [Color("b4b4f0"), Color("f6cfe4")], "sky": [Color("4f6fe0"), Color("f0bce4")], "cloud": Color("fff4fb"), "sun": Color("fff0d6"), "shade": Color("5a52bc"), "rim": Color("ffe2f2"),
		"sun_dir": Vector3(-0.45, 0.72, 0.52), "fog_range": Vector4(34, 190, 0.8, 0.0), "bumps": 1.0, "steps": 5.0, "music": "downs", "next": ["dunes", "toybox", "bath", "garden"]},
	{"id": "dunes", "name": "Crumpled Dunes", "line": "Somebody never makes their bed", "bosses": [13, 45],
		"foes": [[2, 0.0, 5.0], [26, 0.6, 3.0], [11, 1.6, 2.0]],
		"crew": {13: [[27, 1.0, 2.5], [24, 0.8, 3.5], [61, 2.5, 1.5]], 45: [[69, 0.0, 8.0], [9, 1.2, 2.2], [1, 0.0, 4.0]]},
		"big": ["dune1", "dune2", "ribs"], "rocks": ["dune3"], "trees": ["pillowcactus", "pillowcactus", "deadtree"],
		"grass": [Color("d87c66"), Color("f6bc80")], "bloom": Color("ea7aa4"), "flower": Color("fff4dc"), "soil": [Color("ff8674"), Color("6a3488")], "path": Color("f8d49c"), "fog": [Color("ffb29c"), Color("ffdca8")], "sky": [Color("5c50c4"), Color("ffbe94")], "cloud": Color("ffeadc"), "sun": Color("fff0d0"), "shade": Color("8a4cae"), "rim": Color("fff0c0"),
		"sun_dir": Vector3(0.62, 0.5, 0.4), "fog_range": Vector4(30, 180, 0.82, 0.01), "bumps": 1.35, "steps": 0.0, "music": "dunes", "next": ["bog", "kitchen", "attic", "funfair"]},
	{"id": "bog", "name": "Nightlight Bog", "line": "Please do not feed the lamps", "bosses": [14, 46],
		"foes": [[29, 0.0, 5.0], [4, 0.0, 4.0], [9, 0.6, 2.6], [10, 0.9, 2.5]],
		"crew": {14: [[3, 0.0, 6.0], [70, 0.2, 5.0], [11, 1.6, 2.0]], 46: [[71, 0.0, 8.0], [8, 0.3, 3.5]]},
		"big": ["bog1", "ruin", "ruin"], "rocks": ["bog2"], "trees": ["deadtree", "deadtree", "grave", "grave", "grave", "pumpkin", "lampshroom", "pine"],
		"grass": [Color("1c6c66"), Color("46b88e")], "bloom": Color("5c58c8"), "flower": Color("a8fff0"), "glowing": 0.8, "soil": [Color("4c5cbc"), Color("1a1444")], "path": Color("766cb4"), "fog": [Color("2a4678"), Color("5a48a4")], "sky": [Color("0c0c30"), Color("4a3a94")], "cloud": Color("6458a8"), "sun": Color("b8ccff"), "shade": Color("3c3ca4"), "rim": Color("9af0e0"),
		"sun_dir": Vector3(-0.3, 0.8, -0.45), "fog_range": Vector4(20, 140, 0.9, 0.02), "bumps": 0.8, "steps": 3.5, "music": "bog", "next": ["far", "laundry", "fishbowl"]},
	{"id": "far", "shape": "craters", "name": "The Far Side", "line": "The moon can see you from here", "bosses": [15],
		"foes": [[0, 0.0, 7.0], [72, 0.0, 6.0], [30, 0.0, 3.5], [10, 0.0, 3.5], [5, 0.3, 2.5], [11, 0.6, 2.0]],
		"big": ["lune1", "ruin", "halo"], "rocks": ["lune2"], "trees": ["column", "column", "column", "deadtree", "grave"],
		"grass": [Color("7c6cb4"), Color("c0aade")], "bloom": Color("e088b4"), "flower": Color("fff0b8"), "glowing": 0.35, "soil": [Color("c06aa8"), Color("2a184e")], "path": Color("e4c0bc"), "fog": [Color("6a2c6c"), Color("d2527e")], "sky": [Color("160828"), Color("b23a6c")], "cloud": Color("7c2c5c"), "sun": Color("ffdcc8"), "shade": Color("6a3c98"), "rim": Color("ffc0b8"),
		"sun_dir": Vector3(0.35, 0.62, -0.6), "fog_range": Vector4(26, 180, 0.85, 0.01), "bumps": 1.1, "steps": 4.0, "music": "far", "gravity": 0.72, "next": ["cloud", "drawer", "globe", "library"], "end": ["The moon is asleep", "For now. Somebody left a light on upstairs."]},
	{"id": "toybox", "shape": "boards", "name": "The Toybox", "line": "Put everything back when you are done", "bosses": [16, 47, 101],
		"foes": [[21, 0.0, 5.0], [31, 0.0, 5.0], [7, 0.8, 2.0]],
		"crew": {16: [[73, 0.0, 7.0], [26, 0.2, 3.0]], 47: [[74, 0.0, 7.0], [2, 0.2, 3.0]], 101: [[99, 0.0, 6.0], [24, 0.2, 3.0]]},
		"big": ["ringtower", "topper", "ringtower"], "rocks": ["mesa3"], "trees": ["skittle", "skittle", "pinwheel", "pinwheel", "pumpkin"],
		"grass": [Color("2a6cc0"), Color("5cb8de")], "bloom": Color("e8709c"), "flower": Color("fff6d0"), "soil": [Color("f08a4c"), Color("9a2e6c")], "path": Color("eec27c"), "fog": [Color("a8d8ff"), Color("ffe0c0")], "sky": [Color("2f6fe0"), Color("ffd8b8")], "cloud": Color("fff6e4"), "sun": Color("fff2d0"), "shade": Color("4a5ac8"), "rim": Color("fff0d0"),
		"sun_dir": Vector3(0.4, 0.74, 0.5), "fog_range": Vector4(34, 190, 0.8, 0.0), "bumps": 0.9, "steps": 4.0, "music": "toybox", "next": ["bog", "kitchen", "attic", "funfair"], "how": "Beat the boss of the Crumpled Dunes"},
	{"id": "kitchen", "shape": "tables", "name": "Midnight Kitchen", "line": "Only a small snack", "bosses": [17, 48],
		"foes": [[22, 0.0, 6.0], [32, 0.4, 3.0], [8, 0.8, 2.5]],
		"crew": {17: [[76, 0.0, 10.0], [9, 0.8, 2.6], [6, 0.6, 2.4]], 48: [[77, 0.0, 6.0], [25, 0.3, 4.5]]},
		"big": ["teapot", "dishes", "dishes"], "rocks": ["bog2"], "trees": ["fork", "fork", "cake", "cake", "lampshroom"],
		"grass": [Color("285a86"), Color("62bcc4")], "bloom": Color("f0b868"), "flower": Color("fff6d8"), "glowing": 0.35, "soil": [Color("f0a468"), Color("54264e")], "path": Color("f6e6c8"), "fog": [Color("28487e"), Color("6aa0b8")], "sky": [Color("0c1034"), Color("3c5a94")], "cloud": Color("5a78b0"), "sun": Color("ffe8b0"), "shade": Color("3a48a0"), "rim": Color("c8fff4"),
		"sun_dir": Vector3(-0.42, 0.62, 0.5), "fog_range": Vector4(24, 160, 0.84, 0.01), "bumps": 1.1, "steps": 4.5, "music": "kitchen", "next": ["far", "laundry", "fishbowl"], "how": "Beat the boss of the Nightlight Bog"},
	{"id": "cloud", "tall": true, "name": "Cloud Nine", "line": "Do not look down. The good things are at the very top", "bosses": [18, 49],
		"foes": [[0, 0.0, 6.0], [23, 0.0, 4.5], [26, 0.0, 3.0], [2, 0.0, 3.0]],
		"crew": {18: [[34, 0.0, 6.0], [5, 0.2, 3.0], [31, 0.2, 3.0]], 49: [[78, 0.0, 6.0], [33, 0.2, 2.6], [35, 0.4, 3.0]]},
		"big": ["cumulus", "harp", "cumulus"], "rocks": ["lune2"], "trees": ["quill", "quill", "nightbell", "nightbell", "column"],
		"grass": [Color("8478d4"), Color("d2bcf0")], "bloom": Color("f092c4"), "flower": Color("ffffff"), "glowing": 0.15, "soil": [Color("a4b4f4"), Color("5c58c8")], "path": Color("f0cc90"), "fog": [Color("aebcf6"), Color("eccdf0")], "sky": [Color("4f9cff"), Color("ffe0f0")], "cloud": Color("ffffff"), "sun": Color("fff6d8"), "shade": Color("7a78e0"), "rim": Color("ffffff"),
		"sun_dir": Vector3(0.3, 0.8, 0.42), "fog_range": Vector4(34, 180, 0.84, 0.0), "bumps": 1.25, "steps": 5.0, "music": "cloud", "gravity": 0.66, "next": ["day", "school", "board"], "how": "Beat the Moon", "end": ["Sweet dreams", "All the good ones are out again. It is getting light outside."]},
	{"id": "drawer", "shape": "folds", "name": "The Bottom Drawer", "line": "So this is where it all went", "bosses": [19, 50],
		"foes": [[24, 0.0, 6.0], [39, 0.0, 5.0], [27, 0.0, 5.0]],
		"crew": {19: [[79, 0.0, 5.0], [2, 0.0, 3.0]], 50: [[34, 0.0, 7.0], [80, 0.0, 5.0]]},
		"big": ["spool", "thimble", "spool"], "rocks": ["dune3"], "trees": ["buttons", "buttons", "pegs", "pegs", "deadtree"],
		"grass": [Color("1c5458"), Color("5c9c7c")], "bloom": Color("e09448"), "flower": Color("ffe0b0"), "glowing": 0.3, "soil": [Color("d07a48"), Color("2e1236")], "path": Color("e0b080"), "fog": [Color("40204e"), Color("8a4a5c")], "sky": [Color("160a24"), Color("74304a")], "cloud": Color("8a4058"), "sun": Color("ffd0a0"), "shade": Color("5a2a86"), "rim": Color("ffc890"),
		"sun_dir": Vector3(-0.55, 0.56, 0.36), "fog_range": Vector4(20, 140, 0.88, 0.02), "bumps": 1.2, "steps": 3.5, "music": "drawer", "next": ["day", "school", "board"], "how": "Beat the Moon in a run that went through the Toybox or the Midnight Kitchen", "end": ["Everything in its place", "A pair at last. And there is light under the door."]},
	{"id": "day", "shape": "quilt", "name": "Broad Daylight", "line": "Five more minutes will not save you", "bosses": [20],
		"foes": [[35, 0.0, 6.0], [25, 0.0, 5.0], [3, 0.0, 5.0], [22, 0.0, 4.0], [32, 0.2, 3.0], [23, 0.4, 2.5]],
		"big": ["bedlamp", "curtain", "bedlamp"], "rocks": ["mesa3"], "trees": ["sunflower", "sunflower", "toothbrush", "oak", "skittle"],
		"grass": [Color("2f8a44"), Color("98c444")], "bloom": Color("f09a38"), "flower": Color("ffffff"), "soil": [Color("f09a64"), Color("a83e72")], "path": Color("f0cc88"), "fog": [Color("bfe6ff"), Color("fff2bc")], "sky": [Color("1f8cf8"), Color("fff0b4")], "cloud": Color("ffffff"), "sun": Color("fff0b0"), "shade": Color("4a72d0"), "rim": Color("fffbe0"), "sunny": true,
		"sun_dir": Vector3(0.0, 0.56, -0.8), "fog_range": Vector4(36, 200, 0.8, 0.0), "bumps": 1.0, "steps": 4.0, "music": "day", "next": [], "how": "Beat the bosses of Cloud Nine and the Bottom Drawer", "end": ["Good morning", "You did it. You are up. There is nobody left to wake."]},
	{"id": "bath", "shape": "basin", "name": "The Long Bath", "line": "The water is lovely. Do not ask what is in it", "bosses": [51, 52],
		"foes": [[37, 0.3, 3.5], [38, 0.4, 3.5], [6, 0.8, 2.6]],
		"crew": {51: [[36, 0.0, 9.0], [28, 0.5, 3.0]], 52: [[81, 0.0, 9.0], [36, 0.0, 3.0]]},
		"big": ["bigtap", "shampoo", "shampoo"], "rocks": ["mesa3"], "trees": ["sponge", "sponge", "plunger", "plunger"],
		"grass": [Color("1f7a94"), Color("7ad8cc")], "bloom": Color("ff9ac4"), "flower": Color("ffffff"), "glowing": 0.15, "soil": [Color("ffc0b0"), Color("7a4aa8")], "path": Color("f4e4c4"), "fog": [Color("7ac0d8"), Color("e8d0e0")], "sky": [Color("2a8ab8"), Color("ffd8e0")], "cloud": Color("f8feff"), "sun": Color("fff6e0"), "shade": Color("3a5ab8"), "rim": Color("e8ffff"),
		"sun_dir": Vector3(0.36, 0.72, -0.52), "fog_range": Vector4(30, 170, 0.82, 0.01), "bumps": 0.95, "steps": 4.0, "music": "bath", "next": ["bog", "kitchen", "attic", "funfair"], "how": "Beat the boss of the Toybox"},
	{"id": "attic", "shape": "planks", "name": "The Attic", "line": "Nobody has been up here for years. Nobody alive", "bosses": [53, 54],
		"foes": [[39, 0.0, 5.0], [40, 0.3, 3.0], [34, 0.0, 4.0]],
		"crew": {53: [[82, 0.0, 5.0], [2, 0.0, 6.0]], 54: [[83, 0.0, 6.0], [21, 0.4, 3.0], [7, 0.8, 1.8]]},
		"big": ["oldtrunk", "gramophone", "oldtrunk"], "rocks": ["bog2"], "trees": ["boxpile", "boxpile", "hatstand", "hatstand", "lampshroom"],
		"grass": [Color("5a4a8a"), Color("a888b8")], "bloom": Color("e8b060"), "flower": Color("fff0d0"), "glowing": 0.3, "soil": [Color("b87850"), Color("3a1e4a")], "path": Color("d8b088"), "fog": [Color("4a3a6a"), Color("b08078")], "sky": [Color("1c1238"), Color("a05a5a")], "cloud": Color("8a6080"), "sun": Color("ffe0a8"), "shade": Color("4a3a98"), "rim": Color("ffd8a0"),
		"sun_dir": Vector3(-0.5, 0.58, -0.42), "fog_range": Vector4(22, 150, 0.86, 0.02), "bumps": 1.05, "steps": 4.5, "music": "attic", "next": ["far", "laundry", "fishbowl"], "how": "Beat the boss of the Midnight Kitchen"},
	{"id": "globe", "shape": "mountain", "name": "The Snow Globe", "line": "Somebody keeps shaking it", "bosses": [55, 56],
		"foes": [[43, 0.0, 6.0], [41, 0.1, 4.0]],
		"crew": {55: [[84, 0.0, 6.0], [21, 0.2, 4.0]], 56: [[42, 0.0, 6.0], [23, 0.3, 3.0]]},
		"big": ["cottage", "snowpine", "snowpine"], "rocks": ["lune2"], "trees": ["candycane", "candycane", "bauble", "snowpine"],
		"grass": [Color("88a8e8"), Color("e8f2ff")], "bloom": Color("a8c0ff"), "flower": Color("ffffff"), "glowing": 0.2, "soil": [Color("8ab0f0"), Color("3a3a9a")], "path": Color("c8d8f8"), "fog": [Color("6a88d0"), Color("d0c0f0")], "sky": [Color("1a2a78"), Color("c088d8")], "cloud": Color("d8e0ff"), "sun": Color("fff0e0"), "shade": Color("4a50c0"), "rim": Color("ffffff"),
		"sun_dir": Vector3(-0.34, 0.66, 0.54), "fog_range": Vector4(26, 160, 0.86, 0.01), "bumps": 1.15, "steps": 4.5, "music": "globe", "gravity": 0.9, "next": ["day", "school", "board"], "how": "Beat the Moon in a run that went through the Long Bath or the Attic", "end": ["Settled", "The snow has come down at last. Quick, before somebody picks it up again."]},
	{"id": "funfair", "shape": "track", "name": "The Funfair", "line": "It left town years ago. Nobody told the lights", "bosses": [62], "dare": "SET_1",
		"foes": [[58, 0.0, 7.0], [57, 0.2, 3.5], [85, 0.4, 3.5], [73, 0.2, 3.0], [7, 0.8, 2.0]],
		"big": ["bigtop", "carousel", "carousel"], "rocks": ["mesa3"], "trees": ["lollipop", "lollipop", "balloons", "balloons", "candycane", "pinwheel"],
		"grass": [Color("1e3f86"), Color("4a94b8")], "bloom": Color("9a68e0"), "flower": Color("ffe88a"), "glowing": 0.6, "soil": [Color("f0608c"), Color("3a1a6a")], "path": Color("ffcf8a"), "fog": [Color("4a2a90"), Color("e86aa8")], "sky": [Color("180c48"), Color("d0509a")], "cloud": Color("a858b8"), "sun": Color("ffe0c0"), "shade": Color("4a30b0"), "rim": Color("ffc8f0"),
		"sun_dir": Vector3(0.48, 0.66, 0.44), "fog_range": Vector4(28, 180, 0.84, 0.01), "bumps": 0.95, "steps": 4.0, "music": "funfair", "next": ["far", "laundry", "fishbowl"], "how": "Turn into something: carry three things of a kind"},
	{"id": "library", "shape": "aisles", "name": "The Night Library", "line": "Your book is forty years late", "bosses": [63], "dare": "ROGUES_10",
		"foes": [[59, 0.0, 7.0], [60, 0.0, 5.0], [86, 0.1, 4.0], [8, 0.0, 3.0], [5, 0.4, 2.0]],
		"big": ["shelves", "bookstack", "shelves"], "rocks": ["bog2"], "trees": ["candles", "candles", "inkpot", "quill", "bedlamp"],
		"grass": [Color("1e4a4a"), Color("4a8a6a")], "bloom": Color("d0a050"), "flower": Color("fff4c8"), "glowing": 0.45, "soil": [Color("b06a4a"), Color("2a1640")], "path": Color("e8c890"), "fog": [Color("1c3050"), Color("7a5a70")], "sky": [Color("0a0e2c"), Color("5a3a5a")], "cloud": Color("5a5078"), "sun": Color("ffdca0"), "shade": Color("2e3a90"), "rim": Color("ffe8b0"),
		"sun_dir": Vector3(-0.4, 0.7, 0.46), "fog_range": Vector4(22, 150, 0.86, 0.02), "bumps": 1.15, "steps": 5.0, "music": "library", "next": ["day", "school", "board"], "how": "Beat 10 different bosses", "end": ["The end", "And they all slept soundly. Please return this ending within three weeks."]},
	{"id": "under", "shape": "pillars", "name": "Under the Bed", "line": "So this is who was knocking", "bosses": [64], "secret": true,
		"foes": [[61, 0.0, 8.0], [27, 0.0, 6.0], [39, 0.0, 4.0], [24, 0.0, 4.0], [82, 0.2, 3.0], [10, 0.0, 3.0]],
		"big": ["bedpost", "slipper", "bedpost"], "rocks": ["dune3"], "trees": ["dustpile", "dustpile", "lostsock", "lostsock", "buttons"],
		"grass": [Color("5a4650"), Color("a08c84")], "bloom": Color("8a5ab8"), "flower": Color("ff8ac0"), "glowing": 0.7, "soil": [Color("b0683c"), Color("1c0c24")], "path": Color("cfa67c"), "fog": [Color("1a0c30"), Color("5a2a7a")], "sky": [Color("060210"), Color("40186a")], "cloud": Color("3a1a5a"), "sun": Color("d8c0ff"), "shade": Color("3a2090"), "rim": Color("e0a0ff"),
		"sun_dir": Vector3(0.3, 0.76, 0.5), "fog_range": Vector4(20, 135, 0.9, 0.02), "bumps": 1.2, "steps": 3.5, "music": "under", "next": ["cloud", "drawer", "globe", "library"], "how": "It is a secret"},
	{"id": "garden", "shape": "beds", "name": "The Back Garden", "line": "Somebody has been watering the mushrooms", "bosses": [106],
		"foes": [[103, 0.0, 7.0], [9, 0.3, 3.0], [66, 0.2, 3.5], [29, 0.6, 2.5], [80, 0.9, 2.5]],
		"big": ["wateringcan", "toadstool", "toadstool"], "rocks": ["bog1", "mesa3"], "trees": ["toadstool", "flowerpot", "flowerpot", "sunflower", "shroom"],
		"grass": [Color("1c5a4e"), Color("5aa86a")], "bloom": Color("ff8ac0"), "flower": Color("fff4c0"), "glowing": 0.55, "soil": [Color("a8603c"), Color("3a1c4a")], "path": Color("e0c090"), "fog": [Color("2a4a7a"), Color("a878b8")], "sky": [Color("141a4c"), Color("c07ab0")], "cloud": Color("8a6ab8"), "sun": Color("e8f0ff"), "shade": Color("2c3a98"), "rim": Color("c8f0d8"),
		"sun_dir": Vector3(-0.44, 0.68, -0.4), "fog_range": Vector4(26, 165, 0.86, 0.02), "bumps": 1.0, "steps": 4.0, "music": "garden", "next": ["bog", "kitchen", "attic", "funfair"], "how": "Beat the boss of Dewy Downs three times"},
	{"id": "laundry", "shape": "waves", "name": "The Laundry Room", "line": "One of every pair never comes back", "bosses": [105],
		"foes": [[102, 0.0, 7.0], [24, 0.0, 5.0], [37, 0.3, 3.5], [34, 0.5, 2.5], [27, 0.6, 2.5]],
		"big": ["machine", "washline", "machine"], "rocks": ["mesa3"], "trees": ["soapbox", "soapbox", "washline", "pegs", "lostsock"],
		"grass": [Color("3a88a8"), Color("a8dcd8")], "bloom": Color("ffb0a0"), "flower": Color("ffffff"), "glowing": 0.25, "soil": [Color("f0a890"), Color("5a3a8a")], "path": Color("fbe8d0"), "fog": [Color("7ab8cc"), Color("f0c8c8")], "sky": [Color("3a7ab0"), Color("ffd0c0")], "cloud": Color("ffffff"), "sun": Color("fff0dc"), "shade": Color("4a60b0"), "rim": Color("fff4e8"),
		"sun_dir": Vector3(0.42, 0.74, 0.4), "fog_range": Vector4(28, 165, 0.84, 0.01), "bumps": 1.0, "steps": 4.0, "music": "laundry", "next": ["cloud", "drawer", "library"], "how": "Beat the boss of the Long Bath"},
	{"id": "school", "shape": "rows", "name": "The School Dream", "line": "You are late, and you forgot your shoes", "bosses": [107],
		"foes": [[104, 0.0, 7.0], [31, 0.0, 4.0], [60, 0.2, 3.5], [59, 0.3, 3.5], [3, 0.5, 2.5], [86, 0.8, 2.5]],
		"big": ["blackboard", "schooldesk", "schooldesk"], "rocks": ["bog2"], "trees": ["schooldesk", "bigapple", "inkpot", "quill", "candles"],
		"grass": [Color("c8783c"), Color("ffd98a")], "bloom": Color("6ad0c0"), "flower": Color("fffbe8"), "glowing": 0.3, "soil": [Color("e8685a"), Color("5a2a70")], "path": Color("fff0c0"), "fog": [Color("a888c8"), Color("ffd0a8")], "sky": [Color("5058b8"), Color("ffb898")], "cloud": Color("ffe8d0"), "sun": Color("ffecc0"), "shade": Color("504898"), "rim": Color("fff0c0"),
		"sun_dir": Vector3(-0.52, 0.6, 0.38), "fog_range": Vector4(28, 165, 0.84, 0.01), "bumps": 1.0, "steps": 4.0, "music": "school", "next": [], "how": "Beat the boss of the Laundry Room", "end": ["Class dismissed", "It was only a dream. There is no exam. You left school years ago."]},
	{"id": "fishbowl", "shape": "bowl", "dare": "TOP_STEP", "name": "The Fishbowl", "line": "Three seconds round, and it is all new again", "bosses": [111],
		"foes": [[108, 0.0, 7.0], [36, 0.0, 4.0], [22, 0.3, 3.0], [2, 0.4, 3.0], [34, 0.7, 2.0]],
		"big": ["castle", "sunkchest", "castle"], "rocks": ["mesa2"], "trees": ["kelp", "kelp", "kelp", "bubble", "bauble"],
		"grass": [Color("2a9a9a"), Color("ffe0a0")], "bloom": Color("ff8a6a"), "flower": Color("fff4d8"), "glowing": 0.45, "soil": [Color("ff9a70"), Color("1a4a78")], "path": Color("fff0c8"), "fog": [Color("3a9ab8"), Color("8ae0d8")], "sky": [Color("1a5a9a"), Color("a0f0e0")], "cloud": Color("d0fff4"), "sun": Color("e8fff0"), "shade": Color("205a90"), "rim": Color("c8fff0"),
		"sun_dir": Vector3(0.2, 0.9, 0.36), "fog_range": Vector4(18, 135, 0.9, 0.02), "bumps": 1.0, "steps": 4.0, "music": "fishbowl", "gravity": 0.62, "next": ["cloud", "globe", "library", "board"], "how": "Climb a stair of islands to the very top"},
	{"id": "board", "shape": "chess", "name": "The Board Game", "line": "They left in the middle of a turn", "bosses": [112],
		"foes": [[109, 0.0, 7.0], [21, 0.0, 3.5], [1, 0.2, 3.5], [23, 0.3, 3.0], [59, 0.6, 2.5]],
		"big": ["rook", "cardtent", "bigdie"], "rocks": ["mesa1"], "trees": ["rook", "bigdie", "skittle", "candles", "cardtent"],
		"grass": [Color("6a3a7a"), Color("f0d0b0")], "bloom": Color("d8506a"), "flower": Color("ffe8a8"), "glowing": 0.2, "soil": [Color("d8a060"), Color("3a1c50")], "path": Color("ffe4b8"), "fog": [Color("8a5a98"), Color("f8b890")], "sky": [Color("4a2878"), Color("ffb088")], "cloud": Color("ffe0c8"), "sun": Color("ffdca8"), "shade": Color("50307a"), "rim": Color("ffe0a8"),
		"sun_dir": Vector3(-0.44, 0.62, 0.48), "fog_range": Vector4(30, 175, 0.84, 0.01), "bumps": 1.0, "steps": 4.0, "music": "board", "next": [], "how": "Beat the boss of the Snow Globe", "end": ["Good game", "Somebody has put the pieces back in the box. Same time tomorrow?"]},
	{"id": "over", "shape": "milky", "secret": true, "moon_at": 0.01, "name": "The Milky Way", "line": "She jumped over, and never came back down", "bosses": [113],
		"foes": [[110, 0.0, 7.0], [0, 0.0, 4.0], [73, 0.2, 3.0], [23, 0.4, 2.5], [2, 0.6, 2.5]],
		"big": ["pail", "halo", "cumulus"], "rocks": ["lune1"], "trees": ["starbloom", "starbloom", "moonfence", "nightbell", "pail"],
		"grass": [Color("5a4ab8"), Color("e8dcff")], "bloom": Color("ffb8e0"), "flower": Color("fff8d0"), "glowing": 0.85, "soil": [Color("b8a0ff"), Color("2a1c6a")], "path": Color("fffaf0"), "fog": [Color("5a4aa8"), Color("c8b8ff")], "sky": [Color("100c3a"), Color("8a78e0")], "cloud": Color("e8e0ff"), "sun": Color("f4f0ff"), "shade": Color("3a2a90"), "rim": Color("ffffff"),
		"sun_dir": Vector3(0.1, 0.66, -0.62), "fog_range": Vector4(30, 190, 0.8, 0.01), "bumps": 1.0, "steps": 0.0, "music": "over", "gravity": 0.6, "next": [], "how": "It is a secret"},
]


const DARES: Dictionary = {
	"FIRST_NIGHT": ["Can't Sleep", "Finish a run, any way it ends"],
	"KILLS_1000": ["Counting Sheep", "Beat 5,000 bad dreams in all"],
	"KILLS_20000": ["Insomniac", "Beat 100,000 bad dreams in all"],
	"KILLS_200_MIN": ["Rude Awakening", "Beat 300 bad dreams within one minute"],
	"BOSS_1": ["First Night", "Beat the boss of Dewy Downs"],
	"BOSS_2": ["Made the Bed", "Beat the boss of the Crumpled Dunes"],
	"BOSS_3": ["Lights Out", "Beat the boss of the Nightlight Bog"],
	"BOSS_4": ["Goodnight Moon", "Put the Moon back to sleep"],
	"BOSS_5": ["All Tidied Away", "Beat the boss of the Toybox"],
	"BOSS_6": ["Clean Plate", "Beat the boss of the Midnight Kitchen"],
	"BOSS_7": ["Clear Skies", "Beat the boss of Cloud Nine"],
	"BOSS_8": ["Drawer Shut", "Beat the boss of the Bottom Drawer"],
	"BOSS_9": ["Morning Person", "Beat the Sun"],
	"BOSS_10": ["Pull the Plug", "Beat the boss of the Long Bath"],
	"BOSS_11": ["Spring Cleaning", "Beat the boss of the Attic"],
	"BOSS_12": ["Snowed Under", "Beat the boss of the Snow Globe"],
	"BOSS_13": ["Everybody Is a Winner", "Beat the boss of the Funfair"],
	"BOSS_14": ["Quiet, Please", "Beat the boss of the Night Library"],
	"BOSS_15": ["Who Woke the Moon", "Find the secret place and beat the boss there. Big chests can hold special items after that"],
	"BOSS_16": ["Never Made of Clay", "Beat the boss of the Back Garden"],
	"BOSS_17": ["The Other Sock", "Beat the boss of the Laundry Room"],
	"BOSS_18": ["Straight A", "Beat the boss of the School Dream"],
	"BOSS_19": ["Three Second Memory", "Beat the boss of the Fishbowl"],
	"BOSS_20": ["Checkmate", "Beat the boss of the Board Game"],
	"BOSS_21": ["Over the Moon", "Find the place above the moon, and beat who lives there"],
	"TOP_STEP": ["Top of the Stairs", "Climb a stair of islands to the very top"],
	"DEVIL_2": ["Rock Bottom", "Carry two devil items at once"],
	"ANGEL_2": ["Little Angel", "Carry two angel items at once"],
	"PAGES_ALL": ["Bedtime Story", "Find every page of the Storybook"],
	"ROGUES_10": ["Rogues' Gallery", "Beat 10 different bosses"],
	"ROGUES_ALL": ["Nobody Left to Fight", "Beat every boss"],
	"SCENIC": ["The Scenic Route", "Reach the Far Side without the Crumpled Dunes and the Nightlight Bog"],
	"ALL_ENDS": ["Slept Like a Log", "See every ending"],
	"STAGE_4": ["Small Step", "Reach the Far Side"],
	"MOOD_4": ["Sorry, Were You Sleeping?", "Wake the moon all the way to Awake"],
	"MOOD_7": ["Lunatic", "Survive until the moon is a Lunatic"],
	"LEVEL_30": ["Growing Pains", "Reach level 30"],
	"LEVEL_60": ["Too Big for This Bed", "Reach level 60"],
	"EVOLVE_1": ["Louder!", "Turn a weapon all the way up"],
	"EVOLVE_4": ["Noise Complaint", "Have four turned up weapons at once"],
	"ITEMS_25": ["Hoarder", "Carry 25 items"],
	"CHESTS_12": ["Just Looking", "Open 12 chests in one run"],
	"SLIDER": ["Slippery When Wet", "Slide 1,500 metres in one run"],
	"SMASH_25": ["Flat Pack", "Hit 25 bad dreams with one smash"],
	"PAIRS_3": ["Better Together", "Have three synergies at once"],
	"SET_1": ["Not Yourself Today", "Collect three things of a kind and turn into something"],
	"TOYS_4": ["Toy Soldier", "Own all four kinds of toy in one run"],
	"SHOP_8": ["Pocket Money", "Buy 8 things from machines and stalls in one run"],
	"WAKE_5": ["Good Neighbour", "Wake friends who nodded off 5 times in one run"],
	"PARTY_BOSS": ["Pillow Fight", "Beat a boss together with friends"],
	"DEALS_2": ["The Small Print", "Make two deals in one run"],
	"AIRTIME": ["Frequent Flyer", "Stay in the air for 6 seconds"],
	"NO_HIT_BOSS": ["Did You Even Wake Up?", "Beat a boss without being hurt by anything"],
	"SHRINES_4": ["Let Sleeping Stones Lie", "Win 4 stone sleeper fights in one run"],
	"LOOP": ["One More Hour", "Stay up and go on after an ending"],
	"HARD_WIN": ["Heavy Eyelids", "Put the Moon back to sleep on Night Terror"],
	"ALL_HEROES": ["Full House", "Have every hero"],
	"NOON_25": ["Fastest Beak in the West", "Bill: mark 25 bad dreams with one High Noon"],
	"GRUDGE_FULL": ["Water Under the Bridge", "Bruno: use his big punch when he is as angry as can be"],
	"RING_30": ["Round Trip", "Toot: catch 30 bad dreams in one ring of wagons"],
	"NERVE_FULL": ["Nerves of Shell", "Benedict: get as brave as can be"],
	"FLOCK_24": ["Nobody Left Behind", "Shep: have 24 lambs at once"],
	"SHORT_WICK": ["Burning Both Ends", "Wick: beat a boss with less than a third of his health left"],
	"HEAP_25": ["Snowplough", "Tuck: bounce 25 times with one Loose Shell"],
	"THIEF_3": ["Stop, Thief!", "Catch 3 coin thieves in one run"],
	"MOONCHEST": ["Worth Every Coin", "Open a moon chest"],
	"DOORS_5": ["Knock, Knock", "Open 5 strange doors in one run"],
	"BELLS_2": ["Light Sleeper", "Ring both small bells in one place, and beat what wakes up"],
	"SLEEPLESS_1": ["Not Tired", "Beat the last boss of a run on the Sleepless ladder"],
	"SLEEPLESS_10": ["Eyes Wide Open", "Climb all ten rungs of the Sleepless ladder"],
	"CHOIR_4": ["Four-Part Harmony", "Bring four lost singers along in one run"],
	"MOON_60": ["Nobody Saw a Thing", "Beat 60 sleeping bad dreams during one look of the moon, without being caught"],
	"MOON_5": ["Fast Asleep, Honest", "Fool the moon 5 times in one run"],
	"LULLABY": ["Sing It Back to Sleep", "Find every lost singer on your way, and let them sing to the last boss"],
	"DAILY_7": ["Regular Sleeper", "Finish the Dream of the Day on 7 different days"],
	"DAILY_30": ["Old Dreamer", "Finish the Dream of the Day on 30 different days"],
	"STRANGE_4": ["Strange Bedfellow", "Finish 4 different Strange Nights"],
	"STRANGE_ALL": ["Stranger Than Fiction", "Finish every Strange Night"],
}

const DARE_NEED: Dictionary = {
	"KILLS_1000": 5000, "KILLS_20000": 100000, "KILLS_200_MIN": 300, "LEVEL_30": 30, "LEVEL_60": 60, "EVOLVE_4": 4, "ITEMS_25": 25, "CHESTS_12": 12,
	"SLIDER": 1500, "SMASH_25": 25, "PAIRS_3": 3, "TOYS_4": 4, "SHOP_8": 8, "WAKE_5": 5, "DEALS_2": 2, "DEVIL_2": 2, "ANGEL_2": 2, "AIRTIME": 6,
	"SHRINES_4": 4, "NOON_25": 25, "RING_30": 30, "HEAP_25": 25, "FLOCK_24": 24, "THIEF_3": 3, "DOORS_5": 5, "CHOIR_4": 4, "MOON_60": 60, "MOON_5": 5,
	"MOOD_4": 4, "MOOD_7": 7, "ROGUES_10": 10, "DAILY_7": 7, "DAILY_30": 30, "SLEEPLESS_10": 10, "STRANGE_4": 4,
}

const SECRET_DARES: Dictionary = {
	"BOSS_15": "Somebody under the bed only opens the door for customers",
	"BOSS_21": "The cow knows the way up",
	"TOP_STEP": "Some islands are stairs",
	"LULLABY": "Lost voices like company, all the way to the end",
	"BELLS_2": "Two small bells in one place. Ring them both",
	"CHOIR_4": "Four voices make a choir",
}

const DARE_ZS: PackedInt32Array = [25, 50, 100]
const EASY_DARES: PackedStringArray = ["FIRST_NIGHT", "KILLS_1000", "BOSS_1", "EVOLVE_1", "PAIRS_3", "SET_1", "CHESTS_12", "SLIDER", "AIRTIME", "SHOP_8", "THIEF_3", "MOON_5", "MOOD_4", "LEVEL_30", "ITEMS_25", "TOYS_4", "DOORS_5", "SHRINES_4", "KILLS_200_MIN"]
const BIG_DARES: PackedStringArray = ["BOSS_4", "BOSS_15", "BOSS_21", "ALL_ENDS", "HARD_WIN", "SLEEPLESS_1", "SLEEPLESS_10", "ROGUES_ALL", "PAGES_ALL", "LULLABY", "KILLS_20000", "STRANGE_ALL"]
const HERO_DARES: PackedStringArray = ["NOON_25", "GRUDGE_FULL", "RING_30", "NERVE_FULL", "FLOCK_24", "SHORT_WICK", "HEAP_25"]
const DARE_KINDS: PackedStringArray = ["All", "Places and bosses", "Heroes", "Feats", "Secrets"]

const TINTS: Array[Dictionary] = [
	{"id": "moon", "name": "Moonlight", "color": Color("b8c8ff"), "cost": 800},
	{"id": "gold", "name": "Gold Leaf", "color": Color("ffd36a"), "cost": 1600},
	{"id": "night", "name": "Nightmare", "color": Color("b48aff"), "cost": 3200},
]

const LEVELS: Array[Dictionary] = [
	{"id": "nap", "name": "Nap", "what": "Good for a first night. Fewer foes, and they are weaker. The moon wakes slowly. (Pays a few fewer Zs.)", "hp": 0.7, "dmg": 0.54, "pace": 0.8, "zs": 0.85, "later": 0.9, "crowd": 0.8, "later_beams": 3.0},
	{"id": "night", "name": "Restless Night", "what": "The normal game.", "hp": 0.95, "dmg": 0.92, "pace": 1.0, "zs": 1.0, "later": 1.0, "first": 0.93},
	{"id": "terror", "name": "Night Terror", "what": "More foes, and they are tougher and come sooner. Pays 60% more Zs.", "hp": 1.2, "dmg": 1.18, "pace": 1.2, "zs": 1.6, "later": 1.35},
]

static func at(list: Array, id: String) -> int:
	for i: int in list.size():
		if list[i]["id"] == id:
			return i
	return -1


static func weapon(id: String) -> Dictionary:
	return WEAPONS[at(WEAPONS, id)]
static func charm(id: String) -> Dictionary:
	return CHARMS[at(CHARMS, id)]
static func gadget(id: String) -> Dictionary:
	return GADGETS[maxi(0, at(GADGETS, id))]

const KINDS: Dictionary = {"moon": ["Moon", Color("ffe08a")], "air": ["Air", Color("8fdcff")], "run": ["Running", Color("8ff0b0")], "boom": ["Bangs", Color("ff9f7a")], "shots": ["Shots", Color("ff8fc0")], "pals": ["Company", Color("c0a4ff")], "tough": ["Tough", Color("a8c0ea")], "lucky": ["Luck", Color("ffd060")]}
const LIKES: Dictionary = {"goose": ["air", "run"], "knight": ["boom", "pals"], "frog": ["air", "run"], "nan": ["tough", "moon"], "raccoon": ["lucky", "shots"], "fish": ["run", "moon"], "sloth": ["tough", "air"], "mole": ["lucky", "boom"], "octo": ["shots", "pals"], "bill": ["run", "lucky"], "bruno": ["tough", "moon"], "toot": ["run", "pals"], "ben": ["run", "boom"], "shep": ["pals", "moon"], "wick": ["boom", "shots"], "tuck": ["tough", "run"]}
const WEAPON_KIND: Dictionary = {"honk": "boom", "spoon": "tough", "bass": "moon", "needles": "shots", "crackers": "boom", "bubble": "shots", "cymbals": "tough", "wool": "moon", "banana": "run", "marble": "air", "kettle": "boom", "disco": "moon", "planes": "pals", "torch": "shots", "mousetrap": "lucky", "popgun": "shots", "mitts": "tough"}
const KIND_OF: Dictionary = {"hiccup": "boom", "paperplane": "air", "envelope": "lucky", "dots": "shots", "rung": "air", "pancakes": "tough", "grabclaw": "pals", "rewind": "tough", "vitamin": "moon", "lid": "moon", "lolly": "moon", "dentures": "moon", "tophat": "moon", "nurse": "moon", "cheese": "moon", "sparebatt": "moon", "bowling": "lucky", "fridge": "moon", "bathplug": "moon", "speaker": "moon", "stringmoon": "moon", "elastic": "moon", "penny": "moon", "nightowl": "moon", "vacuum": "lucky", "whistle": "moon", "espresso": "moon", "pocketwatch": "lucky", "shades": "moon", "lasttoast": "moon", "tea": "air", "monocle": "air", "pogo": "air", "airtime": "air", "lightsleep": "air", "whoopee": "air", "piano": "air", "wellies": "air", "ticket": "air", "cocktail": "air", "popcorn": "air", "hopscotch": "air", "kneepads": "run", "flipflops": "run", "pedometer": "run", "jamjar": "run", "restless": "run", "cannonball": "run", "fizz": "run", "seconds": "run", "jumprope": "run", "slippers": "run", "lavalamp": "run", "receipt": "run", "anvil": "boom", "snowglobe": "boom", "doubledip": "boom", "crown": "boom", "confetti": "boom", "kazoo": "boom", "plughole": "boom", "shaker": "boom", "eggtimer": "boom", "cake": "boom", "metronome": "boom", "seashell": "boom", "superball": "shots", "yeast": "shots", "prism": "shots", "pepper": "shots", "gravy": "shots", "jumper": "shots", "matches": "shots", "domino": "shots", "magnifier": "shots", "thunderjar": "shots", "crank": "shots", "loosescrew": "shots", "vinyl": "shots", "moth": "pals", "duckling": "pals", "twin": "pals", "sentry": "pals", "tintank": "pals", "airmouse": "pals", "milkfly": "pals", "cuckoo": "pals", "lantern": "pals", "toytrain": "pals", "nightbus": "pals", "yoyo": "pals", "cutlery": "pals", "magicball": "pals", "horns": "pals", "nightcap": "pals", "stardust": "pals", "sponge": "tough", "hedgehog": "tough", "blanket": "tough", "snooze": "tough", "balloon": "tough", "handmirror": "tough", "bubblewrap": "tough", "pillowfort": "tough", "blackbook": "tough", "eggcup": "tough", "dreamnet": "tough", "gluestick": "tough", "growth": "tough", "piggy": "lucky", "jackpot": "lucky", "goldstars": "lucky", "attickey": "lucky", "coupon": "lucky", "wishbone": "lucky", "oddbutton": "lucky", "leftover": "lucky", "butterfingers": "lucky", "wishstar": "lucky", "bookmark": "lucky", "moonstruck": "moon", "featherweight": "air", "fulltilt": "run", "chainreaction": "boom", "ricochet": "shots", "piedpiper": "pals", "thickskin": "tough", "loadeddice": "lucky"}


static func kind(id: String) -> String:
	return KIND_OF.get(id, "")



static func can_double(id: String) -> bool:
	var d: Dictionary = item(id)
	return not d.is_empty() and int(d["r"]) <= 3 and not d.has("toy") and not d.has("trick") and not id in Tides.LONELY


static func item(id: String) -> Dictionary:
	return ITEMS[at(ITEMS, id)]

static func named(id: String) -> String:
	for l: Array in [ITEMS, WEAPONS, CHARMS]:
		var i: int = at(l, id)
		if i >= 0:
			return l[i]["name"]
	return id


static func hero(id: String) -> Dictionary:
	return HEROES[maxi(0, at(HEROES, id))]


static func need(level: int) -> float:
	return (5.0 + level * 3.2 + level * level * 0.33 + pow(level, 3.0) * 0.023) * lerpf(1.5, 1.32, smoothstep(8.0, 30.0, level))


static func amount(c: Dictionary) -> String:
	var v: float = c["by"]
	match str(c["fmt"]):
		"%": return "+%d%% %s" % [roundi(v * 100), c["words"]]
		"n": return "+%s %s" % [String.num(v, 2).trim_suffix(".0"), c["words"]]
	return "+%s%s %s" % [String.num(v, 2).trim_suffix(".0"), " " + c["fmt"] if c["fmt"].begins_with("m") else c["fmt"], c["words"]]


static func stage_at(id: String) -> int:
	return at(STAGES, id)



static func opens_way(id: String, beaten: Dictionary, trail: PackedStringArray, dares: Dictionary = {}) -> bool:
	var s: Dictionary = STAGES[stage_at(id)]
	if s.has("dare"):
		return dares.has(s["dare"])
	match id:
		"under": return beaten.has("under")
		"toybox": return beaten.has("dunes") or int(beaten.get("downs", 0)) >= 2
		"kitchen": return beaten.has("bog")
		"cloud": return beaten.has("far")
		"drawer": return trail.has("far") and beaten.has("far") and (trail.has("toybox") or trail.has("kitchen"))
		"bath": return beaten.has("toybox")
		"garden": return int(beaten.get("downs", 0)) >= 3
		"laundry": return beaten.has("bath")
		"school": return beaten.has("laundry")
		"board": return beaten.has("globe")
		"over": return beaten.has("over")
		"attic": return beaten.has("kitchen")
		"globe": return trail.has("far") and beaten.has("far") and (trail.has("bath") or trail.has("attic"))
		"day": return beaten.has("cloud") and beaten.has("drawer")
	return true



static func opened_by(dare: String) -> Dictionary:
	for l: Array in [WEAPONS, CHARMS, ITEMS, STAGES, HEROES]:
		for d: Dictionary in l:
			if d.get("dare", "") == dare:
				return d
	return {}



static func dare_zs(id: String) -> int:
	return DARE_ZS[0] if id in EASY_DARES else DARE_ZS[2] if id in BIG_DARES else DARE_ZS[1]


static func dare_kind(id: String) -> int:
	if id.begins_with("BOSS_") or id in ["STAGE_4", "SCENIC", "ALL_ENDS", "TOP_STEP"]:
		return 1
	if id in HERO_DARES:
		return 2
	return 3


static func dare_need(id: String) -> int:
	match id:
		"ROGUES_ALL": return bosses().size()
		"PAGES_ALL": return Story.PAGES.size()
		"ALL_HEROES": return HEROES.size()
		"ALL_ENDS": return STAGES.filter(func(s: Dictionary) -> bool: return s.has("end")).size()
		"SLEEPLESS_10": return Nights.RUNGS.size()
		"STRANGE_ALL": return Nights.STRANGE.size()
	return int(DARE_NEED.get(id, 0))


static func tint(id: String) -> Dictionary:
	var i: int = at(TINTS, id)
	return TINTS[i] if i >= 0 else {}


static func pages() -> PackedStringArray:
	return PackedStringArray(Story.PAGES.keys())



static func bosses() -> PackedInt32Array:
	var a: PackedInt32Array = []
	for s: Dictionary in STAGES:
		a.append_array(PackedInt32Array(s["bosses"]))
	return a


static func odds(id: String, n: int) -> float:
	return float(ODDS[id]) * (1.0 - pow(0.6, n)) / 0.4
