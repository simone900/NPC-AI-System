local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local NPCConfig = require(ReplicatedStorage.NPCConfig)
local StateMachine = require(ReplicatedStorage.StateMachine)
local DetectionModule = require(ReplicatedStorage.DetectionModule)
local PathfindingModule = require(ReplicatedStorage.PathfindingModule)
local CombatModule = require(ReplicatedStorage.CombatModule)

local npc = workspace:WaitForChild("NPC")
local waypointsFolder = workspace:WaitForChild("Waypoints")

local stateMachine = StateMachine.new("idle")
local isPatrolling = false

-- function to get the nearest player
local function getNearestPlayer()
	local nearest = nil
	local shortestDistance = math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
			local distance = DetectionModule.getDistance(npc, player)
			if distance < shortestDistance then
				shortestDistance = distance
				nearest = player
			end
		end
	end

	return nearest
end

-- For the states definition
stateMachine:addState("idle", {
	onEnter = function()
		print("NPC: idle")
		local humanoid = npc:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0
		end
	end,
	onUpdate = function()
		local player = getNearestPlayer()
		if player and DetectionModule.canSeePlayer(npc, player) then
			stateMachine:changeState("chase")
		else
			if not isPatrolling then
				stateMachine:changeState("patrol")
			end
		end
	end,
	onExit = function()
		print("NPC: lascia idle")
	end
})

stateMachine:addState("patrol", {
	onEnter = function()
		print("NPC: patrol")
		isPatrolling = true
		local humanoid = npc:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = NPCConfig.Settings.WalkSpeed
		end
		task.spawn(function()
			PathfindingModule.patrol(npc, waypointsFolder)
		end)
	end,
	onUpdate = function()
		local player = getNearestPlayer()
		if player and DetectionModule.canSeePlayer(npc, player) then
			isPatrolling = false
			stateMachine:changeState("chase")
		end
	end,
	onExit = function()
		print("NPC: lascia patrol")
		isPatrolling = false
	end
})

stateMachine:addState("chase", {
	onEnter = function()
		print("NPC: chase")
		local humanoid = npc:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = NPCConfig.Settings.RunSpeed
		end
	end,
	onUpdate = function()
		local player = getNearestPlayer()
		if not player then
			stateMachine:changeState("idle")
			return
		end

		if CombatModule.shouldFlee(npc) then
			stateMachine:changeState("flee")
			return
		end

		local distance = DetectionModule.getDistance(npc, player)

		if distance <= NPCConfig.Settings.AttackRange then
			stateMachine:changeState("attack")
		elseif distance > NPCConfig.Settings.DetectionRange then
			stateMachine:changeState("idle")
		else
			PathfindingModule.moveTo(npc, player.Character.HumanoidRootPart.Position)
		end
	end,
	onExit = function()
		print("NPC: lascia chase")
	end
})

stateMachine:addState("attack", {
	onEnter = function()
		print("NPC: attack")
		local humanoid = npc:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = 0
		end
	end,
	onUpdate = function()
		local player = getNearestPlayer()
		if not player then
			stateMachine:changeState("idle")
			return
		end

		if CombatModule.shouldFlee(npc) then
			stateMachine:changeState("flee")
			return
		end

		local distance = DetectionModule.getDistance(npc, player)
		if distance > NPCConfig.Settings.AttackRange then
			stateMachine:changeState("chase")
			return
		end

		CombatModule.attack(npc, player)
	end,
	onExit = function()
		print("NPC: lascia attack")
	end
})

stateMachine:addState("flee", {
	onEnter = function()
		print("NPC: flee")
		local humanoid = npc:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = NPCConfig.Settings.RunSpeed
		end
	end,
	onUpdate = function()
		local player = getNearestPlayer()
		if not player then
			stateMachine:changeState("idle")
			return
		end
		CombatModule.flee(npc, player)
	end,
	onExit = function()
		print("NPC: lascia flee")
	end
})

-- Loop 
stateMachine:changeState("idle")

RunService.Heartbeat:Connect(function()
	stateMachine:update()
end)