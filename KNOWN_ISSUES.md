# Known issues and limits

| Issue | Impact | Plan |
| --- | --- | --- |
| Bundle is 7.3 MB (1.6 MB gzipped) because the whole Babylon.js library is imported | Slower first load | Switch to tree-shaken deep imports in Phase 8 (or sooner if load time hurts) |
| 3D inside the private Claude playtest page is unconfirmed | Link may show an error instead of the game | J to try it; fallback is a free static host |
| Placeholder art (simple shapes) | Not the final look | Phase 3 |
| No gamepad or touch controls | Keyboard and mouse only | Postponed |
| Camera can clip into large trees' leaves | Minor visual | Revisit with real models in Phase 3 |
