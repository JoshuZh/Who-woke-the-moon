class_name Copies
extends RefCounted




const WORDS: Dictionary = {
	"espresso": "+[5*w]% attack speed, and [15*n]% more while the moon looks",
	"vitamin": "+[5*w]% damage. The moon looks [10*w]% more often, and sleeping foes take [6*w]% more damage",
	"wellies": "+[4*w]% speed. More for every foe that stands on another foe's head",
	"tea": "Heals [0.2*w] a second, and [0.2*w+0.8*n] a second while you are in the air",
	"sponge": "+[13*w] health, and [4*n] more every time you fool the moon",
	"lid": "+[4*w] armour, and [13*n] more while the moon looks",
	"monocle": "+[4*w]% crit chance, and [3*n]% more for every metre you are off the ground",
	"cocktail": "Hit one foe in a stack and the whole stack takes [min(100,35*n)]% of the damage",
	"piggy": "+[10*w]% coins. Foes you beat while they sleep drop a few extra",
	"vacuum": "+[1.2*w] m pickup range. While the moon looks, everything flies to you",
	"matches": "[100*(1-pow(0.92,n))]% chance to set foes on fire. Three times that while the moon looks",
	"kneepads": "~Sliding into foes hurts them [1+1.5*n] times as much and knocks them further away",
	"pocketwatch": "Your skills come back [6*w]% sooner, and the moon looks [8*w]% more often",
	"jumper": "[o]% of hits tie [3+floor(n/2.0)] more foes to the one you hit and hurt them too",
	"pogo": "~+[floor(w)] jumps. The moon can not see you in the first second of a jump",
	"blanket": "A shield of [7*w]% of your health. It takes half of every hit. Fool the moon and it is full again",
	"popcorn": "[o]% of beaten foes explode and throw the others into the air",
	"lolly": "[o]% chance to chill foes to half speed. Twice that while the moon looks",
	"dentures": "Every 3 foes you beat in their sleep heal you for [n]",
	"hedgehog": "Foes that hurt you are thrown up high and take [5*w] times that damage",
	"cuckoo": "Every 6 seconds, [2+n] cuckoos attack foes. [5+3*n] of them when the moon opens its eyes",
	"tophat": "+[8*w]% size and reach. The moon's light is [100*(1-pow(0.87,n))]% smaller",
	"seconds": "~Every third well-timed hop fires up to [n] of your weapons an extra time",
	"flipflops": "~The faster you move, the more damage you do, [n] times over. Counts double downhill",
	"snooze": "~When you get hurt, foes nearby fall asleep for [1.4+0.4*n] seconds. Every 8 seconds",
	"whistle": "+[8*w]% damage to bosses. Fool the moon in a boss fight: [8*w+50*n]% for 8 seconds",
	"nurse": "~Saves you [n] times when you run out of health, and sends all foes near you to sleep",
	"plughole": "~Every 9 seconds it pulls foes together and hurts them [0.6+0.4*n] times as hard",
	"gravy": "~+[floor(w)] shots for every weapon",
	"cheese": "+[5*n]% damage every time you fool the moon, up to 10 times",
	"piano": "~Landing from high up hurts everybody around you [n] times as hard",
	"vinyl": "Foes below [min(25,10*n)]% health are beaten at once",
	"prism": "[o]% of shots split in two when they hit. [min(95,3*o)]% while the moon looks",
	"kazoo": "Using a skill: +[28*n]% attack speed for 4 seconds",
	"whoopee": "~Every jump in the air blasts what is below you [n] times as hard",
	"sparebatt": "~+[floor(w)] charges for both skills, and the moon looks [25*n]% more often",
	"anvil": "Your smash hits [50*n]% harder and [15*n]% wider",
	"confetti": "Using a skill throws [2+n] firecrackers",
	"superball": "~Shots bounce on to [n] more foes",
	"yeast": "~Your shots grow [n] times as much as they fly. Bigger shots hit harder",
	"moth": "~[n] little moths follow you and shoot at the closest foe",
	"duckling": "~[n] ducklings follow you, fetch stars and coins, and sometimes find a heart",
	"snowglobe": "~Your smash freezes everything around it for [0.8+0.4*n] seconds",
	"fridge": "~[100*(1-pow(0.5,n))]% of your shots chase foes. All of them while the moon looks",
	"pepper": "[o]% of shots blow up where they end. Twice that while the moon looks",
	"fizz": "+[5*n]% attack speed for every well-timed hop in a row, up to 12",
	"bowling": "+[20*n]% damage, and more against sleeping foes, but you attack 10% slower",
	"slippers": "+[80*n]% damage until you get hurt. Then you lose it for 8 seconds",
	"twin": "~A small copy of you fights along, with [40*n]% of your damage",
	"crown": "Hit [max(3,10-2*n)] or more foes with one smash and both skills are ready again",
	"crank": "~Every 6 seconds a spring punches the closest foes [(90+50*n)/140.0] times as hard",
	"leftover": "Beaten foes drop a heart now and then, one every [40/(1+0.3*(n-1))] seconds at most",
	"dreamnet": "Every [10/(1+0.4*(n-1))] seconds it catches all shots near you",
	"oddbutton": "+[2*n]% damage for every item you have only one of",
	"shades": "~Foes close to you catch fire and burn [(16+12*n)/28.0] times as hard. So do all foes in the moon's light",
	"sentry": "~[n] guards follow you and shoot. One that breaks is gone",
	"tintank": "~[n] tanks drive over small foes and fire exploding corks",
	"airmouse": "~[n] helicopters fly with you, shoot and drop bombs",
	"milkfly": "~[n] flying bottles heal you a little every 5 seconds",
	"bathplug": "~While the moon looks, foes slide into its light and burn [n] times as hard",
	"attickey": "Chests cost [100*(1-pow(0.88,n))]% less",
	"shaker": "Every [14/(1+0.3*(n-1))] seconds everything near you freezes",
	"speaker": "+[0.3*w] crit damage. When the moon closes its eyes, foes near you stay stunned",
	"goldstars": "+[n]% damage for every 4 seconds you do not get hurt, up to [25*n]%",
	"penny": "~+[7*w]% luck. [min(75,25*n)]% of the time the moon sees you and does not notice",
	"pedometer": "~Every 30 metres you walk, a ring goes out from you and hurts foes [n] times as hard",
	"domino": "~A beaten foe falls onto the next one and hurts it [n] times as hard",
	"lantern": "Every 12 foes you beat, [2+2*n] lanterns fly out and hit others",
	"jamjar": "~Sliding leaves sticky jam behind that slows foes and hurts them [n] times as much",
	"balloon": "When you get hurt it pops and pushes everybody away. Back after [12/(1+0.35*(n-1))] seconds",
	"receipt": "~Coins you pick up hit the closest foe first, [n] times as hard",
	"handmirror": "Every [4/(1+0.35*(n-1))] seconds it sends the shots near you back",
	"eggtimer": "Every [15/(1+0.3*(n-1))] seconds all foes slow down for 3 seconds",
	"cutlery": "~Every 5 seconds it rains [4+2*n] spoons and needles on the crowd",
	"jackpot": "Every [max(4,22-2*n)]th foe you beat pays out: coins, stars or an explosion",
	"stringmoon": "~[n] small moons circle you and hit foes. They grow every time you fool the big one",
	"wishbone": "Level ups show one more card. +[10*w]% luck",
	"airtime": "+[28*n]% damage while you are in the air",
	"hopscotch": "+[4*n]% damage for every well-timed hop in a row, up to 10",
	"cannonball": "~Jump out of a slide and it explodes [n] times as hard",
	"restless": "Attack [18*n]% faster while you are faster than your normal running speed",
	"doubledip": "~Your smash hits [1+n] times",
	"butterfingers": "[o]% chance to get a second item out of a chest",
	"lightsleep": "[o]% of hits miss you while you are in the air",
	"nightowl": "+[4*n]% damage for every step the moon has woken up",
	"wishstar": "Every level up brings down [4+2*n] shooting stars",
	"growth": "You get bigger with every level: +[2*n] health and +[0.5*n]% size each",
	"badteeth": "Everyone you beat heals you for [n]. While you are at full health: +[60*n]% damage",
	"blackcandle": "~Everyone within 9 m burns [n] times as hard, all the time. +[50*w]% damage",
	"redshoes": "~+[35*w]% speed. You trample foes you run past [n] times as hard, and hits miss you [min(60,20*w)]% of the time",
	"buttondoll": "~Every second it sticks a pin into the [10*n] nearest foes, and into a boss [3*n] pins",
	"crackedmirror": "Every weapon fires [floor(3*w)] more",
	"contract": "+[90*n]% damage",
	"nightfuel": "+[80*n]% attack speed, and skills come back [30*w]% sooner",
	"wolfpelt": "~+[10*w]% crit chance and [8*n]% more for every step the moon wakes up. Crits hit for [1+n] times as much",
	"badpenny": "~Every small chest has [1+2*n] items in it",
	"stolenhour": "Using a skill freezes everyone else for [2+n] seconds, and you do [50*n]% more damage meanwhile",
	"cardhouse": "It builds itself up: +[140*n]% damage after 30 seconds without a hit",
	"wrongname": "Bosses have [100*(1-pow(0.55,n))]% less health",
	"hiccup": "~Every 6 seconds you hiccup. It hurts everybody close [n] times as hard, more for each one that is there",
	"paperplane": "~Every jump in the air sends [n] paper planes after the foes that are furthest away",
	"envelope": "~Every new place pays you [25*n]% of the coins you carry",
	"dots": "~The stars you pick up draw a line through [4+2*n] foes near you, every 2 seconds",
	"rung": "+[2*n]% damage for every metre you climb, up to +[60*n]%. You keep it for 20 seconds after you come down",
	"pancakes": "One more pancake for every 60 foes you beat: +[3*n] health each, up to 40",
	"grabclaw": "~Every [9*pow(0.8,n-1)] seconds a claw comes down, takes the strongest foe near you and drops it on the others",
	"rewind": "~Fall below a quarter of your health and the last 5 seconds never happened. Once in [60*pow(0.7,n-1)] seconds",
	"nightlight": "~Saves you [n] times in every place when you run out of health",
	"halo": "One hit can never take more than [15*pow(0.8,n-1)]% of your health",
	"wings": "~+[floor(2*w)] jumps, and hits do [100*(1-pow(0.5,n))]% less in the air",
	"harp": "Every 5 seconds foes within [8+4*n] m fall asleep for a moment",
	"whitefeather": "~+[20*w]% speed, and [min(60,25*w)]% of all hits miss you",
	"starquilt": "A shield of [25*w]% of your health. It takes half of every hit, and comes back when nothing hits you for a while",
	"choir": "~Every 2 seconds a beam of light hits the strongest foe near you [n] times as hard",
	"warmmilk": "+[40*n]% health, and you heal a little of it every second",
	"moonkey": "~All your weapons are in their strongest form, and hit [25*(n-1)]% harder on top",
	"lostdream": "~+[floor(w)] shots, +[50*w]% damage, +[25*w]% attack speed, +[15*w]% speed, +[50*w] health",
	"bedknob": "Every 20 seconds everyone but you stands still for [min(10,2+2*n)] seconds",
	"ticket": "~Trampolines hurt everyone close to them [n] times as hard",
	"bookmark": "+[2*n] skips in every new place, and +[12*w]% experience",
	"nightcap": "+[2*n]% damage for every page you have found in the Storybook",
	"horns": "+[16*n]% damage for every devil item you carry",
	"stardust": "+[16*n]% health and +[10*n]% attack speed for every angel item you carry",
	"bubblewrap": "Every hit on you does [2.5*n] less, and pushes foes back",
	"elastic": "The moon looks for [2*n] seconds longer. +[10*w]% duration",
	"coupon": "~The first [n] chests in every place are free",
	"gluestick": "~Foes within [3.6+0.9*n] m of you walk at half speed",
	"yoyo": "~Every 2 seconds [n] of them fly out, hit a foe and come back",
	"magnifier": "~The foe in the middle of your screen burns [n] times as hard",
	"jumprope": "~Every well-timed hop hurts everybody around you [n] times as hard, more for every one in a row",
	"seashell": "Every [9*pow(0.85,n-1)] seconds a wave washes foes away",
	"metronome": "Every [7*pow(0.85,n-1)] seconds all your weapons fire an extra time",
	"pillowfort": "Stand still for a moment: +[28*n]% damage, and hits do [100*(1-pow(0.6,n))]% less",
	"blackbook": "+[6*n]% damage for every hit you take, up to 12. Starts again in every new place",
	"lavalamp": "Leaves a burning blob behind you every [2.6*pow(0.8,n-1)] seconds",
	"thunderjar": "Every 6 seconds lightning strikes [3+n] foes",
	"magicball": "Every [18*pow(0.8,n-1)] seconds something good happens. You never know what",
	"lasttoast": "Below half health: +[32*n]% damage, and the moon looks three times as often",
	"cake": "Every level up is an explosion and heals [10*n]%",
	"eggcup": "Every [14*pow(0.8,n-1)] seconds it blocks one hit completely",
	"toytrain": "[3*n] little wagons follow you and run over whoever they meet",
	"nightbus": "Every [9*pow(0.8,n-1)] seconds a bus drives through the foes",
	"loosescrew": "~Your damage changes every second, from half to [2.1+0.4*n] times",
}



