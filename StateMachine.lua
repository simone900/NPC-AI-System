local StateMachine = {}
StateMachine.__index = StateMachine

function StateMachine.new(initialState)
	local self = setmetatable({}, StateMachine)
	self.CurrentState = initialState
	self.States = {}
	return self
end

function StateMachine:addState(stateName, callbacks)
	self.States[stateName] = callbacks
end

function StateMachine:changeState(newState)
	if self.CurrentState == newState then return end

	-- Exit the current state
	if self.States[self.CurrentState] and self.States[self.CurrentState].onExit then
		self.States[self.CurrentState].onExit()
	end

	self.CurrentState = newState

	-- Enter in the new state
	if self.States[newState] and self.States[newState].onEnter then
		self.States[newState].onEnter()
	end
end

function StateMachine:update()
	if self.States[self.CurrentState] and self.States[self.CurrentState].onUpdate then
		self.States[self.CurrentState].onUpdate()
	end
end

function StateMachine:getState()
	return self.CurrentState
end

return StateMachine