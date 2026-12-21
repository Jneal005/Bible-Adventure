# Known issues and limits

| Issue | Impact | Plan |
| --- | --- | --- |
| If you die or reset while the story is moving you to a new place, you can come back in the village while the story goes on (found by reading the code, 2026-12-21) | Rare; goals tied to that place cannot be done until you leave the story and start again | Make the respawn finish the move |
| Pressing A on a story window while flying in Genesis 1 can also lift you a little | Small | Change carefully: the same button rises, and a wrong change could stop rising |
| Genesis 1 day 5 (birds and sea) ran at 20 fps on average, at times 4, in Studio on J's PC | May stutter on slower devices | Lighten that scene |
| In the story, animals stop turning to you after GEN 3:7, but do not yet move away as the script says | Small | Add when the animals get more movement |
| The fig-leaf aprons are sewn with one choice in the story window, not in the journal as the script says | Small | J to say whether it should be a task |
| Sound levels were measured and evened out, but nobody has listened. Clearing thorns uses the digging sound | Some may be too loud, too quiet or not fit | J to listen; volumes are in Sounds.luau |
| Genesis 1 was tested with the keyboard only. Looking round with the mouse was not tested | Turning may feel too fast or slow | J to try it |
| Other players see nothing where you stand while you look through Adam's eyes | Only matters with several players | Decide when playing together is planned |
| Bundle is 7.3 MB (1.6 MB gzipped) because the whole Babylon.js library is imported | Slower first load | Switch to tree-shaken deep imports in Phase 8 (or sooner if load time hurts) |
| 3D inside the private Claude playtest page is unconfirmed | Link may show an error instead of the game | J to try it; fallback is a free static host |
| Placeholder art (simple shapes) | Not the final look | Phase 3 |
| In the garden you see through your own eyes, which locks the mouse. Opening the journal there should free it. The game reports it free, but Windows kept the pointer pinned for Claude's simulated mouse | Close and the note boxes may not be clickable there. J (the key) still closes the journal | J to try it with a real mouse |
| The dust was not caught in a still picture. Walking and running look right on screen | The dust may need softening | Look again while someone else runs |
| Gamepad and touch work in Studio's simulator only | Never tried on a real Xbox, phone, tablet or gamepad | J to try on Xbox after publishing; phones once they are allowed |
| Xbox: typing with the console's own on-screen keyboard is untested (Studio has none) | Notes or a typed animal name could misbehave | J to try one note and one name; ready names always work |
| A newly opened Studio on J's PC could not connect ("Studio is unable to connect"); the one already open works. AVG checks secure connections, and Studio refused its certificate | Closing Studio may make it hard to open again | Publish before closing it. Antivirus settings are J's to decide |
| Camera can clip into large trees' leaves | Minor visual | Revisit with real models in Phase 3 |
| In Studio on J's PC the garden runs at about 37 fps and the ark valley with all the animals at 39 (was 29 for both); an empty sky gives 59 | Below 60 fps there | Measure the published game by itself |
| The river sounds load but have not been listened to | Volume may need changing | Listen |
| Practice ground: difficulty and accessibility choices are not saved between visits | Chosen again each time | Add to the save once J likes them |
| Practice ground: players move their own characters, as Roblox does, so the server does not yet check for impossible speed | A cheater could outrun animals; health, strength and blows stay with the server | Before it is used in an episode |
| Genesis 4-11: sounds not listened to; never played by two people | May need changes | J to review; test with a second player |
| Episode 7: donkeys make no sound, and drawing water uses the splash already in the game | Small | Look for free recordings |
| Episode 8: the raid was played in Studio with scripted requests, not with real keys, a real controller or a thumb | Keys and buttons may feel wrong or clash | J to try it; keys are in Keys.RAID |
| Episode 8: the raid's difficulty was set by tests and one scripted fight | May be too easy or too hard | J to try all three levels |
| Episode 8: in the raid the allies' own fight is only seen from far off, as running | Small | Add when people get more movement |
| Episode 16: played with scripted steps on keyboard layout only, not with a real controller, touch or an Xbox | Same shared controls as before, so the risk is small | J to try it |
| Episode 16: the basket is larger than a real one for a baby would be | Small | Kept big so it is seen from the reeds; change if J wants |
| Episode 17: played with scripted steps on keyboard layout only, not with a real controller, touch or an Xbox | Same shared controls as before, so the risk is small | J to try it |
| Episode 17: the fire in the bush makes no sound | Small | Look for a free recording |
| Episode 18: played with scripted steps only, not with a real controller, touch or an Xbox | Same shared controls as before | J to try it |
| Episodes 17 to 21: the new sounds were chosen by name and measured for loudness, but nobody has listened to them in the game | Small | J to listen; say which to change |
| Episode 19: played with scripted steps only, not with a real controller, touch or an Xbox | Same shared controls as before | J to try it |
| Episode 19: on the beat, the ring is drawn on the screen but no drum sounds with it | Small | Add a soft drum if J finds it hard |
| Episode 20: played with scripted steps only, not with a real controller, touch or an Xbox. The battle was fought by a script on the Story level, and simulated on Gentle and Steady | How hard it feels is a guess | J to try it and say |
| Episode 20: in the battle the camera does not turn toward the nearest enemy by itself | Small | Decide after J has tried it |
| Episode 20: Moses sits low against the stone; there is no real sitting pose yet | Small | Make a sitting pose if J wants it |
| Episode 21: played with scripted steps only, not with a real controller, touch or an Xbox | Same shared controls as before | J to try it |
| Episode 21: the trumpet is three recordings of a blown horn, chosen by name and measured, not heard by anybody yet | It may not sound like a ram's horn | J to listen |
| Episode 22: played with scripted steps only, not with a real controller, touch or an Xbox | Same shared controls as before | J to try it |
| Episode 22: choosing a board, curtain or pillar of the wrong measure was not tried in play | The message may read oddly | J to try one |
| Episode 22: family members can stand close to the camera at the court gate | Small | Move them if it bothers J |
| Episode 18: in the night march, people in the crowd can walk very close to the camera | Small | Widen the path if it bothers J |
