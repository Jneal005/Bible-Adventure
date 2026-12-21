# Decision log

## J's approved decisions
| Date | Decision |
| --- | --- |
| 2026-12-17 | Translation: KJV, kept swappable for other translations later |
| 2026-12-17 | Play style: open exploration action-adventure; art inspired by J's two reference images (original art only) |
| 2026-12-17 | Combat: full action-adventure, faithful to the text, realistic but never gory |
| 2026-12-17 | Audience: all ages / families |
| 2026-12-17 | 3D game, played in the browser |
| 2026-12-17 | Phase 0 plan approved, keeping J's original phase order; Babylon.js + TypeScript |
| 2026-12-17 | Repository: Jneal005/Bible-Adventure (public) |
| 2026-12-18 | J played the Roblox pilot and saved the place: "I like how the game feels so far". Work continues on Roblox; the browser build stays in the repo, unchanged |
| 2026-12-18 | **Platform: Roblox for good.** All future work happens on Roblox; the browser version stays in the repo, untouched, as a backup. Replaces "3D game, played in the browser" |

## Claude's technical decisions
| Date | Decision | Reason |
| --- | --- | --- |
| 2026-12-17 | Babylon built-in collisions instead of Havok physics for the character | No extra download; enough for Phase 1 movement; revisit if physics objects are needed |
| 2026-12-17 | Vite + Vitest + Playwright + GitHub Actions | Free, standard, fully scriptable |
| 2026-12-17 | Pure logic modules separate from Babylon classes | Unit-testable without a browser |
| 2026-12-17 | `window.__game` test hooks, including `simulate(keys, seconds)` | Browser tests check position and run movement for fixed game time, independent of machine speed |
| 2026-12-17 | Production build uses relative paths (`base: "./"`) | Build works from any host or folder |
| 2026-12-17 | Playtest builds offered as a private Claude page | Free, private to J; WebGL there still to be confirmed by J |
| 2026-12-18 | Roblox pilot: rebuild Phase 1 only in Roblox (`roblox/`), keep browser build | J chose "Pilot on Roblox first" after the Roblox check; Studio MCP runs on J's computer |
| 2026-12-18 | Roblox pilot: invisible barriers above the boundary walls | Roblox's jump plus automatic step-up cleared the 3 m walls, so players fell out of the world |
| 2026-12-18 | Roblox pilot: player and camera start facing the ledges, stairs and ramp | The default start faced away from the course; turning the spawn point alone left the camera behind |
| 2026-12-18 | Roblox pilot: one outline (Highlight) per object, 20 in total, walls sharing one | A single outline only showed against the sky. Highlights are limited (31 budgeted), so bigger areas will need another method |
| 2026-12-18 | Roblox pilot: keep Roblox's arrow keys (left and right turn the camera) | Standard for Roblox players; differs from the browser build, where all four move. WASD is the same in both |
| 2026-12-18 | Roblox pilot: furthest zoom 14 m | Matches the browser build; the default let players see over the walls |
| 2026-12-18 | Phase 2 starts on Roblox, in small slices | Follows J's reaction to the pilot; J confirmed Roblox as the final platform later the same day |
| 2026-12-18 | Interactions: Roblox ProximityPrompts drawn in our own style; words in a data module, rules in a pure module; the server decides the result | Works with keyboard, touch and gamepad; words can change without touching logic |
| 2026-12-18 | Dialogue: words in `Dialogues`, rules in `DialogueRules`; scripture lines hold only a reference, never typed text | KJV text can plug in from verse data in Phase 4, and other translations later |
| 2026-12-18 | The server keeps each player's place in a talk and checks every choice | Players cannot skip ahead or break a talk by sending false choices |
| 2026-12-18 | One server module (`Session`) holds each player's progress; goals wait for named events such as `use:well` | Items, checkpoints and saving can share one record, and new goals need only data |
| 2026-12-18 | "E" signs are drawn on the screen and follow the thing, instead of Roblox BillboardGuis | BillboardGui placement was off and did not show in test screenshots |
| 2026-12-18 | Checkpoints are marked by a small pile of stones (Gameplay addition) | Simple and fits the setting; no meaning from scripture is claimed |
| 2026-12-18 | Saving goes through `SaveStore` (load and save); for now it only uses memory | Lasting saves need a published place, which needs J's approval |
| 2026-12-18 | If a save cannot be read, the player starts fresh and nothing is saved for that visit | Never overwrite good progress with an empty save |
| 2026-12-18 | A published game saves to DataStores; Studio tests there use a separate store | Test runs never touch real progress |
| 2026-12-18 | First puzzle: three jars on three stones (Gameplay addition). Lifting with full arms swaps jars | An everyday task with no claim about scripture; nobody can get stuck |
| 2026-12-18 | J published the game as Private and turned on Studio access to API services | Needed for lasting saves; it stays Private until J decides otherwise |
| 2026-12-18 | First equipment: a plain walking staff with no powers (Creative reconstruction) | An everyday thing; not a staff or rod from scripture |
| 2026-12-18 | Style sample set in a Judah village about 700 BC; models made in code from simple parts | The Lachish carvings show clothing of that time; everything stays original and in git |
| 2026-12-18 | The plain test trees share one outline | Leaves room for the sample within Roblox's limit |
| 2026-12-18 | J: "Yes, update my private Roblox game now and after each finished feature." | First update published the same day, with the staff and the style sample |
| 2026-12-18 | Place file and playtest screenshots are not committed | The place is built from `roblox/src`; both stay on J's PC |
| 2026-12-18 | J asked for smoother animation, fading, textures and a nicer artistic feel. Tried on the sample only, with Roblox's own surfaces and one free sound | J sees the direction before it is used everywhere |
| 2026-12-18 | J: "go ahead" with four steps: cleaner leaves and grass, more speed, clothing for the player, then the look on the whole test area | Approves the style sample's look |
| 2026-12-18 | The player's Roblox avatar is hidden and replaced by one shared figure in clothing of the time, with no beard (later replaced by the character maker) | Keeps players inside the story's world; skin tone and look choices can come later |
| 2026-12-18 | Simple solid shapes do the bumping; nicer shapes are drawn over them (`Scenery`) | Rules and puzzles stay the same when the art changes |
| 2026-12-18 | J chose "Yes, add a character maker": skin tone, clothing colours, man or woman, all in period clothing; a story can cast you as a named person | Replaces the one shared figure |
| 2026-12-18 | Phase 4 started while Phase 3's visual checks wait for J at the PC | J: "Please continue if you can where you can, don't ask for my approval." This departs from the one-phase-at-a-time rule; Phase 3 is not finished |
| 2026-12-18 | Scripture is read only through `Verses.luau`; the data is PR 3's Genesis 1-3 KJV | One place to check, and one place to change the translation |
| 2026-12-18 | Six or more words in a row from a verse count as quoting it, and need its reference | Catches scripture typed into ordinary text. Long names are excepted |
| 2026-12-18 | **Provisional, J to confirm:** the player watches creation unseen, then plays as Adam; God is never drawn (his words as text, with light and wind); KJV 1769; first-person, modest framing before Genesis 3:7 | The draft script's choices (PR 3), used so work can go on. J gave me the day-to-day decisions: "please do what you can without my approval" |
| 2026-12-18 | Phase 5 (Garden of Eden) started while the visual checks wait | Same message from J. Nothing here is published until it has been seen on screen |
| 2026-12-18 | Every player has Roblox's standard body under the clothing | The avatar is never seen, and a tall one has legs over 50% longer than the clothing fits. It also keeps everyone the same size, so ledges and doors suit all |
| 2026-12-18 | No purple in the maker | True purple came from sea snails and was a rare luxury |
| 2026-12-18 | Stories change a player's look with `Appearance.cast(player, name, look)`; it is never saved | The player's own look always comes back |
| 2026-12-18 | Game title: "Bible: The Game"; goal: fun while learning about the LORD | J named it |
| 2026-12-19 | Phase 7 begins while J's playtest of Genesis 1-3 is still to come | J: "Until I come to test it can you begin on the next part please?" |
| 2026-12-19 | The action rules live in their own folder (shared/Action) and nothing in Genesis 1-3 uses them; a test checks the story steps for action words | No conflict is recorded there |
| 2026-12-19 | Wild animals warn before they charge, stop if you back away, and are driven off, never killed. No blood. With no health left you wake at a safe place | All ages. An episode where the text records a killing will be staged for itself, with its verse |
| 2026-12-19 | Four levels, from "Story: nothing can hurt you" to "Bold". New players start on Gentle | Everyone can reach the story |
| 2026-12-19 | Scripture for Genesis 4 onward is to be built from content/scripture/kjv/GEN.json on branch claude/project-thread-l8y9mn (PR 3), not the older genesis-1-3.json | The project coordinator reports that file corrected 73 modernised spellings, and that our 80 verses of GEN 1:1-3:24 match it exactly. Not yet re-checked here |
| 2026-12-19 | The practice ground is off by default (PracticeGround.ON) and a test fails if it is switched on | Genesis 1-3 stays as tested until J publishes it |
| 2026-12-19 | J wants the game released so people can play. Claude prepares the description, pictures and checks (RELEASE_NOTES.md). J publishes, and J alone changes who can play | J, as passed on by the project coordinator: "Okay I wanted to stop you so we can publish the game so people can play" |
| 2026-12-19 | Suggested for the first public version: computers only, and one player per server. J decides | Genesis 1 has no touch or gamepad controls, and two players together is untested |
| 2026-12-19 | Phase 7 is paused until after the release. Its practice ground was never built in the real place. A second Studio opened on a local copy could not reach Roblox to sign in (its secure connections were refused, on a PC where the antivirus scans them), so nothing was played | The antivirus is left as it is; that is for J to decide |
| 2026-12-19 | J published Genesis 1-3 to Roblox and set one player per server (seen on the Access page). J believes the game is open to all, but at 05:18 UTC Roblox still listed it as private and unrated, so the public release is not recorded as done | J: "It's been published", "I think I did everything besides look around". Read-only check of Roblox's public records |
| 2026-12-19 | In Genesis 1 each change in the world waits for its verse, and a test checks the order. The world is drawn on each player's own screen | The witness causes nothing; each player watches at their own pace |
| 2026-12-19 | Most clouds drift off as the waters are gathered, and the sea hides the land until GEN 1:9 | So the lights of the fourth day can be seen, and nothing shows before its verse. Creative reconstruction |
| 2026-12-19 | The witness can look round with the arrow keys as well as the mouse | Easier for players who cannot use a mouse |
| 2026-12-19 | GEN 3:1-6 has no player action at all: the fruit is held out, the eyes go down, and it is dark | The player never presses a button to eat, and no eating is shown |
| 2026-12-19 | Eve is seen in full only after GEN 3:21; before that, only her face and hair among leaves. Adam is first seen in the fig-leaf apron | Modest framing (J to confirm) |
| 2026-12-19 | The serpent is only a head and neck among leaves until GEN 3:14, then goes on its belly | The text does not say how it looked before |
| 2026-12-19 | The cherubims are shapes of light, out of reach behind an unseen wall | Their look is not told in Genesis 3, and they are not enemies |
| 2026-12-19 | Adam has the skin tone and beard each player chose | The text does not describe him, and the player is him |
| 2026-12-19 | Episodes play from their data files; `StoryStage` only says how the beats between verses are acted out | The verses can never be skipped, reordered or retyped, and tests check it |
| 2026-12-19 | Story animals and people are shown on each player's own screen | One player's story never disturbs another's |
| 2026-12-19 | What a player does early still counts toward a later goal | Nobody has to do the same thing twice |
| 2026-12-19 | Before GEN 2:17 is heard, the tree of knowledge shows GEN 2:9, not the command | The command has not been given yet at that point in the story |
| 2026-12-18 | The garden's grass is an even painted green, not Roblox's tall blades | The blades hid the flowers and small animals |
| 2026-12-18 | While you read or talk in first person, the view holds still and the mouse is freed | First person locks the mouse, so buttons could not be clicked |
| 2026-12-19 | Genesis 4-11 is built in new lands far from the old ones, each described by one file (`Lands.luau`) | One builder and one set of tests serve every later episode |
| 2026-12-19 | What changes in a story (the ark, the tower, a withered field) is shown on each player's own screen | Players at different places in the story can share a server |
| 2026-12-19 | Episode 4: the player is Abel, then Cain from GEN 4:5. GEN 4:8 is read while two small figures walk away far off; then black and silence | The killing is never played or shown |
| 2026-12-19 | Episode 4: no altar, no fire from heaven, no mark drawn on Cain | The text describes none of them |
| 2026-12-19 | Episode 4: "And he said, I know not..." is split, so the player chooses Cain's own words; the words still come from the verse data | One fixed choice, as in Genesis 3 |
| 2026-12-19 | New work is tested by loading it into a play session that is thrown away, not by changing J's open place | J's place and the published game stay as J left them until J reviews |
| 2026-12-19 | Episode 6: the player is an added, unnamed brick-maker who never hears GEN 11:6-7; those verses are read with no light and no voice in the scene | The text does not say the builders heard them |
| 2026-12-19 | Episode 6: strange speech is drawn as plain shapes, not letters of any real language | No real people or language is made the "confused" one |
| 2026-12-19 | Episode 6: the tower is a stepped brick tower with three levels, and it is not shown falling | The text gives no shape, and says only that they left off to build |
| 2026-12-19 | Episode 6: the ladder pulled away, the cloth, the goats and the blue door are added, and labelled as added | Gameplay for GEN 11:7-8 that changes nothing in the text |
| 2026-12-19 | Episode 5: the player is Japheth, who says nothing | Scripture gives Japheth no words here |
| 2026-12-19 | Episode 5: the ark is a plain long box of 300 x 50 x 30 cubits (a cubit taken as 45 cm), three stories, one door in the side, a window under the roof. Inside, only the middle 60 m can be walked | GEN 6:14-16. The text gives no bow or keel shape |
| 2026-12-19 | Episode 5: "by sevens" is shown as seven of each | GEN 7:2-3 is read as seven or as seven pairs; we show the plain number and say nothing more. Provisional default; for J to review |
| 2026-12-19 | Episode 5: clean beasts shown are sheep, goats and oxen; doves and storks come by sevens because GEN 7:3 says fowls by sevens | The text does not list the kinds |
| 2026-12-19 | Episode 5: the flood is seen only through the window, with rain, sea and sound; nobody is shown in the water | Weight without anything graphic |
| 2026-12-19 | Episode 5: the door closes by itself, with no hand or figure shown | "And the LORD shut him in" (GEN 7:16) |
| 2026-12-19 | Episode 5: the daily round, the leak, the stores' places and the family's wives standing by are added, and labelled as added. The mountain is not named | The text says only "the mountains of Ararat" |
| 2026-12-19 | Episode 5: no length is given for the building of the ark | The text does not plainly say |
| 2026-12-19 | Animals far away or behind you move less often, and their smallest parts (eyes, toes) are not drawn from afar | Nobody can see it, and it frees a quarter of the frame |
| 2026-12-19 | Every sound's own loudness was measured in Studio and is taken out before a volume is set | Recordings differed by up to 80 times, so birds and crowds were all but silent |
| 2026-12-19 | One list of keys, gamepad buttons and touch buttons (Keys.luau); added text says {use} or {journal} and each player reads their own button | Nothing has to be written three times |
| 2026-12-19 | On touch, Run stays on until tapped again | Both thumbs are busy already |
| 2026-12-19 | Episode 7: the player is a herder with no name and does not hear God. GEN 12:7 and 13:14-17 are read with no light, and only Abram builds the altars; the player carries stones | Keeps to who is spoken to in the text |
| 2026-12-19 | Episode 7: pushing in at the well is allowed, but starts your wait again | GEN 13:7 is felt, and peace is the way through, without a fight |
| 2026-12-19 | Episode 7: the map marks only places the verses name, with a note that the text gives no road or distances. Great trees are drawn at Moreh and Mamre, where the KJV says "plain" | Nothing is claimed that the text does not say. J to say if the trees should go |
| 2026-12-19 | Two citations were added to the new scripts (GEN 12:1; GEN 24:32 and 24:54). Not in the game on purpose: GEN 14:13, 19:4-11 and 46:8-27 | Every quote needs its verse; 19:4-11 is not for all ages, the others are told shortly |
| 2026-12-19 | Episodes are built in the order 7, 9, 10, 11, 12, 13, 14, then 8 | Episode 8 has the first combat and needs the most care |
| 2026-12-19 | Episode 9: nothing of the altar, the knife or the binding is drawn. GEN 22:9-13 is read while you look at the mountain from below, and no angel is drawn because the text gives only a voice | All ages; and the young men were told to stay below (GEN 22:5) |
| 2026-12-19 | Episode 9: Isaac is drawn as a youth on the mountain, and says only his KJV words | The text says "the lad" and gives no age |
| 2026-12-19 | Episode 9: Isaac is seen coming back with Abraham. GEN 22:19 names only Abraham; GEN 22:5 says "come again to you". Labelled as added | J to say if it should show only Abraham |
| 2026-12-19 | Episode 9: the game does not say which mountain this was | The text says only "one of the mountains" in "the land of Moriah" |
| 2026-12-19 | Episode 10: Rebekah draws all the water. The player only counts ten trips, then "you stop counting". No verse gives a number | It is the sign the servant prayed for (GEN 24:14, 24:19-20) |
| 2026-12-19 | Episode 10: the servant has no name in the game | GEN 24 does not name him |
| 2026-12-19 | Episode 10: the oath (GEN 24:2-9) is read while the two men talk by the tent; the hand under the thigh is not drawn | Modest for all ages; the words are complete |
| 2026-12-19 | Episode 10: ten camels are drawn at the loading, on the road and at the well; four in the yard, so that it is not crowded | GEN 24:10; the yard is added |
| 2026-12-19 | Episode 11: the player is a shepherd of Isaac's camp in GEN 25 and 27, and Jacob from GEN 28:10. The shepherd is away with the flock while the plan is carried out, and never helps in it | The lie is shown as the text tells it, and is not the player's |
| 2026-12-19 | Episode 11: angels are tall shapes of light with no face and no wings, and above the ladder there is only light | GEN 28:12-13 does not say what they looked like; God is never drawn |
| 2026-12-19 | Episode 11: the ladder has two sides and rungs. Some read the Hebrew word as a stairway; the game follows the KJV word | KJV is the text used |
| 2026-12-19 | Episode 11: Jacob and Esau are drawn as grown men, Esau with red hair | "A cunning hunter" (GEN 25:27); "red, all over like an hairy garment" (GEN 25:25) |

