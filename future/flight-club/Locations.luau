local xaxis=CFrame.Angles(0,-math.pi/2,0)
return {
    scale=2,
    spawn=Vector3.new(0,4.4,18.5),
    plaza={
        Shop={-22,20,134},Duels={21,20,-134},Hangar={-37,0,90},Rewards={37,0,-90},
        Training={-24,-26,43},Missions={24,-26,-43},Overlook={0,-104,0},Spawn={0,42,0}
    },
    -- Shop, hangar, rewards, missions, practice. Courts use their own floor rings.
    stands={
        {-38,36,134,19,19},{-55,0,90,16,18},{55,0,-90,16,18},
        {36,-39,-43,17,18},{-36,-39,43,17,18},
    },
    courts=CFrame.new(38,0,36)*CFrame.Angles(0,math.rad(-134),0),
    -- Map coordinates stay unchanged. Turn the walk path to face the room.
    Desk=CFrame.new(-1120,115.1,0)*xaxis,
    Bell=CFrame.new(0,.83,0),
    Volcano=CFrame.new(0,183.55,0)*xaxis,
}
