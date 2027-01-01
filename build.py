"""Generate the white test grid and bundle the client-only cinematic with Rojo."""
import json
import os
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
GEN = ROOT / ".generated"
GEN.mkdir(exist_ok=True)

def block(xyz, size, rgb, name="Part", material="Plastic"):
    return {"$className":name, "$properties":{
        "Anchored":True, "CanCollide":True,
        "Color":[x/255 for x in rgb], "Material":material,
        "CFrame":[*xyz, 1,0,0,0,1,0,0,0,1], "Size":size
    }}
world = {"$className":"Workspace"}
world["Base"] = block([0,-1.02,0],[768,2,768],[176,181,193],"Part","SmoothPlastic")
world["Spawn"] = block([0,.08,0],[8,.16,8],[255,255,255],"SpawnLocation")
world["Spawn"]["$properties"].update({"Neutral":True,"Duration":0,"Transparency":1,"CanCollide":False})
# No decals, no dependencies. One collider, with thin cosmetic tiles over it.
grid = {"$className":"Model"}
for x in range(-13,14):
    for z in range(-13,14):
        shade = 233 if (x+z)%2 else 244
        tile = block([x*8,-.05,z*8],[7.947,.1,7.947],[shade,shade+1,shade+3],"Part","SmoothPlastic")
        tile["$properties"].update({"CanCollide":False,"CanTouch":False,"CastShadow":False})
        grid[f"Tile{x+13}_{z+13}"] = tile
world["WhiteGrid"] = grid
for i,(x,z,w,d) in enumerate(((0,246,768,276),(0,-246,768,276),(246,0,276,216),(-246,0,276,216))):
    rim = block([x,-.05,z],[w,.1,d],[239,240,242],"Part","SmoothPlastic")
    rim["$properties"].update({"CanCollide":False,"CanTouch":False,"CastShadow":False})
    world[f"Horizon{i}"] = rim
project = {"name":"RobloxDev","tree":{"$className":"DataModel","Workspace":world,
    "ServerScriptService":{"$className":"ServerScriptService","ReturnToGrid":{"$path":"../src/ReturnToGrid.server.lua"}},
    "Lighting":{"$className":"Lighting"},
    "ReplicatedStorage":{
        "$className":"ReplicatedStorage",
        "Aura":{"$path":"../src/Aura.lua"},
        "Orbit":{"$path":"../src/Orbit.lua"},
        "Glass":{"$path":"../src/Glass.lua"},
        "Stardust":{"$path":"../src/Stardust.lua"},
        "Theatre":{"$path":"../src/Theatre.lua"}
    },
    "StarterPlayer":{
        "$className":"StarterPlayer",
        "StarterPlayerScripts":{
            "$className":"StarterPlayerScripts",
            "Eclipse":{"$path":"../src/Eclipse.client.lua"}
        }
    }
}}
project_path = GEN/"default.project.json"
project_path.write_text(json.dumps(project,indent=2),encoding="utf-8")
rojo = os.environ.get("ROJO_BIN",str(ROOT / ".tools" / "rojo"))
for ext in ("rbxlx","rbxl"):
    subprocess.run([rojo,"build",str(project_path),"-o",str(ROOT/f"test-place.{ext}")],check=True)