## Assumptions (to confirm)
- KJV 1769 standard text; 66-book canon.
- J plays on a Windows PC with keyboard and mouse. Roblox players may also use phones, tablets and gamepads.
- Performance target 30+ fps on J's computer; phones to be decided.

## Proposals awaiting approval
- Player role in Genesis 1-3: observer during creation days, then Adam from Genesis 2:7.
- God shown only through light, voice-as-text and presence.
- Free-licence (CC0) models and sounds first; hired artist optional later.
| 2026-12-19 | Episode 12: the player is an added young shepherd who goes with Jacob from the well to Succoth | One pair of eyes for twenty years; the named people speak only the verses |
| 2026-12-19 | Episode 12: Galeed, Mahanaim, the Jabbok and Succoth lie in one valley | The real places are days apart; the verses give the order, and the walk stays short |
| 2026-12-19 | Episode 12: the man of GEN 32:24 and Jacob are two dark shapes seen from over the brook. Who the man was is not said | The text says "a man", then "I have seen God face to face"; readers differ, so the game adds nothing |
| 2026-12-19 | Episode 12: the angels of GEN 32:1-2 are far shapes of light on the ridge, like those at the ladder | The verses do not say what they looked like |
| 2026-12-19 | Episode 12: all four hundred men are drawn, simply, behind Esau. No weapons are drawn | GEN 33:1 gives the number; it does not mention weapons |
| 2026-12-19 | Episode 12: the wolves only run from a torch; no fighting | GEN 31:39 speaks of beasts; combat stays in episode 8 |
| 2026-12-19 | Episode 12: lambing, shearing and the night watch stand for Jacob's seven years; they are marked as added | GEN 31:38-40 describes this work |
| 2026-12-19 | Episode 12: nothing is drawn of the wedding night; the feast fades to morning. The kisses of GEN 29:11 and 33:4 are read, not acted | Modest framing |
| 2026-12-19 | Episode 12: the stones are gathered when GEN 31:46 says so, so the last passage of scene 4 is read in two parts | The order follows the text |
| 2026-12-19 | Episode 13: the player is Joseph himself, and speaks only the verses | The story stays with him from Hebron to the prison |
| 2026-12-19 | Episode 13: inside the pit the player sees through Joseph's own eyes | It makes the pit feel deep without anything harsh being shown |
| 2026-12-19 | Episode 13: GEN 37:24-28 and the selling are seen from the pit and the road; Reuben is away at the sale | GEN 37:29 says he returned to the pit afterwards |
| 2026-12-19 | Episode 13: both merchants' names in GEN 37:25-28 and 36 are kept as written, and added people of both names walk in the caravan | The text uses both names; the game does not explain it |
| 2026-12-19 | Episode 13: the dipping of the coat (GEN 37:31) is read and only seen far off | No blood is shown |
| 2026-12-19 | Episode 13: all the dreams use one quiet plain under a dark sky | Added scenery; the dreams' contents follow the verses |
| 2026-12-19 | Episode 13: "Flee" is the only choice in GEN 39:12; the garment is left on the floor. Potiphar's wife keeps her distance and is modestly dressed | Follows the text, for all ages |
| 2026-12-19 | Episode 13: a warm light on the ground marks where the LORD made the work prosper (GEN 39:3, 5) | Marked as added; God is not drawn |
| 2026-12-19 | Episode 13: the prison stands within the estate | GEN 40:3 puts the ward in the house of the captain of the guard |
| 2026-12-19 | Episode 13: the baker's end (GEN 40:22) is read only | All ages |
| 2026-12-19 | Episode 14: the player is an added young scribe in Pharaoh's hall, then in Joseph's service | One pair of eyes can stay with Joseph from Pharaoh's dreams to GEN 50 |
| 2026-12-19 | Episode 14: Jacob's camp, the inn and Beer-sheba are short watched scenes | The scribe was not there, but the story needs them |
| 2026-12-19 | Episode 14: the player leaves the room at GEN 45:1 and waits at the shut door; the verses that follow are then shown as a watched scene | "There stood no man with him" |
| 2026-12-19 | Episode 14: work is placed just before the verse that tells its end: seating before 43:33, the sack search before 44:12, the wagons before 45:24 | The player does what the verse then says was done |
| 2026-12-19 | Episode 14: the brothers' order by age follows GEN 29:32-30:24 and 35:18 | It decides the seating and the sack search |
| 2026-12-19 | Episode 14: the lean cattle and thin ears are not shown eating; the view fades and only they are left | Gentler for children; the verse is read whole |
| 2026-12-19 | Episode 14: God's words to Jacob (GEN 46:2-4) are only read, over the sleeping camp | God is not drawn |
| 2026-12-19 | Episode 14: the city has no name in the game, and neither has Pharaoh | The text names neither here |
| 2026-12-19 | Episode 14: the magicians have plain white robes and no tools of magic; the cup is only a silver cup | GEN 44:5, 15 are read as written, with no comment |
| 2026-12-19 | Episode 14: the fifth part (GEN 41:34) is a small puzzle: one sack in five | Teaches the verse by doing it |
| 2026-12-19 | Episode 14: added lines about Jacob's burial cite GEN 49:33 and 50:13, because the script goes from 47:12 to 50:15 | The player needs to know the years have passed |
| 2026-12-19 | Episode 14: story people stand on floors by a list of floors in each land | Their feet were sinking 13-19 cm into stone floors |
| 2026-12-19 | Episode 14: while a verse is open in first person, the story may still turn the view | The held view was cancelling every planned look |
| 2026-12-19 | Make everything work on Xbox, before episode 8 | J: "Could you make it o everything is compatible so I can pla it on xbox and if you have to pause what you're doing" |
| 2026-12-19 | TV layout: sizes follow the screen's height, small words are at least 16, and a 5% edge is kept clear | Roblox asks for TV-safe edges but gives no number; 5% is a common choice |
| 2026-12-19 | The chosen button is marked blue-green, not red | In the character maker red already marks what is picked |
| 2026-12-19 | The update for players holds Genesis 1-3 only, made by `tools/release.py` | J has not yet reviewed episodes 4-14 |
| 2026-12-19 | The update was put in J's open Studio place, not published | J asked to play it on Xbox, and a second Studio would not start here ("Studio is unable to connect"). The place held exactly commit 633c998, so it can be put back |
| 2026-12-19 | Episode 8: the raid is two parts, creeping near and bringing the captives out. Fighting and slipping past both finish it | The coordinator's brief and J's rule "faithful to the text, realistic but never gory"; GEN 14:15 gives the night and the divided bands, nothing more |
| 2026-12-19 | Episode 8: the servant carries a staff only, though the script lists a sling and a short blade | Guess. Keeps the fight bloodless for an all-ages game |
| 2026-12-19 | Episode 8: failing never ends the scene. Your own people pull you back, and after two failures the watchmen notice less | Guess. The text's ending is never in doubt |
| 2026-12-19 | Episode 8: the player picks Story, Gentle or Steady before the raid | Guess. So children can play it too |
| 2026-12-19 | Episode 8: the three men look alike, with covered heads, and only Abraham is shown on the hill in GEN 18:22-33 | Christians read GEN 18 differently; the game takes no side |
| 2026-12-19 | Episode 8: the meal has no timer, and the calf is led away out of sight | Guess. The script had a timer; hurry is told in words instead |
| 2026-12-19 | Episode 8: the star count and the new name are shown in messages, not on journal pages as the script says | Guess. Smaller first version |
| 2026-12-19 | Episode 8: looking back on the plain darkens the screen, shows GEN 19:17 and turns the view forward. Nothing is lost by it | Guess. The warning is the verse's own |
| 2026-12-19 | Episode 8: fire is seen only from Zoar, with nobody in it. The pillar is plain salt with no face | Guess. Restraint for all ages |
| 2026-12-19 | Episode 8: the cities far below Mamre are now scenery that is there in episodes 7 and 8 and gone afterwards | GEN 19:25 |
| 2026-12-19 | `tools/release.py` leaves the raid's scripts out of a release before episode 8 | Players get only what J has approved |
| 2026-12-19 | Episodes 16 and 17 are built before the crowd, the pillar of cloud and fire and the boundary | They do not need them; episode 18 does |
| 2026-12-19 | Episode 16: the player is a child until EXO 2:10 and grown at EXO 2:11. From episode 18 on the player will be a later child of the same family | The build list has one child who grows up through episodes 16-22. Moses was fourscore before Pharaoh (EXO 7:7), and this child watched him as a baby. Waiting for J to confirm |
| 2026-12-19 | Episode 16: the child is never named, never helps in the rescue and tells nobody | EXO 2:4 gives the watching to the sister alone |
| 2026-12-19 | Episode 16: warning three doors and keeping watch is added, and the soldiers only walk past | Guess. EXO 1:22 says what was commanded; no harm to a child is shown |
| 2026-12-19 | Episode 16: EXO 2:12 is read while the player works on the far side of the wall, and they find only stirred sand | "There was no man" |
| 2026-12-19 | Episode 16: the taskmasters shout and count; nobody is struck on screen | All ages |
| 2026-12-19 | Episode 16: Midian (EXO 2:16-22) is a watched scene | The brick-maker was not there |
| 2026-12-19 | Episode 16: Moses' mother and sister have no names in what the player reads | EXO 2 does not name them; EXO 6:20 and 15:20 do later |
| 2026-12-19 | Episode 16: the player's beard is left off while they are a child | It is their own made character, made young |
| 2026-12-19 | Episode 17: the player is an added young shepherd, then Moses from EXO 3:2 to 4:17, then the shepherd again | Moses was alone at the bush. A message says each time whose place the player is in |
| 2026-12-19 | Episode 17: as Moses the player says only his own words from the verses, with one answer to press | Named people speak only scripture |
| 2026-12-19 | Episode 17: only fire is drawn in the bush, and nobody in it. God's words come with a warm light at the edge of the screen | God is never drawn. EXO 3:2 names the angel of the LORD and EXO 3:4 God; the verses are shown as they are and not explained |
| 2026-12-19 | Episode 17: each sign is done only after the verse that commands it, and the next verse waits for it | EXO 4:3-7 |
| 2026-12-19 | Episode 17: the hand turns plain white, with no sores | EXO 4:6 "as snow"; all ages |
| 2026-12-19 | Episode 17: EXO 4:24-26 is left out | As in the approved script plan; the omission is listed in the tests |
| 2026-12-19 | Episode 17: Aaron's meeting and the elders (EXO 4:27-31) are watched scenes | The shepherd stayed in Midian |
| 2026-12-19 | Episode 17: rock pool, stray goats, loading the donkey and the kind of bush are added | Guesses that fit the desert; labelled as added |
| 2026-12-19 | People in a great crowd are made of a few plain shapes, drawn only on the player's own screen, and the last of them are left out if the game runs slowly | It must stay smooth on a phone and an Xbox |
| 2026-12-19 | The pillar is only cloud or fire, with no figure or face in it | God is never drawn; EXO 13:21 |
| 2026-12-19 | Boundaries are unseen walls on the player's screen, and the server checks them too and says why they cannot go on | EXO 10:23, EXO 19:12 |
| 2026-12-19 | Verses are kept in one script for each book | Roblox refuses a script of 200,000 characters or more |
| 2026-12-19 | Episode 18: the player is an added young brick-maker of the same family, born later | Moses was fourscore years old (EXO 7:7), so the child of episode 16 would be old by then |
| 2026-12-19 | Episode 18: Pharaoh's court is only watched, and a message says the player is not there | No Israelite child stood in the court |
| 2026-12-19 | Episode 18: the player never causes a plague. They live through each one and help | The signs are God's, by Moses and Aaron |
| 2026-12-19 | Episode 18: the beating of the officers is hidden by a ring of men and the father turning the player away | EXO 5:14; all ages, no violence shown |
| 2026-12-19 | Episode 18: water, frogs and lice also reach the family; from the flies on, the border stones divide | The text names the division first at EXO 8:22. It does not say whether the first three reached Goshen, so this is a guess for J to review |
| 2026-12-19 | Episode 18: the darkness is a solid black beyond the border stones | EXO 10:21-23: no one saw another, but Israel had light |
| 2026-12-19 | Episode 18: the lamb is chosen by the player; its death is told in one line and never shown | EXO 12:5-6; all ages |
| 2026-12-19 | Episode 18: at midnight the player is inside a shut house. There is silence, then a far cry | EXO 12:22, 12:29-30. The deaths are never shown |
| 2026-12-19 | Episode 18: EXO 6:14-30 and 12:43-51 are left out | As in the approved script plan; the omission is listed in the content |
| 2026-12-19 | Episode 18: added: the border stones, the message, the neighbour with cattle | Labelled as added in the game |
| 2026-12-19 | Episode 19: the player watches the sea open, and has no part in it | EXO 14:21: the LORD caused the sea to go back |
| 2026-12-19 | Episode 19: the angel of God is shown only as the pillar that moves | EXO 14:19 does not describe him |
| 2026-12-19 | Episode 19: no soldier is seen to drown. The chariots are out of sight before the waters return, and EXO 14:28 and 14:30 are read as text | All ages |
| 2026-12-19 | Episode 19: the way through the sea is 98 metres long, 15 wide, with walls 7 metres above the old shore, and bends | The text gives no size; a longer one would be slow to walk. Creative reconstruction |
| 2026-12-19 | Episode 19: rocks stand north and south of the camp by the sea | EXO 14:3, "the wilderness hath shut them in". Where it was is not known; no place is claimed |
| 2026-12-19 | Episode 19: clapping and the timbrel can't be failed; pressing on the beat only shines | Fair to every player |
| 2026-12-19 | Episode 19: added: the old man, the lambs, the fish, the shell, the search for a way out, the father's words | Labelled as added in the game |
| 2026-12-19 | Episode 19: Joseph's bones travel in a painted chest on an ox cart | EXO 13:19 and GEN 50:26; the cart and colours are added |
| 2026-12-19 | Episode 20: Moses' hands rise and fall by the clock, and nothing the player does changes them | EXO 17:11-12: Aaron and Hur stayed up his hands |
| 2026-12-19 | Episode 20: the battle cannot be lost. A beaten player is drawn back to their own people; beaten enemies get up and run. No blood, and no one is killed on screen | EXO 17:13 is read as text. All ages |
| 2026-12-19 | Episode 20: the battle lasts about two minutes. Its lines, its numbers and its place are added | The text says only "until the going down of the sun" |
| 2026-12-19 | Episode 20: the three men on the hill are drawn larger than life during the battle | So that the hands can be seen from the valley. They are their own size in the close view of EXO 17:12 |
| 2026-12-19 | Episode 20: the glory of the LORD is a light in the cloud, with no figure | EXO 16:10 |
| 2026-12-19 | Episode 20: Marah and Elim are one land; the camp in Sin, the rock and the battle are another | Less walking. The text tells of separate camping places; the plan is Creative reconstruction |
| 2026-12-19 | Episode 20: the kind of tree at Marah is not named | EXO 15:25 does not say |
| 2026-12-19 | Episode 20: the palms stand in seven groves of ten | EXO 15:27 gives the numbers, not how they stood |
| 2026-12-19 | Episode 20: the thirst bar only shows; nobody faints | Fair to every player |
| 2026-12-19 | Episode 20: the quails are taken up, and no killing is shown | All ages |
| 2026-12-19 | Episode 20: added: the family's words, the neighbours' pot, the cake, the water skins, and looking for manna on the seventh day, which the player may choose to do or not | Labelled as added in the game. EXO 16:20 and 16:27 tell of people who did so |
| 2026-12-19 | Episode 21: the ten commandments are not numbered, and it is not said which stood on which table | Christians divide them differently, and the verses do not tell |
| 2026-12-19 | Episode 21: God is shown only as cloud, fire, smoke and voice; in EXO 24:10 only the pavement and the sky are drawn | EXO 19:18, 20:21, 24:10 |
| 2026-12-19 | Episode 21: the elders on the mountain are seen by nobody in particular. The player never passes the bounds | EXO 19:12; 24:9-11 |
| 2026-12-19 | Episode 21: the offerings are only smoke, and the sprinkling of EXO 24:8 is Moses raising his hands | All ages |
| 2026-12-19 | Episode 21: one mountain in a plain, like no real one | Which mountain was Sinai is debated |
| 2026-12-19 | Episode 21: the lightning is one soft flash at a time, never a flicker | Safe for players whom flashing light can hurt |
| 2026-12-19 | Episode 21: "day 1 of 40" is a message at the end, not a counter in the journal | Simpler; episode 22 begins when the forty days are over (EXO 24:18) |
| 2026-12-19 | Episode 21: eighteen elders, with Moses and Aaron, stand for the seventy; Nadab and Abihu are not pointed out | Fewer figures keep the game quick |
| 2026-12-19 | Episode 21: added: the tent, the stream, the washing, the last four markers with red cloth, the lambs, the family's words | Labelled as added in the game. EXO 19:10-12 tells of the washing and the bounds |
| 2026-12-19 | Episode 22: the killing of EXO 32:26-28 is told only in the words, at the camp gate at sunset | All ages |
| 2026-12-19 | Episode 22: the player never gives gold for the calf and never bows to it. The father says honestly that the family's earrings went into it | EXO 32:3 says all the people; the father's words are added and labelled |
| 2026-12-19 | Episode 22: one tent stands for "the tabernacle of the congregation" outside the camp | EXO 33:7; what tent it was is debated |
| 2026-12-19 | Episode 22: when the LORD passes by (EXO 34:5-7) only light on the mountain is drawn | God is never drawn |
| 2026-12-19 | Episode 22: Moses' shining face is a soft light, and the vail covers it | EXO 34:29-35 |
| 2026-12-19 | Episode 22: the player counts coloured bands, one for each cubit; a wrong piece is kindly sent back. A cubit is drawn as 0.45 m | EXO 26:2, 26:16, 27:18. The bands are added so the measure can be seen; the length of the cubit is a common estimate |
| 2026-12-19 | Episode 22: nothing inside the tabernacle is shown once it is furnished. The ark, the table and the candlestick are seen only in the workshop and before they are carried in | Project rule: nothing inside the holy place |
| 2026-12-19 | Episode 22: the tabernacle has a flat roof, and the pattern of the gate, the ark and the garments is a careful guess | EXO 26-28 gives measures and colours, but not every shape. Scholars differ on the roof |
| 2026-12-19 | Episode 22: the offerings are only smoke, and the blood in LEV 16 stays in the words | All ages |
| 2026-12-19 | Episode 22: the goat is led out of sight and no more is shown | LEV 16:21-22. Christians differ on the meaning of the scapegoat, so the game does not explain it |
| 2026-12-19 | Episode 22: the altar and twelve pillars of episode 21 are not drawn in the calf scenes | Simpler; they would stand behind the crowd |
| 2026-12-19 | Episode 22: added: the family's gift of red skins, the benches, the measuring, the crier's words, helping to raise the boards and the court, making way for the goat | Labelled as added in the game. EXO 35:20-29, 36:6, 39:42-43 |
| 2026-12-21 | After the first tasks, after each part and on coming back, the game always offers the next step (window, corner goal, sign over the stone) | J was stuck on Xbox after the jar puzzle with nothing to do |
| 2026-12-21 | Second day goal: rise up through the clouds; complete once above them (labelled Gameplay addition; GEN 1:6-8 unchanged) | J's request, after the three openings did not count when flown through |
| 2026-12-21 | Genesis 1 "find" goals count within 1.5 times the old reach, and name the nearest unfound thing after 20 s | Same problem J hit with the cloud openings: one small hidden spot |
