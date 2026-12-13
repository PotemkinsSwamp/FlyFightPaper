-- The browser sheet and in-flight sprites share the same order and art.
return function(image,index,tier)
    local cell=index-1
    image.ImageRectOffset=Vector2.new(cell%4*256,math.floor(cell/4)*256)
    image.ImageRectSize=Vector2.new(256,256)
    image.Image="rbxasset://textures/firstfold_vault_paper/RaisedRank"..tier..".png"
end
