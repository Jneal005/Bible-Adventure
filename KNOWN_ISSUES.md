# Known issues and limits

| Issue | Impact | Plan |
| --- | --- | --- |
| In the story, animals stop turning to you after GEN 3:7, but do not yet move away as the script says | Small | Add when the animals get more movement |
| The fig-leaf aprons are sewn with one choice in the story window, not in the journal as the script says | Small | J to say whether it should be a task |
| The story sounds play in the right scenes, but Claude cannot hear them. Clearing thorns uses the digging sound | Some may be too loud, too quiet or not fit | J to listen; volumes are in shared/Sounds.luau |
| Genesis 1 was tested with the keyboard only. Looking round with the mouse was not tested | Turning may feel too fast or slow | J to try it |
| Other players see nothing where you stand while you look through Adam's eyes | Only matters with several players | Decide when playing together is planned |
| Bundle is 7.3 MB (1.6 MB gzipped) because the whole Babylon.js library is imported | Slower first load | Switch to tree-shaken deep imports in Phase 8 (or sooner if load time hurts) |
| 3D inside the private Claude playtest page is unconfirmed | Link may show an error instead of the game | J to try it; fallback is a free static host |
| Placeholder art (simple shapes) | Not the final look | Phase 3 |
| In the garden you see through your own eyes, which locks the mouse. Opening the journal there should free it. The game reports it free, but Windows kept the pointer pinned for Claude's simulated mouse | Close and the note boxes may not be clickable there. J (the key) still closes the journal | J to try it with a real mouse |
| The dust was not caught in a still picture. Walking and running look right on screen | The dust may need softening | Look again while someone else runs |
| The softer look costs about 5 ms a frame on J's PC when the PC is fully busy (37 to 31 fps). Not yet measured on a quiet PC | May miss 60 fps | Measure again when the PC is quiet, before using the look everywhere |
| No gamepad or touch controls | Keyboard and mouse only | Postponed |
| Camera can clip into large trees' leaves | Minor visual | Revisit with real models in Phase 3 |
| The garden runs at 25 to 30 fps on J's PC with the processor fully busy. Switching off trees, animals or shadows made little difference | Below 60 fps there | Measure on a quiet PC before adding more |
| The river sounds load but have not been listened to | Volume may need changing | Listen |
| Practice ground: difficulty and accessibility choices are not saved between visits | Chosen again each time | Add to the save once J likes them |
| Practice ground: players move their own characters, as Roblox does, so the server does not yet check for impossible speed | A cheater could outrun animals; health, strength and blows stay with the server | Before it is used in an episode |
| Genesis 4-11: sounds not listened to; never played by two people, or with touch or a gamepad | May need changes | J to review; test with a second player |
| Episode 5 runs at about 29 frames a second in the valley with all the animals, on J's busy PC | Below 60 fps there | Measure on a quiet PC |
