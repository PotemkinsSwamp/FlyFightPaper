"""Local FlightTest measuring blocks. Coordinates match DeskLayout sheet 5."""
import math
from xml.etree import ElementTree as ET


def solids():
    # Name, center X / forward station, lower face, width / depth / height, finish.
    yield "A", -96, 167, 0, 52, 48, 40, "00937B"
    yield "B", 96, 167, 0, 52, 48, 40, "007F94"
    yield "C", 96, 72, 0, 52, 64, 46, "146FB0"
    yield "D", -40, 57, 44, 16, 16, 10, "FFC12C"
    for side, sign in (("L",-1),("R",1)):
        yield "E"+side, 56*sign, 73, 0, 6, 4, 24, "3350C4"
        yield "FX"+side, 74*sign, 125, 0, 20, 20, 32, "FF771C"
    # The runway sheet has a measured high point of 0.51 above the desktop.
    yield "F", 0, 132, .56, 72, 108, .04, "3081DB"
    yield "G", -49.5, 26, 1, 8, 24, 10, "9B45CD"
    yield "H", -53, 58, 2, 1, 16, 10, "018879"
    yield "I", 53, 58, 2, 1, 16, 10, "007992"


def kit(parent,add):
    template=add(parent,"Folder","DeskFitKit")
    def part(name,x,f,z,w,d,h,color,wedge=False):
        obj=add(template,"WedgePart" if wedge else "Part",name)
        props=obj.find("Properties")
        def prop(kind,key,val):
            ET.SubElement(props,kind,name=key).text=str(val)
        for key in ("Anchored","CanTouch","CanQuery","CanCollide","CastShadow"):
            prop("bool",key,"true" if key=="Anchored" else "false")
        prop("Color3uint8","Color3uint8",int("FF"+color,16))
        prop("token","Material",272)
        if not wedge:
            prop("token","shape",1)
        cf=ET.SubElement(props,"CoordinateFrame",name="CFrame")
        size=ET.SubElement(props,"Vector3",name="size")
        for key,value in zip("XYZ",(x,z+h/2,105-f)):
            ET.SubElement(cf,key).text=str(value)
        for key,value in zip("XYZ",(d,h,w) if wedge else (w,h,d)):
            ET.SubElement(size,key).text=str(value)
        # Upside down wedge, thick end to the left. Exactly follow the paper facets.
        rot=(0,0,-1,0,-1,0,-1,0,0) if wedge else (1,0,0,0,1,0,0,0,1)
        for k,v in enumerate(rot):
            ET.SubElement(cf,"R%d%d"%divmod(k,3)).text=str(v)
    for spec in solids():
        part(*spec)
    arch=[(-55*math.cos(i*math.pi/16),14+36*math.sin(i*math.pi/16)) for i in range(9)]
    for i,((a,za),(b,zb)) in enumerate(zip(arch,arch[1:])):
        l,r=max(a,-48),min(b,-32)
        if r<=l:
            continue
        rise=(zb-za)/(b-a)
        low,high=za+(l-a)*rise,za+(r-a)*rise
        assert 27<low<high<44
        part("Saddle"+str(i),(l+r)/2,57,high,r-l,16,44-high,"D5801B")
        part("Slope"+str(i),(l+r)/2,57,low,r-l,16,high-low,"D5801B",True)


def install(here,folder,client,source,named,module,patch,add):
    kit(folder,add)
    add(client,"ModuleScript","DeskFit",(here/"DeskFit.luau").read_text(encoding="utf8"))
    bootstrap=source(named(client,"Bootstrap","LocalScript"))
    anchor='Throw.start(function() return plane end, Camera.VIEW, require(script.Parent.Audio).play)'
    patch(bootstrap,anchor,anchor+'\nrequire(script.Parent.DeskFit)(Root,Throw,function() return plane end,action)')
    # Test keys override the throw for one attempt only. Ordinary LAUNCH still follows Settings.
    launch=module("LaunchThrow")
    patch(launch,"function Throw.launch(fire)",'''function Throw.launch(fire,forceThrow)
    local requireThrow=forceThrow==true
    if forceThrow==nil then forceThrow=Root:GetAttribute("LaunchThrow")~=false end''')
    patch(launch,'ready and body and Root:GetAttribute("LaunchThrow") ~= false and','ready and body and forceThrow and')
    patch(launch,'if not copy then fire(); return end','''if not copy then
        if requireThrow then return false end
        fire()
        return
    end''')
    patch(launch,'local sinceThrow = now - Moves.RELEASE_AT','''local sinceThrow = now - Moves.RELEASE_AT
        if sinceThrow >= 0 and not folder:GetAttribute("Released") then folder:SetAttribute("Released",true) end''')
    # Returning for another pass only exists on a private, solo, local Studio server.
    service=module("FlightService")
    anchor='if action=="launch" and p.model:GetAttribute("State")=="DESK"'
    patch(service,anchor,'''if action=="deskFitReturn" then
   if game.PlaceId==0 and game:GetService("RunService"):IsStudio()
      and #game:GetService("Players"):GetPlayers()==1 and self.active and not p.practice
      and p.model:GetAttribute("State")=="FLYING" and not p.serviceBusy then
    self:clearLandingQueue(p)
    self:replace(p)
   end
   return
  end
  '''+anchor)
