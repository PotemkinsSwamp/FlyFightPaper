-- Uses an independent WorldModel, camera and lifetime. No live plane flags,
-- world effects, sounds, camera shake or requests to the server on replay.
function Deaths.binder(view,world,model,camera,id,skin,kit)
    local props=newPool()
    props.preview=true
    props.camera=camera
    local renderer=factories[id] and factories[id](props)
    local classic=id=="classic"
    assert(renderer or classic,"Unknown fold preview")
    local subject=Instance.new("Model")
    subject.Name="BinderPilot"
    subject:SetAttribute("Skin",skin)
    subject:SetAttribute("LoadoutData",kit)
    subject.Parent=world
    local center,size=model:GetBoundingBox()
    local span=math.max(size.X,size.Z,12)
    local scene,run,armed,started,release,finished
    local function wipe()
        if renderer and run then renderer.finish(subject,run) end
        if scene then scene:Destroy() end
        remains[subject]=nil
        run,scene=nil,nil
    end
    if renderer then renderer.prepare(model) end
    local function replay()
        wipe()
        model.Parent=world
        started=os.clock()
        armed,finished=false,false
    end
    local function play()
        scene=Instance.new("Folder",world)
        scene.Name="FoldDemo"
        local parts=pieces(model,renderer and renderer.keep,scene)
        model.Parent=nil
        armed=true
        if renderer then
            run=renderer.start(subject,CFrame.identity,parts,scene,false)
        else
            run={cubes=paperCubes(model,parts,scene),bits={}}
            for _,p in parts do
                table.insert(run.bits,{p,p.CFrame,p.Size,p.Transparency})
            end
        end
    end
    local function classicStep(t)
        local k=math.clamp(t/CRUMPLE_SECONDS,0,1)
        local target=Vector3.new(0,3*math.sin(t*3)-3*t,0)
        for _,b in run.bits do
            b[1].CFrame=b[2]:Lerp(CFrame.new(target),k)
            b[1].Size=b[3]*(1-.92*k)
            b[1].Transparency=b[4]+(1-b[4])*k
        end
        for _,cube in run.cubes do
            cube.part.CFrame=CFrame.new(target)*CFrame.Angles(t*2,0,t*4)*cube.turn
            cube.part.Size=Vector3.one*math.max(.04,BALL_STUDS*k*.72)
            cube.part.Transparency=1-k
        end
    end
    local function step()
        local t=os.clock()-started-.48
        if t>=0 and not armed then play() end
        if armed and not finished then
            local stop=if id=="oof" then 1.85 elseif id=="soul_snare" then 2.66 elseif id=="crystallized" then 2.49 elseif id=="moofo" then 2.58 elseif id=="pixel_panic" then .955 elseif id=="blossom_break" then 1.13 elseif id=="dragonfire" then .895 elseif classic then 1.43 elseif id=="toybox_stuffing_burst" then 1.62 elseif id=="toybox_jack_in_the_box" then 2.44 else 2.46
            local time=math.min(t,stop)
            if (id=="oof" or id=="moofo" or id=="crystallized" or id=="soul_snare") and t>=stop then
                -- After the getaway or shatter, hold the most recognizable pose.
                wipe()
                model.Parent=world
                play()
                time=if id=="oof" then .89 elseif id=="soul_snare" then 1.36 elseif id=="crystallized" then 1.24 else 1.12
            end
            if classic then classicStep(time)
            elseif renderer.advance(subject,run,run.start+time) then replay() return end
            finished=t>=stop
        end
        local at,dist,tilt=center.Position,span*.84,-.6
        if armed then
            local a=math.clamp(t/.35,0,1)
            if id=="toybox_jack_in_the_box" then
                dist=span*.84*(1-a)+17.6*a
                tilt=-.34
                at=remains[subject] or Vector3.zero
            elseif id=="toybox_mint_condition" then
                dist=span*.84*(1-a)+13.3*a
                at=Vector3.zero
                tilt=0
            elseif id=="oof" then
                local poseTime=if finished then .89 else t
                at,dist,tilt=run.focus,9.6+math.clamp((poseTime-.36)*5.4,0,9),-.42
            elseif id=="soul_snare" then
                at,dist,tilt=run.focus,11.8,-.48
            elseif id=="crystallized" then
                local poseTime=if finished then 1.24 else t
                dist=span*.81-1.4*math.clamp(poseTime/.62,0,1)+15*math.clamp((poseTime-1.42)*4,0,1)
                at=run.focus
                tilt=-.63
            elseif id=="moofo" then
                dist=12.6
                at=run.focus
                tilt=-.18
            elseif id=="pixel_panic" then
                at=run.focus
                tilt=-.61
                dist=span*.73-2*math.clamp(t/.44,0,1)+11*math.clamp((t-.57)*4,0,1)
                -- A fast cube headed for the viewer can cross the edge
                -- of the photo. Fit all visible corners to the paper.
                if t>=.57 and not run.fit then
                    local frame=CFrame.new(at)*CFrame.Angles(tilt,0,0)
                    for _,p in run.parts do
                        if p.Transparency>=1 then continue end
                        local q=frame:PointToObjectSpace(p.Position)
                        local margin=.87*p.Size.X
                        local bound=math.max((math.abs(q.X)+margin)/1.24,math.abs(q.Y)+margin)
                        dist=math.max(dist,bound/.89+(q.Z+margin)*math.tan(math.rad(19.5)))
                    end
                    if finished then run.fit=dist end
                end
                dist=run.fit or dist
            elseif id=="blossom_break" then
                local zoom=math.clamp((t-.69)*4,0,1)
                dist=span*.72-3*math.clamp(t/.50,0,1)+11*zoom
                at=run.focus
                tilt=-.29
            elseif id=="dragonfire" then
                dist=span*.76+8*math.clamp((t-.46)*3,0,1)
                at=run.focus
                tilt=-.35
            elseif classic then
                at=Vector3.new(0,-math.min(4,t*2.4),0)
                dist=span*.84*(1-a)+10*a
            else
                at=run.focus
                dist=span*.76+11*math.clamp(t*1.6,0,1)
                tilt=-.28
            end
        end
        local aspect=view.AbsoluteSize.X/math.max(view.AbsoluteSize.Y,1)
        local yaw=if not armed then .48*math.clamp(-t*3,0,1) else 0
        camera.FieldOfView=39
        camera.CFrame=CFrame.new(at)*CFrame.Angles(0,yaw,0)*CFrame.Angles(tilt,0,0)
            *CFrame.new(0,0,dist/math.tan(math.rad(19.5))*math.max(1,1.24/math.max(.5,aspect)))
    end
    replay()
    return {
        step=step,replay=replay,
        destroy=function(removing)
            if release then return end
            release=true
            wipe()
            if renderer then renderer.release() end
            props.release()
            subject:Destroy()
            if removing then model:Destroy() else model.Parent=world end
        end
    }
end
