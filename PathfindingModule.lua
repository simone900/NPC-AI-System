local PathfindingModule = {}
local PathfindingService = game:GetService("PathfindingService")
local NPCConfig = require(game.ReplicatedStorage.NPCConfig)

function PathfindingModule.moveTo(npc, target)
	local humanoid = npc:FindFirstChild("Humanoid")
	if not humanoid then return end

	local path = PathfindingService:CreatePath({
		AgentHeight = 5,
		AgentRadius = 2,
		AgentCanJump = true,
	})

	local success, err = pcall(function()
		path:ComputeAsync(npc.HumanoidRootPart.Position, target)
	end)

	if not success or path.Status ~= Enum.PathStatus.Success then
		humanoid:MoveTo(target)
		return
	end

	local waypoints = path:GetWaypoints()

	for _, waypoint in ipairs(waypoints) do
		if waypoint.Action == Enum.PathWaypointAction.Jump then
			humanoid.Jump = true
		end
		humanoid:MoveTo(waypoint.Position)
		humanoid.MoveToFinished:Wait()
	end
end

function PathfindingModule.patrol(npc, waypointsFolder)
	local humanoid = npc:FindFirstChild("Humanoid")
	if not humanoid then return end

	local waypoints = waypointsFolder:GetChildren()
	if #waypoints == 0 then return end

	local index = 1

	while true do
		local target = waypoints[index].Position
		PathfindingModule.moveTo(npc, target)
		task.wait(NPCConfig.Settings.PatrolWaitTime)
		index = index + 1
		if index > #waypoints then
			index = 1
		end
	end
end

return PathfindingModule