"""Generate original Roblox test map and serialize with Rojo."""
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
world["TestFloor"] = block([0,-1,0],[100,2,64],[35,42,61])
world["Spawn"] = block([-34,1,0],[8,1,8],[25,180,156],"SpawnLocation")
world["Spawn"]["$properties"].update({"Neutral":True,"Duration":0})
for n in range(6):
    world[f"Platform{n+1}"] = block([-22+n*7,.6+n*.25,0],[5.5,1,7],[86,112,194])
world["Finish"] = block([27,2.5,0],[11,1,11],[254,200,85])
world["TestBeacon"] = block([27,7,0],[2,8,2],[105,245,202],material="Neon")
world["TestBeacon"]["BeaconLight"] = {"$className":"PointLight","$properties":{"Brightness":2,"Range":16}}
(GEN / "ConnectionTest.server.lua").write_text('''print("ROBLOX-DEV: script carregado")
local beacon = workspace:WaitForChild("TestBeacon")
local light = beacon:WaitForChild("BeaconLight")
while true do
    light.Enabled = not light.Enabled
    task.wait(1)
end
''', encoding="utf-8")
project = {"name":"RobloxDev","tree":{"$className":"DataModel","Workspace":world,
    "ServerScriptService":{"$className":"ServerScriptService","ConnectionTest":{"$path":"ConnectionTest.server.lua"}},
    "Lighting":{"$className":"Lighting"},
    "ReplicatedStorage":{"$className":"ReplicatedStorage"}}}
project_path = GEN/"default.project.json"
project_path.write_text(json.dumps(project,indent=2),encoding="utf-8")
rojo = os.environ.get("ROJO_BIN",str(ROOT / ".tools" / "rojo"))
for ext in ("rbxlx","rbxl"):
    subprocess.run([rojo,"build",str(project_path),"-o",str(ROOT/f"test-place.{ext}")],check=True)
