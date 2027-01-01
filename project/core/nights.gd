class_name Nights
extends RefCounted







const WISHES: Array[Dictionary] = [
	{"id": "pillow", "pic": "wishstar", "name": "Something Under the Pillow", "what": "Start with an Uncommon item, or better", "demo": true},
	{"id": "pocket", "pic": "piggy", "name": "Coins in Your Pyjamas", "what": "Enough coins for four chests", "demo": true},
	{"id": "breakfast", "pic": "lunch", "name": "Midnight Breakfast", "what": "+35 health, and you heal faster", "add": {"hp": 35.0, "regen": 0.3}, "demo": true},
	{"id": "headstart", "pic": "goldstars", "name": "Two Pages Ahead", "what": "Pick two level-up cards right away", "solo": true},
	{"id": "gadget", "pic": "nightstand", "name": "Raid the Nightstand", "what": "Start with a gadget in your hand. It recharges 30% faster all night"},
	{"id": "slippers", "pic": "wellies", "name": "Good Shoes", "what": "+1 jump and +7% speed", "add": {"jumps": 1.0, "speed": 0.65}, "demo": true},
	{"id": "second", "pic": "spoonpic", "name": "One for Each Hand", "what": "Start with a second weapon", "demo": true},
	{"id": "lucky", "pic": "clover", "name": "Born on a Sunday", "what": "+25% luck", "add": {"luck": 0.25}},
	{"id": "legend", "pic": "crown", "name": "Borrowed Crown", "what": "Start with a Legendary item", "catch": "The moon starts one step more awake", "solo": true},
	{"id": "secret", "pic": "contract", "name": "A Heavy Secret", "what": "Start with one of the devil's strong items", "catch": "It is cursed, like all of them"},
	{"id": "glass", "pic": "crackedmirror", "name": "Glass Dream", "what": "+45% damage", "catch": "40% less health", "mul": {"dmg": 1.45, "hp": 0.6}, "demo": true},
	{"id": "swap", "pic": "vacuum", "name": "Wrong Suitcase", "what": "Start with two weapons, picked by chance", "catch": "You leave your own weapon at home"},
	{"id": "early", "pic": "eggtimer", "name": "Early Bird Offer", "what": "Start with two Rare items", "catch": "A third fewer coins, all night", "mul": {"coins": 0.67}},
	{"id": "supper", "pic": "dentures", "name": "Bed Without Supper", "what": "Start with four plain items", "catch": "20% less health", "mul": {"hp": 0.8}, "demo": true},
]




