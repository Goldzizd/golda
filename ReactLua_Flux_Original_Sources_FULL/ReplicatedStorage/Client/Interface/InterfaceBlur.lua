local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))

local useSpring = ReactRipple.useSpring

local function element(props)
	local size, spring = useSpring(0, {
		dampingRatio = 1,
		frequency = 0.5,
		restingVelocityLimit = 0.001,
		restingPositionLimit = 0.001,
	})

	React.useEffect(function()
		spring:setGoal(props.enabled and 20 or 0)
	end, { props.enabled })

	return ReactRoblox.createPortal(
		React.createElement("BlurEffect", {
			Name = "InterfaceBlur",
			Size = size,
			Enabled = true,
		}),
		Lighting
	)
end

local self = {
	root = nil,
	folder = nil,
}

function self.set(enabled)
	if not self.root then
		local folder = Instance.new("Folder")
		folder.Name = "BlurRoot"

		folder.Parent = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("ReactRoots")

		self.folder = folder
		self.root = ReactRoblox.createRoot(folder)
	end

	self.root:render(React.createElement(element, { enabled = enabled }))
end

return self