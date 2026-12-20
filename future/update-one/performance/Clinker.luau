-- The neon core and server collision stay as authored. The rigid crust
-- has the identical 120 triangles and four vertex colors in one mesh.
local function prepareShell(rock)
    local ok,shell=pcall(function()
        return game:GetService("AssetService"):CreateMeshPartAsync(
            Content.fromUri(BASALT_URI),{CollisionFidelity=Enum.CollisionFidelity.Box})
    end)
    if not ok then return nil end
    shell.Name="BasaltShell"
    shell.Anchored=false
    shell.CanTouch=false
    shell.CanCollide=false
    shell.CanQuery=false
    shell.CastShadow=false
    shell.Color=Color3.new(1,1,1)
    shell.Material=Enum.Material.SmoothPlastic
    -- The imported pivot lies at the center of the bounds, not the core.
    shell.CFrame=rock.Core.CFrame*CFrame.new(BASALT_CENTER)
    local template=Instance.new("Model")
    template.Name="Clinker"
    local core=rock.Core:Clone()
    core.Parent=template
    template.PrimaryPart=core
    shell.Parent=template
    -- Move one anchored assembly. The weld is part of the template so
    -- Clone and ScaleTo keep the imported offset, including after reuse.
    local seam=Instance.new("WeldConstraint")
    seam.Name="CrustJoint"
    seam.Part0=core
    seam.Part1=shell
    seam.Parent=core
    return template
end
