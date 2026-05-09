local Remote = Instance.new("RemoteEvent")
Remote.Name = "DamageNPC"
Remote.Parent = game.ReplicatedStorage

Remote.OnServerEvent:Connect(function(player, target, damage)
	local npc = workspace:FindFirstChild("NPC")
	if not npc then return end

	local humanoid = npc:FindFirstChild("Humanoid")
	if humanoid then
		humanoid:TakeDamage(damage)
		print("NPC colpito! Vita rimasta: " .. humanoid.Health)
	end
end)