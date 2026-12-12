"""Place the four approved science fair exhibits on their original benches."""
from room import TOP
from layout import RISE
from north import Project
from observatory import observatory
from greenhouse import garden
from waterworks import waterworks
from radio import radio
from math import pi

SITES=[(-935,-455,'Sky observatory',observatory),(935,-455,'Seed library',garden),
       (-935,452,'Waterworks',waterworks),(935,452,'Radio club',radio)]

def projects(m):
    with m.raised(RISE):
        for x,z,name,make in SITES:
            m.group(name+' bench')
            # Span the clear return pipe, leaving the elbow open at floor level.
            m.part('Worktop',(x,103,z),(280,10,206),TOP)
            for s in [-1,1]:
                m.part('Apron',(x,89,z+91*s),(268,18,9),'DA9958')
                m.part('Steel rail',(x+s*124,90,z),(12,16,182),'20365B')
                for t in [-1,1]:
                    a,b=x+s*124,z+t*88
                    m.part('Steel leg',(a,12,b),(15,150,15),'B4C7C5')
                    m.part('Rubber foot',(a,-65,b),(18,6,18),'20365B')
            before=m.count
            make(Project(m,name,x,z,100,0 if z<0 else pi))
            print(name,m.count-before,'parts')
