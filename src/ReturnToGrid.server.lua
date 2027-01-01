-- Keep the empty test grid walkable, including its far edges.
local Players = game:GetService("Players")
while task.wait(.5) do
    for _,player in ipairs(Players:GetPlayers()) do
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if root then
            local p = root.Position
            if p.Y < -8 or math.abs(p.X) > 379 or math.abs(p.Z) > 379 then
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                character:PivotTo(CFrame.new(0,5,0))
            end
        end
    end
end
