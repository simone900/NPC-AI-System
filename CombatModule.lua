local CombatModule = {}
local NPCConfig = require(game.ReplicatedStorage.NPCConfig)

local lastAttackTime = 0

function CombatModule.canAttack(npc, player)
	if not player.Character then return false end
	if not player.Character:FindFirstChild("HumanoidRootPart") then return false end

	local distance = (npc.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude

	if distance > NPCConfig.Settings.AttackRange then return false end

	local now = tick()
	if now - lastAttackTime < NPCConfig.Settings.AttackCooldown then return false end

	return true
end

function CombatModule.attack(npc, player)
	if not CombatModule.canAttack(npc, player) then return end

	lastAttackTime = tick()

	local humanoid = player.Character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid:TakeDamage(NPCConfig.Settings.AttackDamage)
	end
end

function CombatModule.shouldFlee(npc)
	local humanoid = npc:FindFirstChild("Humanoid")
	if not humanoid then return false end

	return humanoid.Health <= NPCConfig.Settings.FleeHealthThreshold
end

function CombatModule.flee(npc, player)
	local humanoid = npc:FindFirstChild("Humanoid")
	if not humanoid then return end

	local npcPos = npc.HumanoidRootPart.Position
	local playerPos = player.Character.HumanoidRootPart.Position

	local fleeDirection = (npcPos - playerPos).Unit
	local fleeTarget = npcPos + fleeDirection * 30

	humanoid.WalkSpeed = NPCConfig.Settings.WalkSpeed
	humanoid:MoveTo(fleeTarget)
end

return CombatModule