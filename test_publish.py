import json
import unittest
import xml.etree.ElementTree as ET
from email import policy
from email.parser import BytesParser
from publish import PLACE, upload

class TestUpload(unittest.TestCase):
    def test_xml(self):
        root = ET.parse(PLACE.with_suffix(".rbxlx")).getroot()
        self.assertEqual(root.tag, "roblox")
        self.assertTrue(PLACE.read_bytes().startswith(b"<roblox!\x89\xff\r\n\x1a\n"))
        self.assertTrue(root.findall(".//Item[@class='SpawnLocation']"))
        self.assertTrue(root.findall(".//Item[@class='Script']"))
        refs = [n.attrib["referent"] for n in root.iter("Item")]
        self.assertEqual(len(refs), len(set(refs)))
    def test_place(self):
        level=ET.parse(PLACE.with_suffix(".rbxlx"))
        names={p.text for p in level.findall(".//Item/Properties/string[@name='Name']")}
        self.assertNotIn("WhiteGrid", names)
        self.assertNotIn("Eclipse", names)
        self.assertEqual(len(level.findall(".//Item[@class='SpawnLocation']")),1)
        self.assertEqual(len(level.findall(".//Item[@class='RemoteEvent']")),1)
        self.assertIn("Channel", names)

    def test_campaign(self):
        level=ET.parse(PLACE.with_suffix(".rbxlx"))
        components=[
            ("ReplicatedFirst","LocalScript","Entrada","cosmos/Entrada.client.lua"),
            ("StarterPlayerScripts","LocalScript","Flight","cosmos/Flight.client.lua"),
            ("ServerScriptService","Script","Expedition","cosmos/Expedition.server.lua"),
            ("ServerScriptService","ModuleScript","Landmass","cosmos/Landmass.lua"),
        ]
        for name in "Art Atlas Stratosphere Ibis Cosmos Field HUD Navigator Helm Instruments Coast Cabin Globe Phenomena Land Music OrbitSim Quest Orbit Stardust".split():
            folder="src" if name in ("Orbit","Stardust") else "cosmos"
            components.append(("ReplicatedStorage","ModuleScript",name,f"{folder}/{name}.lua"))
        for service,kind,name,file in components:
            nodes=level.findall(f".//Item[@class='{service}']/Item[@class='{kind}']")
            matches=[item for item in nodes if item.findtext("./Properties/*[@name='Name']")==name]
            self.assertEqual(len(matches),1,f"{service}/{name}")
            source=matches[0].findtext("./Properties/*[@name='Source']") or ""
            expected=(PLACE.parent/file).read_text(encoding="utf-8")
            self.assertEqual(source.strip(),expected.strip(),file)
            self.assertNotIn("FARMAR AURA",source)
            if name=="Expedition":
                self.assertIn("if not isOwner(p.plr) then return end",source)
            if name=="Entrada":
                self.assertIn("RemoveDefaultLoadingScreen",source)

    def test_flight_controls(self):
        level=ET.parse(PLACE.with_suffix(".rbxlx"))
        scripts={item.findtext("./Properties/*[@name='Name']"):item.findtext("./Properties/*[@name='Source']") or ""
                 for item in level.findall(".//Item")}
        self.assertIn("UIS.InputChanged:Connect",scripts["Helm"])
        self.assertIn("view.cockpit",scripts["Cosmos"])
        self.assertIn("S.pilot",scripts["OrbitSim"])
        self.assertIn('op=="pilot"',scripts["Expedition"])
        self.assertIn("S.air(b,r)",scripts["OrbitSim"])
        self.assertIn('op=="fast" and p.real',scripts["Expedition"])
        self.assertIn("p.d.journey.elapsed",scripts["Expedition"])
        self.assertNotIn("if f.r>16",scripts["OrbitSim"])
        self.assertNotIn('"Pousar"',scripts["HUD"])
        self.assertIn("N.enter(f)",scripts["Expedition"])
        self.assertIn("N.descend(b,f,duration)",scripts["Expedition"])
        self.assertIn("f.inside=0",scripts["Expedition"])
        self.assertIn("S.signal(f)",scripts["OrbitSim"])

    def check_upload(self, mode):
        calls=[]
        def mock(key,path,method="GET",body=None,content_type=None):
            calls.append(path)
            self.assertEqual(key,"fake-key")
            if method=="PATCH":
                self.assertEqual(path,"assets/123")
                msg = BytesParser(policy=policy.default).parsebytes(("Content-Type: "+content_type+"\r\nMIME-Version: 1.0\r\n\r\n").encode()+body)
                fields = {p.get_param("name",header="content-disposition"):p.get_payload(decode=True) for p in msg.iter_parts()}
                self.assertEqual(json.loads(fields["request"]), {"assetId":123,"assetType":"Place","published":mode=="publish"})
                self.assertEqual(fields["fileContent"],PLACE.read_bytes())
                return {"path":"operations/mock123"}
            return {"done":True,"response":{"path":"assets/123","revisionId":"4","isPublished":mode=="publish"}}
        self.assertEqual(upload("123","fake-key",mode,send=mock,sleep=lambda _:None),"4")
        self.assertEqual(calls,["assets/123","operations/mock123"])
    def test_save(self): self.check_upload("save")
    def test_publish(self): self.check_upload("publish")
    def test_invalid_target(self):
        with self.assertRaises(ValueError):
            upload("abc","fake-key","save")
    def test_unconfirmed_upload(self):
        def mock(key,path,method="GET",body=None,content_type=None):
            if method=="PATCH": return {"path":"operations/mock123"}
            return {"done":True,"response":{"path":"assets/999","revisionId":"4","isPublished":False}}
        with self.assertRaises(RuntimeError):
            upload("123","fake-key","save",send=mock)
if __name__ == "__main__":
    unittest.main()
