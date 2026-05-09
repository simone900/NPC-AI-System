local tool = script.Parent
local player = game.Players.LocalPlayer
local mouse = player:GetMouse()

tool.Activated:Connect(function()
	local Remote = game.ReplicatedStorage:WaitForChild("DamageNPC")
	local target = mouse.Target
	if target and target:IsDescendantOf(workspace.NPC) then
		Remote:FireServer(target, 15)
	end
end)