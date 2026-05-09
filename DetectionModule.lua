local DetectionModule = {}
local NPCConfig = require(game.ReplicatedStorage.NPCConfig)

function DetectionModule.getDistance(npc, player)
	local npcPos = npc.HumanoidRootPart.Position
	local playerPos = player.Character.HumanoidRootPart.Position
	return (npcPos - playerPos).Magnitude
end

function DetectionModule.isInFieldOfView(npc, player)
	local npcRoot = npc.HumanoidRootPart
	local playerPos = player.Character.HumanoidRootPart.Position

	local directionToPlayer = (playerPos - npcRoot.Position).Unit
	local npcLookVector = npcRoot.CFrame.LookVector

	local dotProduct = npcLookVector:Dot(directionToPlayer)
	local angle = math.deg(math.acos(dotProduct))

	return angle <= NPCConfig.Settings.FieldOfView / 2
end

function DetectionModule.hasLineOfSight(npc, player)
	local npcPos = npc.HumanoidRootPart.Position
	local playerPos = player.Character.HumanoidRootPart.Position

	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = {npc}
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude

	local result = workspace:Raycast(npcPos, playerPos - npcPos, raycastParams)

	if result then
		return result.Instance:IsDescendantOf(player.Character)
	end

	return false
end

function DetectionModule.canSeePlayer(npc, player)
	if not player.Character then return false end
	if not player.Character:FindFirstChild("HumanoidRootPart") then return false end

	local distance = DetectionModule.getDistance(npc, player)
	if distance > NPCConfig.Settings.DetectionRange then return false end

	if not DetectionModule.isInFieldOfView(npc, player) then return false end

	if not DetectionModule.hasLineOfSight(npc, player) then return false end

	return true
end

return DetectionModule