# 3.6.0 co-op: two-PC checklist

Both PCs on the same build. 3.7.0 uses co-op version "17", so a 3.6.0 or 3.5 PC must be told "You need the same version of the game". One line per change. Tick each one.

- [ ] **A37 level bar past 15:** in a 2-player night, past level 15 the XP bar fills all the way to 100% before each level-up (it used to level up at about 60%).
- [ ] **A38 levelling pace:** 2 players reach about level 15 in the first place, and at the same minute their level is within a few of a solo night on the same seed. The share is `const SHARE` in game/coop.gd (now 1.0; 0.2 made a 2-bot team level 4–6 levels ahead of solo). Also try 3 and 4 players, which were never tested.
- [ ] **A39 guest moon stars:** the guest (not the host) lies still through a whole look; "The moon saw nothing" shows on the guest and the shared XP bar moves on both screens.
- [ ] **A40 moon while the host is down:** the host gets downed and stays down for 90 s; the guest still gets a moon look in that time. With 10% packet loss (clumsy on Windows), every host yawn still reaches the guest.
- [ ] **A41 card countdown and shield:** open the cards in co-op; "Picked for you in N" counts down from 25 and turns pink under 6; a card is picked for you at 0. Open cards next to foes: you start taking hits about 6 s after the cards open.
- [ ] **A42 Steam invite:** during a night (solo or hosted co-op), accept a Steam invite: a page asks "A friend asked you to join / Leave this night?"; "Stay" puts you back in the night unchanged; "Join them" ends your night (Zs kept) and joins. In a room with no night it says "Leave this room?". With no night and no room, the invite joins straight away as before.
- [ ] **A42 rejoin slot:** a guest who goes to bed and rejoins keeps their colour, and a full 4-player room still tells a 5th PC "The bed is full". (The fix itself guards a repeated "hello" from the same connection, which a normal game never sends, so this line only checks that nothing broke.)
- [ ] **A42 clock door (must still work):** a guest uses the clock door (clock 0); the moon is pushed back for everyone as before.
- [ ] **A43 who woke the moon:** the guest moves during a look and gets caught: both screens show "Who woke the moon?", the host sees "<guest name> did." and the guest sees "You did."; a second catch by the same player within 10 s shows no second banner; a later one says "That is N times tonight". Nothing flashes.
- [ ] **A44 watch a friend:** get downed with a friend awake: after about 3 s the camera glides over to circle the nearest awake friend (the first 1.5 s still show your own bed as before); the HUD says "Fast asleep. Watching <name>". With 3+ players, the skill keys switch friends, and pressing them while asleep does not fire your skills after you are woken. When the friend wakes you, the camera comes back to your hero.
- [ ] **A44 solo unchanged:** die in a solo night: the camera circles your own bed exactly as in 3.5.
