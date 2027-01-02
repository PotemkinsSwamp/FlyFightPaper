local xaxis=CFrame.Angles(0,-math.pi/2,0)
return {
    scale=2,
    units={Volcano=2,Desk=.9,Bell=1.06},
    spawn=Vector3.new(0,4.4,38),
    plaza={
        Shop={-19,23,142},Duels={18,22,-142},Hangar={-37,-3,90},Rewards={37,-3,-90},
        Training={-21,-30,38},Missions={21,-30,-38},Overlook={0,-104,0},Spawn={0,38,0}
    },
    stands={
        {-33,41,142,19,19},{-56,-3,90,16,18},{56,-3,-90,16,18},
        {33,-45,-38,17,18},{-33,-45,38,17,18},
    },
    courts=CFrame.new(33,0,41)*CFrame.Angles(0,math.rad(-142),0),
    Desk=CFrame.new(-1126,118.5,0)*xaxis,
    Bell=CFrame.new(0,.83,0),
    Volcano=CFrame.new(0,183.55,0)*xaxis,
}