const VISITS: Array[Dictionary] = [
	{"id": "tooth", "pic": "dentures", "name": "The Tooth Fairy's Assistant", "words": "\"I am new,\" whispers the fairy, \"and I am behind on my teeth. Can you spare one?\" She already has the pliers out.", "demo": true,
		"do": [["Sell a small tooth", "Plenty of coins, but 8 less health tonight"], ["Sell a big tooth", "A Rare item, but 20 less health tonight"], ["Keep your mouth shut", "She shares her biscuit. Heals you a little"]]},
	{"id": "crying", "pic": "wardrobe", "name": "Somebody Is Crying in There", "words": "A huge monster is hiding in a wardrobe, crying. It is afraid of children.", "demo": true,
		"do": [["Give it a present", "It takes your worst item and gives you a better one"], ["Sing it a song", "It hums along. Your skills recharge 15% faster tonight"], ["Close the door gently", "It needs a moment"]]},
	{"id": "mirror", "pic": "handmirror", "name": "The Other Bathroom", "words": "The you in the mirror carries the same items as you, and holds one out.",
		"do": [["Take it", "A copy of one of your items. The noise wakes the moon a little"], ["Break the mirror", "+12% damage tonight, but 10% less luck"], ["Wave and leave", "They wave first"]]},
	{"id": "dice", "pic": "g_dice", "name": "The Sandman's Card Table", "words": "Three sandmen are playing cards. One of them pulls out a chair for you.", "demo": true,
		"do": [["Bet half your coins", "Like flipping a coin: win, and they come back doubled"], ["Bet everything", "You will probably lose. Win, and they come back three and a half times over"], ["Do not play", "Keep your coins"]]},
	{"id": "soup", "pic": "kettle", "name": "Midnight Soup", "words": "A big pot of soup, and nobody around. It smells good. Mostly.",
		"do": [["Eat it all", "Probably makes you stronger tonight. It might be off, though"], ["Take one sip", "Heals half your health"], ["Put the lid back on", "The pot grumbles"]]},
	{"id": "clock", "pic": "oldtock", "name": "The Stopped Clock", "words": "The big clock in the hall has stopped. Its hands are easy to move.",
		"do": [["Turn it back", "The moon gets a minute sleepier. It costs you a quarter of your health"], ["Turn it forward", "The moon wakes a minute sooner, and the cuckoo brings 3 good items. Pick one"], ["Leave it alone", "Still ten past three"]]},
	{"id": "party", "pic": "buttondoll", "name": "The Tea Party", "words": "Six teddies sit round a table with one empty chair. They have waited a very long time for a guest.", "solo": true,
		"do": [["\"I am not hungry\"", "They attack! Beat them and take the Rare item they were guarding, or something better"], ["Sit down and have tea", "Heals you completely, but they pick your pocket: a third of your coins"], ["Walk out backwards", "They watch you go"]]},
	{"id": "lost", "pic": "hamper", "name": "Lost Property", "words": "The lost property office. A moth sits behind the desk, with shelves full of things that nobody came back for.",
		"do": [["Hand something in", "Swap your worst item for two others of the same rarity"], ["\"That umbrella is mine!\"", "It is not. Take an Uncommon item, and the moon wakes up a little"], ["Just looking", "The moth writes that down"]]},
	{"id": "barber", "pic": "cutlery", "name": "The Night Barber", "words": "A barber's chair and a very big pair of scissors. \"What will it be?\"",
		"do": [["\"Short, please\"", "Lighter: +9% speed tonight, but 6 less armour"], ["\"Big and curly\"", "Like a helmet: +12 armour tonight, but 4% less speed"], ["\"Just a trim\"", "+10 health tonight"]]},
	{"id": "busker", "pic": "thief", "name": "Three Mice and a Fiddle", "words": "Three mice with a fiddle stop playing and look at their empty hat.",
		"do": [["Pay for a fast song", "+9% attack speed tonight"], ["Pay for a slow song", "You heal faster tonight: 0.5 more every second"], ["Clap, and walk on", "It costs nothing. They play you out"], ["Steal their coins", "A few coins, and 5% less luck. You should feel bad"]], "costs": [1.5, 1.5, 0.0, 0.0]},
	{"id": "parcel", "pic": "stork", "name": "A Parcel for Nobody", "words": "A parcel with your address and somebody else's name. It is ticking.", "demo": true,
		"do": [["Open it", "Probably two items. Possibly a bomb"], ["Send it back", "The post office pays you some coins"], ["Leave it", "It ticks sadly"]]},
	{"id": "exam", "pic": "nightowl", "name": "The Exam You Did Not Study For", "words": "You are back at school in your pyjamas, and the teacher is an owl. One question: \"How many bad dreams have you beaten tonight?\"",
		"do": [["", "The right answer wins a Rare item"], ["", "The right answer wins a Rare item"], ["", "The right answer wins a Rare item"]]},
	{"id": "tomorrow", "pic": "twin", "name": "You, but Tomorrow", "words": "It is you, from tomorrow. \"Quick, I cannot stay long. What do you want?\"", "solo": true,
		"do": [["Ask for advice", "Pick two level-up cards"], ["Ask for their coat", "A shield of 10% of your health, all night"], ["Ask who wins", "They laugh, and it makes you feel better. Heals a third of your health"]]},
	{"id": "moth", "pic": "moth", "name": "The Toll", "words": "A giant moth blocks the way. Its sign says: \"Pay here to jump higher.\"",
		"do": [["Pay", "+1 jump tonight"], ["Let it chew your sleeve", "Either it likes you, for 10% more health tonight, or it bites, for a fifth of your health"], ["Turn round", "No coins, no jump"]], "costs": [2.5, 0.0, 0.0]},
]



const BELL_HP: float = 0.55
const BELL_DMG: float = 0.12




const RUNGS: Array[Dictionary] = [
	{"what": "Twice as many big, glowing foes", "elites": 2.0},
	{"what": "Everything costs 20% more", "prices": 1.2},
	{"what": "The moon wakes 15% faster", "pace": 1.15},
	{"what": "Bosses have 30% more health", "boss": 1.3},
	{"what": "You heal a third less", "healing": 0.67},
	{"what": "Stampedes and surprises come twice as often", "events": 0.5},
	{"what": "Everything hits 20% harder", "dmg": 1.2},
	{"what": "No more angels: only the devil still visits", "dark": 1.0},
	{"what": "20% more foes, with 20% more health", "crowd": 1.2, "hp": 1.2},
	{"what": "The moon starts one step more awake", "awake": 1.0},
]
const RUNG_ZS: float = 0.12




