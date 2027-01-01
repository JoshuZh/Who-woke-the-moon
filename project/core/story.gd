class_name Story
extends RefCounted



const INTRO: Array[Array] = [
	[[], "Every night, once the last light is out, the Moon falls asleep. And while she sleeps, she dreams for everybody."],
	[["sheep", "ghost", "teddy", "baaron"], "The good dreams go down to the pillows. The bad ones stay up there, where they cannot hurt anyone."],
	[["gong", "moon"], "Last night, somebody rang the gong."],
	[["goose", "knight"], "Now the Moon is waking up, and thousands of her bad dreams have come down to us. Somebody has to put her back to sleep. You are awake anyway. Every bad place has a little gong of its own: ring it, and its boss comes out."],
]


const ENDING: Array[Array] = [
	[["moonasleep"], "The Moon yawns, so wide that the tide goes out. One eye falls shut. Then the other."],
	[["sheep", "teddy", "ghost"], "The bad dreams look at each other and feel a bit silly. One by one, they go home."],
	[["you", "zed"], "It is quiet now. You could go back to bed. You only wish you knew why you got up in the first place. Something about being thirsty."],
]


const GOODNIGHT: Dictionary = {
	"close": "So close. I almost felt sorry for it.",
	"early": "Already? I had not even opened one eye.",
	"seen3": "I saw you. Every single time.",
	"never": "I never saw you once. The bad dreams did, though.",
	"party": "All of you in one bed. How sweet.",
	"wide": "Now I am wide awake. Thank you very much.",
	"tuck": "Back in your shell, little one.",
	"sloth": "You were asleep before I was.",
	"goose": "Honk all you like. I am the moon.",
	"ben": "Careful. You crack so easily.",
	"wick": "Lights out, little candle.",
	"knight": "Take the bucket off. You will sleep better.",
	"frog": "Croak if you must. Quietly.",
	"nan": "At your age you should be in bed. Oh. You were.",
	"raccoon": "Put the fireworks back where you found them.",
	"fish": "Back in your bowl, Captain.",
	"mole": "Dig yourself a nice warm bed.",
	"octo": "Eight arms, and not one of them tucked in.",
	"bill": "Back in your clock, cowboy. It is nearly the hour.",
	"bruno": "Still standing? Lie down. That is an order.",
	"toot": "Last stop. Everybody off.",
	"shep": "Count your own sheep tonight.",
	"": "Same time tomorrow?"}


static func goodnight(run: Run, party: bool) -> String:
	var left: float = run.boss.hp() if run.boss != null else -1.0
	var seen: int = run.moon.caught_total
	var test: String = "close" if left > 0.0 and left <= 0.15 else "early" if run.time < 150.0 else "seen3" if seen >= 3 else "never" if seen == 0 and run.moon.pulls >= 3 else "party" if party else "wide" if run.moods() >= 5 else str(run.hero.data["id"])
	return GOODNIGHT.get(test, GOODNIGHT[""])


const PAGES: Dictionary = {
	"downs": ["What the sheep saw", "\"We were being counted, like every night. Then somebody rang the gong, very loud, and the moon woke up. Now nobody can sleep, and the Baaron is furious.\""],
	"dunes": ["A note in the sheets", "Somebody got out of this bed in the middle of the night. The blanket is still thrown back. The footprints are bare, and small, like a child's."],
	"toybox": ["What Jack heard", "\"I sit in a box, so I saw nothing. But I heard feet on the stairs. They stepped on the creaky one. Whoever it was did not know the way in the dark.\""],
	"bath": ["Written on the mirror", "They stopped here first, to get a drink. The tap was running, and one glass is gone from the shelf. The Duke saw who it was, but all he will say is \"quack\"."],
	"bog": ["Mother Toadlight's guest book", "\"Somebody small came by and asked for a light, because it was so dark. They said thank you. I do not think they meant any harm.\""],
	"kitchen": ["A note on the fridge", "\"One glass of water.\" And under it, in bigger letters: \"AND A BISCUIT.\" So they were only thirsty."],
	"attic": ["Behind an old painting", "\"The gong is mine. I hung it up in the clouds, where nobody could ring it by accident. Only somebody who was lost in the dark, looking for the light switch, could ever find it.\""],
	"funfair": ["The lost children's desk", "A lost child waited here until twenty past three. Nobody came. So they walked towards the biggest light they could see: the moon."],
	"far": ["Marks in the moon dust", "It happened here. There is a ring in the dust where somebody put down a glass. Next to it hangs the string of the gong. In the dark, it feels just like the string of a lamp."],
	"cloud": ["A letter from the good dreams", "\"We are not angry. It was our night off, that is all. We are sorry that the bad dreams had to do our work.\""],
	"drawer": ["Pinned to an odd sock", "All lost things end up in this drawer. There is one small slipper in here too. Whoever lost it must have a cold foot by now."],
	"globe": ["Under the snow globe", "Hold it still and look inside. There is a little house with a light on, and somebody at the table with a glass of water. They cannot sleep either."],
	"library": ["A book with a missing page", "The Librarian knows how the story ends, but somebody has torn out the last page. \"Look under the bed,\" she says."],
	"garden": ["Gnorman's diary", "\"Three o'clock. Nothing to report. Ten past three: small feet in the wet grass, coming from the house. They stopped to look at the snails. I did not move. I am very good at not moving.\""],
	"laundry": ["Found in a pocket", "A wet drawing, washed at forty degrees. You can still see a bed, a very big moon and somebody small holding a string. Under it: \"ME\"."],
	"school": ["An essay, not finished", "\"What I did last night. Last night I got up because I was thirsty, and then I\" and there it stops. The teacher has written: \"And then? See me.\""],
	"fishbowl": ["Written in the gravel", "\"Somebody tapped on the glass and said sorry for waking me. It was very kind. Somebody tapped on the glass and said sorry for waking me. It was\""],
	"board": ["The score sheet", "Two names, a grown-up's and one in wobbly letters. The game stops in the middle, at bedtime. \"To be continued tomorrow. Now go to sleep, both of you. No more water!\""],
	"over": ["Carved into the fence", "\"From up here I saw a little light go on, and feet on the stairs, and a glass being filled. I mooed, to say hello. That may have been a mistake.\""],
	"day": ["The morning paper", "MOON WAKES UP IN THE MIDDLE OF THE NIGHT! And on the last page, very small: \"Found: one glass, half full. Did you leave it behind?\""],
	"under": ["Written with one long finger", "\"I knock every night, and nobody ever knocks back. I never wanted to scare you. I saw who woke the moon, and I wanted to tell you.\""],
	"last": ["The last page", "It was you.\n\nYou woke up thirsty and went to get a glass of water. On the way back you got lost. You pulled a string to turn on the light, but it was the string of the gong.\n\nThe thing under your bed saw it all, and never told anybody. That is what friends do. It has your other slipper."],
}




