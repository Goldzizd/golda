local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ServerStats = ReplicatedStorage:WaitForChild("Replicated"):WaitForChild("ServerStats")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local Signal = require(Packages:WaitForChild("Signal"))

local self = {}

self.stateChanged = Signal()
self.stateAdded = Signal()
self.stateDeleted = Signal()

local currentStates = {}

function self:isEnabled(state)
	if ServerStats:GetAttribute(state) then
		return ServerStats:GetAttribute(state) == true
	end
	
	return nil
end

function self:get(state)
	return ServerStats:GetAttribute(state)
end

function self.init()
	for attribute, value in pairs(ServerStats:GetAttributes()) do
		currentStates[attribute] = true
	end

	ServerStats.AttributeChanged:Connect(function(attribute)
		local value = ServerStats:GetAttribute(attribute)

		if value == nil then
			if currentStates[attribute] then
				currentStates[attribute] = nil
				self.stateDeleted:Fire(attribute)
			end
		else
			if not currentStates[attribute] then
				currentStates[attribute] = true
				self.stateAdded:Fire(attribute, value)
			else
				self.stateChanged:Fire(attribute, value)
			end
		end
	end)
end

return self