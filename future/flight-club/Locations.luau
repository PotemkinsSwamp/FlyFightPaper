local xaxis=CFrame.Angles(0,-math.pi/2,0)
return {
    scale=2,
    spawn=Vector3.new(0,4.4,18.5),
    -- Map coordinates stay unchanged. Turn the walk path to face the room.
    Desk=CFrame.new(-1120,115.1,0)*xaxis,
    Bell=CFrame.new(0,.83,0),
    Volcano=CFrame.new(92,183.55,0)*xaxis,
}
