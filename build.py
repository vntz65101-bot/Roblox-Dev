"""Generate an original, small Roblox place for verifying the upload pipeline."""
import xml.etree.ElementTree as ET
from itertools import count
from pathlib import Path

ROOT = ET.Element("roblox", version="4")
ET.SubElement(ROOT, "External").text = "null"
ET.SubElement(ROOT, "External").text = "nil"
IDS = count(1)

def item(parent, class_name, name):
    node = ET.SubElement(parent, "Item", {"class": class_name, "referent": f"RBX{next(IDS):08x}"})
    props = ET.SubElement(node, "Properties")
    prop(props, "string", "Name", name)
    return node, props

def prop(parent, tag, name, value):
    node = ET.SubElement(parent, tag, name=name)
    node.text = str(value)
    return node

def vec(parent, name, xyz):
    node = ET.SubElement(parent, "Vector3", name=name)
    for key, value in zip("XYZ", xyz):
        ET.SubElement(node, key).text = str(value)

def frame(parent, xyz):
    node = ET.SubElement(parent, "CoordinateFrame", name="CFrame")
    for key, value in zip("XYZ", xyz):
        ET.SubElement(node, key).text = str(value)
    for i in range(3):
        for j in range(3):
            ET.SubElement(node, f"R{i}{j}").text = str(int(i == j))

def block(parent, name, xyz, size, rgb, class_name="Part", material=256):
    node, props = item(parent, class_name, name)
    prop(props, "bool", "Anchored", "true")
    prop(props, "bool", "CanCollide", "true")
    prop(props, "Color3uint8", "Color3uint8", 0xff000000 | (rgb[0] << 16) | (rgb[1] << 8) | rgb[2])
    prop(props, "token", "Material", material)
    prop(props, "token", "TopSurface", 0)
    prop(props, "token", "BottomSurface", 0)
    frame(props, xyz)
    vec(props, "size", size)
    return node, props

world, _ = item(ROOT, "Workspace", "Workspace")
block(world, "TestFloor", (0,-1,0), (100,2,64), (35,42,61))
_, sp = block(world, "Spawn", (-34,1,0), (8,1,8), (25,180,156), "SpawnLocation")
prop(sp, "bool", "Neutral", "true")
prop(sp, "float", "Duration", "0")
for n in range(6):
    block(world, f"Platform{n+1}", (-22+n*7, 0.6+n*0.25, 0), (5.5,1,7), (86,112,194))
block(world, "Finish", (27,2.5,0), (11,1,11), (254,200,85))
marker,_ = block(world, "TestBeacon", (27,7,0), (2,8,2), (105,245,202), material=288)
light, lp = item(marker,"PointLight","BeaconLight")
prop(lp,"float","Brightness",2)
prop(lp,"float","Range",16)
server, _ = item(ROOT,"ServerScriptService","ServerScriptService")
script, props = item(server,"Script","ConnectionTest")
prop(props,"bool","Disabled","false")
prop(props,"ProtectedString","Source",'''print("ROBLOX-DEV: script carregado")
local beacon = workspace:WaitForChild("TestBeacon")
local light = beacon:WaitForChild("BeaconLight")
while true do
    light.Enabled = not light.Enabled
    task.wait(1)
end''')
item(ROOT,"Lighting","Lighting")
item(ROOT,"ReplicatedStorage","ReplicatedStorage")
ET.indent(ROOT, space="  ")
destination = Path(__file__).parent / "test-place.rbxlx"
ET.ElementTree(ROOT).write(destination, encoding="utf-8", xml_declaration=True)
print(f"Gerado: {destination.name}")