const SAYS: Dictionary = {
	"baaron": ["Do you know how long it takes to grow this?", "Fine. I was only... counting...", "Forty thousand and one. Forty thousand and you."],
	"scarecrow": ["Mind the coat! Somebody lives in it.", "Small feet. I saw small feet. Caw.", "The crows remember you."],
	"nightmare": ["You are not even screaming. Rude.", "I did not wake anybody. I was late, for once.", "Same dream again?"],
	"bedthing": ["You never looked. Not once.", "They left a slipper. I kept it safe.", "You looked under the bed after all."],
	"hotbottle": ["Careful. I am all that keeps you warm.", "The bed was still warm when I got there...", "Refilled, and cross."],
	"oldtock": ["Tick. That was a good spring!", "Ten past three. That is when it rang.", "You are late again."],
	"toadlamp": ["Not the little lamps!", "They said thank you. Nobody ever says that...", "I kept a light on for you. This one."],
	"moon": ["Somebody rang. SOMEBODY rang.", "...was it a school night?", "You again. I was almost asleep."],
	"jack": ["Wind me up again! Again!", "The creaky stair. They stepped on it. Ha.", "Pop goes the... oh, it is you."],
	"matryoshka": ["There is a smaller one of me who hates you.", "The smallest of us waved to them.", "We counted ourselves. All here."],
	"popup": ["You have skipped a page!", "And they all lived... wait, one is missing...", "Chapter two: you again."],
	"duke": ["One is not amused.", "One saw who drank the water. One will say only: quack.", "Quack. Which means: get out."],
	"crabtaps": ["Too hot! Too cold!", "The tap was still dripping. Not our fault.", "Lukewarm to see you."],
	"leftovers": ["I was going to be soup!", "Only a biscuit is missing. One. I counted.", "Still in date. Barely."],
	"bigkettle": ["I am about to say something loud.", "They only wanted water. Nobody asked for tea...", "I have been waiting to boil."],
	"wardrobe": ["Do not look in the left pocket.", "A dressing gown is gone. A very small one.", "You left the door open last time."],
	"rockhorse": ["Sixty years! And now everybody wants a ride!", "I heard bare feet, and then the attic door...", "Back in the saddle. No."],
	"claw": ["So close! Try again!", "They had no coins. I let them win one anyway.", "Insert yourself to continue."],
	"stork": ["You will have to sign for that.", "Wrong address. It was the right child, though.", "Second delivery attempt."],
	"catcher": ["That one was somebody's favourite.", "I caught a dream about a glass of water.", "You left a dream here last time."],
	"oddsock": ["There were two of us, once.", "There is one small slipper in the drawer. It lost its other half too.", "Have you found the other one?"],
	"grandmoth": ["You taste of wool.", "A light went on. I had to look. I always have to look.", "I saved you a sleeve."],
	"nutcracker": ["Stand up straight when you hit me.", "I was told to guard the door. Nobody told me from whom.", "At ease. No, not you."],
	"yeti": ["I had JUST dropped off.", "Somebody waved at me through the glass. Small hand.", "Close the door. It is cold."],
	"librarian": ["That is a fine. A large one.", "The last page is under the bed. Shhh.", "You have something of ours. It is overdue."],
	"sun": ["It is morning when I say it is.", "Five more minutes, then. Only five.", "Up. Up. Up."],
	"gnome": ["Chipped! You CHIPPED me!", "They were kind to the snails. I remember that.", "I have not moved since last time. Honest."],
	"washer": ["Do not open the door while I am running!", "I had a small pair of pyjamas in here. Wet knees.", "Forty degrees, and one of you."],
	"goldie": ["Oh! Hello! Who are you?", "Somebody tapped on my glass. When? What glass?", "Oh! Hello! Who are you?"],
	"queen": ["You are not even on this board.", "There was a child who played with me. They always let the pawns win.", "Same positions as last time."],
	"cow": ["Mooove.", "I saw the light go on. I only wanted to say hello.", "You came all the way up here again?"],
	"exam": ["Turn over your paper. NOW.", "Nobody ever gets the last question right. Who woke the moon?", "You may have another try."],
	"underbed": ["Knock, knock.", "I only ever wanted to give them back.", "You knocked this time."],
}


static func says(id: String, when: int) -> String:
	return SAYS[id][when] if SAYS.has(id) else ""
