# Known issues and limits

| Issue | Impact | Plan |
| --- | --- | --- |
| Bundle is 7.3 MB (1.6 MB gzipped) because the whole Babylon.js library is imported | Slower first load | Switch to tree-shaken deep imports in Phase 8 (or sooner if load time hurts) |
| 3D inside the private Claude playtest page is unconfirmed | Link may show an error instead of the game | J to try it; fallback is a free static host |
| Placeholder art (simple shapes) | Not the final look | Phase 3 |
| The scroll and journal were tested through the game's own messages, not by pressing keys or looking. The journal's own page, with links and notes, has not been opened yet | May need visual changes | Check when the screen is available |
| Goals and the jar puzzle have not been replayed in full since the softer look | Their logic tests pass; the signs need Studio's window to be showing | Replay when the screen is available |
| Shorter steps in the long tunic, and the dust, were tested by measurement only, not seen on screen | Feet may seem to slide; the dust may need softening | Look at both when Studio's window can be shown |
| The softer look costs about 5 ms a frame on J's PC when the PC is fully busy (37 to 31 fps). Not yet measured on a quiet PC | May miss 60 fps | Measure again when the PC is quiet, before using the look everywhere |
| No gamepad or touch controls | Keyboard and mouse only | Postponed |
| Camera can clip into large trees' leaves | Minor visual | Revisit with real models in Phase 3 |
| The Garden of Eden was checked by measurement and by my own preview drawings, not seen in Roblox. Its water sound has not been listened to | May need visual or volume changes | Look and listen when the screen is available |
