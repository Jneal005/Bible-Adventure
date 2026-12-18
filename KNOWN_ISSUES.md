# Known issues and limits

| Issue | Impact | Plan |
| --- | --- | --- |
| Bundle is 7.3 MB (1.6 MB gzipped) because the whole Babylon.js library is imported | Slower first load | Switch to tree-shaken deep imports in Phase 8 (or sooner if load time hurts) |
| 3D inside the private Claude playtest page is unconfirmed | Link may show an error instead of the game | J to try it; fallback is a free static host |
| Placeholder art (simple shapes) | Not the final look | Phase 3 |
| The player's clothing is fitted to a standard Roblox body | Avatars with unusual bodies may show small gaps | Test with other avatars before inviting players |
| A long step shows the leg in front of the long tunic | Looks like cloth wrapped on the leg; minor | Better cloth movement later in Phase 3 |
| The softer look costs about 5 ms a frame on J's PC when the PC is fully busy (37 to 31 fps). Not yet measured on a quiet PC | May miss 60 fps | Measure again when the PC is quiet, before using the look everywhere |
| No gamepad or touch controls | Keyboard and mouse only | Postponed |
| Camera can clip into large trees' leaves | Minor visual | Revisit with real models in Phase 3 |
