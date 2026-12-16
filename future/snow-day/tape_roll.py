"""The published tape cylinder has real, individually colliding segments."""
import numpy as np

CENTER = (-638.6, 227.6, -225.9)


def fit_roll(arena,city,name):
    assert name(arena)=="Arena" and city in list(arena)
    assert not any(name(i)=="TapeRollContact" for i in arena.findall("Item"))
    for suffix,count in [("Core",24),("Tape",40)]:
        parts=[obj.find("Properties") for obj in city.findall("Item")
               if name(obj)=="tape-roll-tower/TapeRoll-"+suffix]
        assert len(parts)==count
        points=[]
        for p in parts:
            assert p.findtext('bool[@name="CanCollide"]')=='true'
            cf=np.array([float(v.text) for v in p.find('CoordinateFrame[@name="CFrame"]')])
            points.append(cf[:3])
            local=cf[3:].reshape(3,3).T @ (CENTER-cf[:3])
            half=np.array([float(v.text) for v in p.find('Vector3[@name="size"]')])/2
            assert np.linalg.norm(np.maximum(0,abs(local)-half))>22
        assert np.allclose(np.mean(points,axis=0),CENTER,atol=.02)


def center_pickup(patch):
    # Restrict the change to this local XML copy. The visible token and
    # the two overhead ice sites read the same opening from Gameplay.
    old="""[14] = JSONTypes.map({
                    ["at"] = JSONTypes.array({
                        [1] = -650,
                        [2] = 228,
                        [3] = -238,
                    }),
                    ["box"] = JSONTypes.array({
                        [1] = 36,
                        [2] = 40,
                        [3] = 106,"""
    new=old.replace('-650',str(CENTER[0])).replace('228',str(CENTER[1])).replace('-238',str(CENTER[2]))
    patch('Gameplay',(old,new.replace('106,','24.8,')))
