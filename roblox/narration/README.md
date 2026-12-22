# Human narration clips (LibriVox, public domain in the USA)

Status 2026-12-22: ready to upload. Not in the game yet. Nobody has listened to every clip; they were checked by speech recognition.

## What is here
- `michael-armenta-GEN-v2-1..3.ogg`: every verse of Genesis 1-3 used by the game (80 verses, 3 files).
- `joy-chan-*.ogg`: the verses the game uses from Joshua, Judges, 1-2 Samuel, 1-2 Kings and 1 Chronicles (1,229 verses, 36 files).
- `susan-denney-LUK-1..2.ogg`: the game's verses from Luke 1, 2, 5 and 10 (90 verses, 2 files).
- `clips.json`: for each reader, `verses["GEN 1:1"] = [file, startSeconds, endSeconds]`.
- Every file is under 6.6 minutes and 20 MB (Roblox's limits: 7 minutes, 20 MB).
- `tools/`: the scripts used to find the verses and cut the files (working scripts, paths need changing).

## Plan for the build
1. Upload the files (Creator Dashboard or Open Cloud) and allow the experience to use them. Map file name to asset id.
2. Add readers to the Narration menu: Joy Chan, Susan Denney, Michael Armenta, and the existing British woman (Roblox voice). Keep On/Off and speed.
3. For a scripture beat, play its verses in order from `clips.json`, using PlaybackRegion on Sound or AudioPlayer. The window needs to pass the beat's refs to `Narrate.say`, which now gets only the text and the citation.
4. If the chosen reader lacks ANY verse of a passage, use Michael Armenta for the whole passage, so the voice doesn't change midway. If he has no clip yet either, use the built-in voice.
5. Words we added to the game are not in any recording: built-in voice or silence. J has not chosen.
6. PlaybackSpeed also changes pitch, so test the speed setting on recordings.

## Known gaps
- Joy Chan's recording skips Judges 13:12-14, so that passage needs the fallback reader.
- Joy Chan has no Genesis. Susan Denney has only Luke 1-10 (and James, which the game doesn't use); Luke 15, 23 and 24 need the fallback reader.
- v2 of the Genesis files (2026-12-22) replaces the first set, where Genesis 2:1 and 3:1 began with the reader saying "Chapter two" and "Chapter three". Take the new times from clips.json.
- Michael Armenta reads the whole Bible, but only Genesis 1-3 is cut so far. All of the game's passages would be roughly 160 files (estimate).
- Rights outside the USA are not checked; the UK has special rules for the KJV.

## Licence register entry
Michael Armenta: https://archive.org/details/bible_kjv_complete_2001_librivox (Public Domain Mark 1.0).
Joy Chan: archive.org items bible_kjv_joshua_jc_librivox, bible_judges_kjv_jc_librivox, bible_1samuel_kjv_0903_librivox, bible_2samuel_kjv_jc_librivox, bible_kjv_11_1king_0909_librivox, bible_kjv_2kings_jc_librivox (public domain), 1chronicles_jc_librivox (CC0).
Susan Denney: https://archive.org/details/bible_kjv_nt_03_luke_0812_librivox (public domain).