const TWISTS: Array[Dictionary] = [
	{"id": "feather", "pic": "whitefeather", "name": "Light as a Feather", "what": "You fall half as fast, and jump twice more", "gravity": 0.55, "add": {"jumps": 2.0}},
	{"id": "rush", "pic": "sheep", "name": "Rush Hour", "what": "50% more foes, with a third less health", "crowd": 1.5, "hp": 0.67},
	{"id": "glass", "pic": "crackedmirror", "name": "Glass Night", "what": "Double damage, half the health", "mul": {"dmg": 2.0, "hp": 0.5}},
	{"id": "famous", "pic": "crown", "name": "Everybody Is Important", "what": "Six times as many big, glowing foes, and twice the coins", "elites": 6.0, "mul": {"coins": 2.0}},
	{"id": "bells", "pic": "gong", "name": "Somebody Rang First", "what": "Every boss is angry already, and leaves one item more", "bells": 1.0},
	{"id": "short", "pic": "eggtimer", "name": "Short Night", "what": "The moon wakes 50% faster, and you get 50% more experience", "pace": 1.5, "mul": {"xp": 1.5}},
	{"id": "legs", "pic": "wellies", "name": "Growing Legs", "what": "+35% speed, and higher jumps", "add": {"speed": 3.2, "jump": 2.5}},
	{"id": "sugar", "pic": "lolly", "name": "Sugar Rush", "what": "Skills recharge twice as fast. You heal half as much", "mul": {"skill": 2.0}, "healing": 0.5},
	{"id": "sale", "pic": "stall", "name": "Night Sale", "what": "Everything costs half. You have a quarter less health", "prices": 0.5, "mul": {"hp": 0.75}},
	{"id": "duet", "pic": "handmirror", "name": "Two Hands", "what": "You can carry only two weapons. +60% damage", "arms": 2.0, "mul": {"dmg": 1.6}},
]
const DAILY_ZS: int = 40
const STRANGE_ZS: int = 150
const STRANGE: Array[Dictionary] = [
	{"id": "slipper", "name": "Glass Slipper", "hero": "ben", "wish": "glass", "twists": ["sugar", "legs"], "goal": 2, "line": "Everything breaks tonight, including you"},
	{"id": "suitcase", "name": "Wrong Suitcase, Wrong Bed", "hero": "knight", "wish": "swap", "twists": ["duet", "rush"], "goal": 2, "line": "Two weapons you did not pack, and the whole town came along"},
	{"id": "feather", "name": "Feather Pillow", "hero": "goose", "wish": "slippers", "twists": ["feather", "short"], "goal": 3, "line": "Up you go, and the moon is in a hurry"},
	{"id": "snack", "name": "Bring a Snack", "hero": "nan", "wish": "supper", "twists": ["sale", "famous"], "goal": 2, "line": "Everybody important came, and it is all half price"},
	{"id": "rang", "name": "Somebody Rang Twice", "hero": "bruno", "wish": "legend", "twists": ["bells", "glass"], "goal": 1, "line": "One boss, already angry, and one punch is all you get"},
	{"id": "pocket", "name": "Empty Pockets", "hero": "raccoon", "wish": "early", "twists": ["sale", "rush"], "goal": 2, "line": "Cheap things, a crowd, and never enough coins"},
	{"id": "shift", "name": "Night Shift", "hero": "toot", "wish": "headstart", "twists": ["short", "famous"], "goal": 3, "line": "No brakes, no time, and lots of very important passengers"},
	{"id": "hands", "name": "Two Left Hands", "hero": "bill", "wish": "second", "twists": ["duet", "sugar"], "goal": 2, "line": "Two weapons, two hands, and skills that never stop"},
	{"id": "croak", "name": "Loud Night", "hero": "frog", "wish": "slippers", "twists": ["legs", "rush"], "goal": 2, "line": "Big jumps, and the whole pond came to watch"},
	{"id": "gil", "name": "Deep End", "hero": "fish", "wish": "pocket", "twists": ["sale", "famous"], "goal": 2, "line": "Everything is cheap, and everybody important is here"},
	{"id": "monday", "name": "Five More Minutes", "hero": "sloth", "wish": "breakfast", "twists": ["short", "bells"], "goal": 2, "line": "The moon is in a hurry, and the boss is already cross"},
	{"id": "dot", "name": "Lucky Dig", "hero": "mole", "wish": "lucky", "twists": ["sugar", "rush"], "goal": 2, "line": "Skills all night, and a crowd to use them on"},
	{"id": "octo", "name": "Eight Hands", "hero": "octo", "wish": "second", "twists": ["duet", "famous"], "goal": 2, "line": "Two weapons only, and every foe thinks it is special"},
	{"id": "shep", "name": "Counting Sheep", "hero": "shep", "wish": "pillow", "twists": ["rush", "short"], "goal": 3, "line": "Too many sheep, and too little night"},
	{"id": "wick", "name": "Last Candle", "hero": "wick", "wish": "glass", "twists": ["glass", "legs"], "goal": 1, "line": "Everything burns tonight, including you"},
	{"id": "tuck", "name": "Slow and Steady", "hero": "tuck", "wish": "supper", "twists": ["feather", "sale"], "goal": 3, "line": "Light as a feather, and everything half price"},
]


