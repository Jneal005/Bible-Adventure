"""Makes the file that updates the published game: the current code, with only the
episodes J has approved for players, and the place settings the live game has.

    python3 tools/release.py [last episode number, 3 unless given]

It writes BibleTheGame-update.rbxlx beside this folder's README (git-ignored) and
a folder of the same code, so the very same code can be tried in Studio first.
Nothing is published by this script; J does that in Studio."""
import re
import shutil
import sys
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
SRC, OUT, TREE = ROOT / "roblox/src", ROOT / "BibleTheGame-update.rbxlx", ROOT / "roblox/release"
LAST = int(sys.argv[1]) if len(sys.argv) > 1 else 3


def keep(number: str) -> bool:
    return int(number) <= LAST


def edit(path: Path, pattern: str, cut) -> None:
    text = path.read_text(encoding="utf-8")
    new = "\n".join(l for l in text.split("\n") if not ((m := re.search(pattern, l)) and cut(m)))
    path.write_text(new, encoding="utf-8", newline="\n")


def make_tree() -> None:
    if TREE.exists():
        shutil.rmtree(TREE)
    shutil.copytree(SRC, TREE)
    for folder in ("Episodes", "Stages"):
        for f in (TREE / "shared" / folder).glob("Ep*.luau"):
            if not keep(f.stem[2:]):
                f.unlink()
    edit(TREE / "shared/StoryRules.luau", r'require\("\./Episodes/Ep(\d+)"\)', lambda m: not keep(m[1]))
    edit(TREE / "shared/StoryStage.luau", r'require\("\./Stages/Ep(\d+)"\)', lambda m: not keep(m[1]))
    if LAST < 8:  # the night raid of GEN 14:15
        for name in ("client/Raid.client.luau", "server/Raid.server.luau"):
            (TREE / name).unlink()
    if LAST <= 3:  # the newer lands belong to later episodes, so they are not built
        p = TREE / "shared/Lands.luau"
        text = p.read_text(encoding="utf-8")
        assert text.count("\t\tif land.NAME then") == 1
        p.write_text(text.replace("\t\tif land.NAME then", "\t\tif false then -- left out of this release"), encoding="utf-8", newline="\n")
    else:
        sys.exit("Choose which lands to build before releasing more than Genesis 1-3.")
    # What must be true of anything players get.
    assert "Ground.ON = false" in (TREE / "shared/Action/PracticeGround.luau").read_text(encoding="utf-8")
    rules = (TREE / "shared/StoryRules.luau").read_text(encoding="utf-8")
    assert len(re.findall(r"Episodes/Ep\d+", rules)) == LAST
    for f in TREE.rglob("*.luau"):
        for n in re.findall(r"(?:Episodes|Stages)/Ep(\d+)", f.read_text(encoding="utf-8")):
            assert keep(n), f"{f} still needs episode {n}"


count = 0


def item(kind: str, name: str, props: str = "", kids: str = "") -> str:
    global count
    count += 1
    return f'<Item class="{kind}" referent="R{count}"><Properties><string name="Name">{escape(name)}</string>{props}</Properties>{kids}</Item>\n'


def scripts(folder: Path) -> str:
    out = ""
    for p in sorted(folder.iterdir()):
        if p.is_dir():
            out += item("Folder", p.name, "", scripts(p))
            continue
        name, kind = p.name[:-5], "ModuleScript"
        if name.endswith(".server"):
            name, kind = name[:-7], "Script"
        elif name.endswith(".client"):
            name, kind = name[:-7], "LocalScript"
        source = p.read_text(encoding="utf-8")
        assert "]]>" not in source
        out += item(kind, name, f'<ProtectedString name="Source"><![CDATA[{source}]]></ProtectedString>')
    return out


def colour(name: str, r: float, g: float, b: float) -> str:
    return f'<Color3 name="{name}"><R>{r}</R><G>{g}</G><B>{b}</B></Color3>'


def place() -> str:
    sky = {"SkyboxBk": 6444884337, "SkyboxDn": 6444884785, "SkyboxFt": 6444884337, "SkyboxLf": 6444884337, "SkyboxRt": 6444884337, "SkyboxUp": 6412503613, "MoonTextureId": 6444320592, "SunTextureId": 6196665106}
    sky_props = "".join(f'<Content name="{k}"><url>rbxassetid://{v}</url></Content>' for k, v in sky.items())
    # As read from the live game's place on 2026-12-19; the scripts set the rest.
    light = colour("Ambient", 70 / 255, 70 / 255, 70 / 255) + '<float name="EnvironmentDiffuseScale">1</float><float name="EnvironmentSpecularScale">1</float><bool name="GlobalShadows">true</bool><token name="LightingStyle">1</token><bool name="PrioritizeLightingQuality">true</bool>'
    ground = [("FirstEarth", "Slate", 800), ("DryGround", "Mud", 1344), ("Lawn", "LeafyGrass", 1284)]
    x = '<roblox version="4">\n'
    x += item("Workspace", "Workspace", '<bool name="StreamingEnabled">true</bool>')
    x += item("Lighting", "Lighting", light, item("Sky", "Sky", sky_props + '<int name="StarCount">3000</int><float name="SunAngularSize">11</float><float name="MoonAngularSize">11</float>'))
    x += item("ReplicatedStorage", "ReplicatedStorage", "", item("Folder", "Shared", "", scripts(TREE / "shared")))
    x += item("ServerScriptService", "ServerScriptService", "", item("Folder", "Server", "", scripts(TREE / "server")))
    x += item("StarterPlayer", "StarterPlayer", '<bool name="LoadCharacterAppearance">false</bool>', item("StarterPlayerScripts", "StarterPlayerScripts", "", item("Folder", "Client", "", scripts(TREE / "client"))))
    x += item("MaterialService", "MaterialService", "".join(f'<string name="{b}Name">{a}</string>' for a, b, _ in ground), "".join(item("MaterialVariant", a, f'<token name="BaseMaterial">{v}</token>') for a, _, v in ground))
    return x + "</roblox>\n"


if __name__ == "__main__":
    make_tree()
    text = place()
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print(f"Wrote {OUT.name}: {len(text) // 1024} KB, {count} things, episodes 1 to {LAST}, practice ground off.")