static func worth(n: int) -> float:
	return float(n) if n <= 2 else 2.0 + (n - 2) * 0.35



static func words(id: String, n: int, was: int = 0) -> String:
	var plain: String = Db.item(id)["what"]
	var line: String = WORDS.get(id, "")
	if line.is_empty() or n <= 1:
		return plain
	var out: String = ""
	var from: int = 1 if line.begins_with("~") else 0
	while true:
		var a: int = line.find("[", from)
		if a < 0:
			return out + line.substr(from)
		var b: int = line.find("]", a)
		var now: String = _sum(id, line.substr(a + 1, b - a - 1), n)
		var old: String = _sum(id, line.substr(a + 1, b - a - 1), was) if was > 0 else now
		out += line.substr(from, a - from) + (now if old == now else "%s > %s" % [old, now])
		from = b + 1
	return out


static func _sum(id: String, how: String, n: int) -> String:
	var e: = Expression.new()
	e.parse(how, ["n", "w", "o"])
	var x: float = float(e.execute([n, worth(n), Db.odds(id, n) * 100.0 if Db.ODDS.has(id) else 0.0]))
	return String.num(snappedf(x, 0.1 if x < 20.0 and absf(x - roundf(x)) > 0.049 else 1.0), 1).trim_suffix(".0")
