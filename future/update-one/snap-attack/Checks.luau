-- Run only on an isolated Studio client after the combined build is loaded.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local player=game.Players.LocalPlayer
    local fx=require(player.PlayerScripts:FindFirstChild("LegendaryTrailEffects",true))
    local f=Instance.new("Folder")
    f.Parent=workspace
    local ok,why=pcall(function()
        for i=1,5 do
            local s=fx.new("snap_attack",f,{},nil,0)
            local ran,err=pcall(function()
                if i==1 then return end -- dispose during initial async allocation
                local deadline=os.clock()+5
                repeat task.wait(.03) until (s.plume and #s.clockwork==10) or os.clock()>deadline
                assert(s.plume and #s.clockwork==10,"missing piece")
                for n=1,50 do
                    local at=CFrame.new(0,-730,0)*CFrame.Angles(0,.04*n,0)*CFrame.new(0,0,53)*CFrame.Angles(0,0,n*.049)
                    local eye=at*Vector3.new(0,9,if i==2 then 20 elseif i==3 then 220 elseif i==4 then 460 else 850)
                    fx.step(s,n/40,at,1,eye)
                    assert((s.curve[0].f.Position-at.Position).Magnitude<.01,"detached nozzle")
                end
                local seen=0
                for _,c in s.clockwork do
                    local part=c.p
                    assert(not (part.CanCollide or part.CanTouch or part.CanQuery))
                    if part.Transparency>.97 then continue end
                    seen+=1
                    local best=math.huge
                    for _,q in s.curve do
                        best=math.min(best,(q.f.Position-part.Position).Magnitude/(q.r+.2))
                    end
                    assert(best<1.3,"piece outside plume")
                end
                assert(seen>=3,"no hardware")
            end)
            fx.destroy(s)
            assert(ran,tostring(err))
            assert(#f:GetChildren()==0,"leaked effect")
        end
        task.wait(.35)
        assert(#f:GetChildren()==0,"late async attachment")
    end)
    f:Destroy()
    assert(ok,tostring(why))
    return "Snap Attack passed near and distant banking, hardware, cancellation and cleanup"
end
