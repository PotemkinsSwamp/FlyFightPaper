"""Fit one pair of eyes to the existing TrailCow, shared by both views."""
from collections import Counter

# The original cow was built on a 32-unit grid. Its head ends at
# x=13.5 and z=+/-5.5. Nest the white, pupil and catchlight at the
# two front corners, with distinct surface depths on both faces.
FACE = {
    "Eye patch": ((11.00,8.02,4.075), (5.16,5.08,3.07)),
    "Eye white": ((12.35,7.65,4.31), (2.66,2.91,2.76)),
    "Eye": ((12.60,7.62,4.62), (2.32,2.23,2.31)),
    "Catchlight": ((13.53,8.17,5.54), (.61,.60,.61)),
}


def fit_cow(cow):
    assert cow.findtext('Properties/string[@name="Name"]')=="TrailCow"
    found=Counter()
    for item in cow.findall('Item'):
        props=item.find("Properties")
        name=props.findtext('string[@name="Name"]')
        if name=="Front eye":
            cow.remove(item)
            found[name]+=1
            continue
        if name not in FACE:
            continue
        frame=props.find('CoordinateFrame[@name="CFrame"]')
        size=props.find('Vector3[@name="size"]')
        side=1 if float(frame.findtext('Z'))>0 else -1
        offset,dims=FACE[name]
        for i,axis in enumerate('XYZ'):
            frame.find(axis).text=str(offset[i]*(side if i==2 else 1)/32)
            size.find(axis).text=str(dims[i]/32)
        found[name]+=1
    assert found["Front eye"] in (0,2)
    assert all(found[k]==(1 if k=="Eye patch" else 2) for k in FACE)
    assert len(cow.findall('Item'))==37
