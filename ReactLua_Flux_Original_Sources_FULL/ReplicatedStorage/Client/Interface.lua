local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local self = {}
self.Signal = require(Packages:WaitForChild("Signal"))
self.InterfaceLoaded = self.Signal()
self.OnDeploy = self.Signal()
self.Loaded = false

self.InterfaceLoaded:Connect(function()
	self.Loaded = true
end)

return self