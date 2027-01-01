"""Assemble only LIMIAR. The original test and assets stay in src and on arquivo/farmar-aura-r6."""
import json, os, subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parent
GEN=ROOT/".generated"
GEN.mkdir(exist_ok=True)
def cls(name,**children):
    return {"$className":name,**children}
def code(path):
    return {"$path":"../cosmos/"+path+".lua"}
def point(x,y,z):
    return [x,y,z,1,0,0,0,1,0,0,0,1]
def obj(name,**props):
    return {"$className":name,"$properties":props}
world=cls("Workspace",Spawn=obj("SpawnLocation",Anchored=True,Neutral=True,Duration=0,
    Transparency=1,CanCollide=False,Size=[4,1,4],CFrame=point(0,94,0)),
    Rescue=obj("Part",Anchored=True,Transparency=1,CanCollide=True,Size=[2000,2,2000],CFrame=point(0,1,0)))
world["$properties"]={"Gravity":70,"StreamingEnabled":True,"StreamingMinRadius":192,"StreamingTargetRadius":640}
shared=cls("ReplicatedStorage",Channel=cls("RemoteEvent"),
    Orbit={"$path":"../src/Orbit.lua"},Stardust={"$path":"../src/Stardust.lua"},**{n:code(n) for n in
    ["Atlas","Stratosphere","Ibis","Quest","OrbitSim","Land","Art","Cosmos","HUD","Navigator","Helm","Instruments","Coast","Cabin","Globe","Phenomena","Music","Field"]})
project={"name":"Limiar","tree":cls("DataModel",Workspace=world,ReplicatedFirst=cls("ReplicatedFirst",Entrada=code("Entrada.client")),
    Lighting=obj("Lighting",Brightness=2,TimeOfDay="15:00:00",GlobalShadows=True),
    ReplicatedStorage=shared,
    ServerScriptService=cls("ServerScriptService",Expedition=code("Expedition.server"),Landmass=code("Landmass")),
    StarterPlayer=cls("StarterPlayer",StarterPlayerScripts=cls("StarterPlayerScripts",Flight=code("Flight.client"))))}
project_path=GEN/"default.project.json"
project_path.write_text(json.dumps(project,indent=2),encoding="utf-8")
rojo=os.environ.get("ROJO_BIN",str(ROOT/".tools"/"rojo"))
for ext in ("rbxlx","rbxl"):
    subprocess.run([rojo,"build",str(project_path),"-o",str(ROOT/f"test-place.{ext}")],check=True)