static func strange(id: String) -> Dictionary:
	var i: int = Db.at(STRANGE, id)
	return STRANGE[i] if i >= 0 else {}


static func wish(id: String) -> Dictionary:
	return WISHES[Db.at(WISHES, id)]
static func visit(id: String) -> Dictionary:
	return VISITS[Db.at(VISITS, id)]



static func level(i: int) -> Dictionary:
	if i < Db.LEVELS.size():
		return Db.LEVELS[maxi(0, i)]
	var n: int = mini(i - Db.LEVELS.size() + 1, RUNGS.size())
	var d: Dictionary = Db.LEVELS[2].duplicate()
	d.erase("first")
	d["id"] = "sleepless"
	d["rung"] = n
	d["name"] = "Sleepless %d" % n
	d["what"] = RUNGS[n - 1]["what"] + ("" if n == 1 else ". And the %d before it" % (n - 1) if n > 2 else ". And the one before it")
	d["zs"] = float(Db.LEVELS[2]["zs"]) + RUNG_ZS * n
	return d



static func today() -> String:
	return Time.get_date_string_from_system(true)



static func daily(day: String) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash("moon " + day)
	var a: int = r.randi() % TWISTS.size()
	var b: int = (a + 1 + r.randi() % (TWISTS.size() - 1)) % TWISTS.size()
	return {"day": day, "hero": Db.HEROES[r.randi() % Db.HEROES.size()]["id"], "twists": [TWISTS[a]["id"], TWISTS[b]["id"]], "seed": 1 + r.randi() % 1000000}



static func spoken(day: String) -> String:
	var p: PackedStringArray = day.split("-")
	return "%d %s" % [int(p[2]), ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"][clampi(int(p[1]) - 1, 0, 11)]] if p.size() == 3 else day



static func tomorrow(day: String) -> String:
	var d: Dictionary = daily(Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string(day) + 86400))
	var t: Array = d["twists"].map(func(id: String) -> String: return TWISTS[Db.at(TWISTS, id)]["name"])
	return "Tomorrow you dream you are %s. %s, and %s." % [Db.hero(d["hero"])["name"], t[0], t[1]]


static func brag(day: String, first: Array, best: int) -> String:
	var hero: String = Db.hero(daily(day)["hero"])["name"]
	var score: int = int(first[0])
	var places: int = int(first[1]) if first.size() > 1 else 0
	var woke: int = int(first[2]) if first.size() > 2 else 0
	var lit: int = clampi(roundi(float(first[3]) / 7.0 * 5.0), 0, 5) if first.size() > 3 else 0
	var moons: String = "\U01F315".repeat(lit) + "\U01F311".repeat(5 - lit)
	var top: String = "\U01F319 %s points (first try)" % _long(score) + (" \u00B7 best %s" % _long(best) if best > score else "") + " \u00B7 %s" % hero + (" \u00B7 %d place%s" % [places, "" if places == 1 else "s"] if places > 0 else "")
	var low: String = moons + (" never woke the moon" if woke == 0 else " woke the moon once" if woke == 1 else " woke the moon %d times" % woke)
	return "Who Woke the Moon? Dream of %s\n%s\n%s" % [spoken(day), top, low]


static func _long(n: int) -> String:
	var s: String = str(absi(n))
	var out: String = ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func dreamt_of_7(days: Dictionary, day: String) -> int:
	var t: int = Time.get_unix_time_from_datetime_string(day)
	var n: int = 0
	for k: int in 7:
		n += int(days.has(Time.get_date_string_from_unix_time(t - k * 86400)))
	return n


static func streak(days: Dictionary, day: String) -> int:
	var t: int = Time.get_unix_time_from_datetime_string(day)
	var n: int = 0
	if not days.has(day):
		t -= 86400
	while days.has(Time.get_date_string_from_unix_time(t)):
		n += 1
		t -= 86400
	return n
