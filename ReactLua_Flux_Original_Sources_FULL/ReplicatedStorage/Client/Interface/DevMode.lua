local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ServerStats = require("@game/ReplicatedStorage/Client/Interface/Server")

local self = {}

local function Thingy(props)
	return React.createElement("Frame", {
		Name = props.Name,
		LayoutOrder = props.Order,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 1,
		Position = UDim2.new(-8.15e-08, 0, 0.35, 0),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(0.418, 0, 0.165, 0),
	}, {
		React.createElement("TextLabel", {
			Name = "Text",
			FontFace = Font.new("rbxassetid://12187361378", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			BackgroundColor3 = Color3.new(1, 1, 1),
			TextColor3 = props.Color,
			Text = props.Text or "",
			BorderSizePixel = 0,
			TextScaled = true,
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextWrapped = true,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0.589, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			TextSize = 14,
			Size = UDim2.new(0.813, 0, 0.527, 0),
		}),

		React.createElement("ImageLabel", {
			Name = "Icon",
			ScaleType = Enum.ScaleType.Fit,
			BackgroundColor3 = Color3.new(1, 1, 1),
			AnchorPoint = Vector2.new(0, 0.5),
			Image = props.Img,
			BackgroundTransparency = 1,
			Position = UDim2.new(-1.13e-08, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(0.13, 0, 0.548, 0),
			ImageColor3 = props.Color,
		}),
	})
end

local function DevMode()
	local fps, setFps = React.useState(0)
	local ping, setPing = React.useState(0)
	local uptimeStr, setUptimeStr = React.useState("00:00:00")
	local region, setRegion = React.useState("Unknown")
	local serverVersion, setServerVersion = React.useState("v1.0.0")

	React.useEffect(function()
		setRegion(ServerStats:get("Region"))
		setServerVersion("Server Version: " .. ServerStats:get("ServerVersion"))
	end, {})

	React.useEffect(function()
		local t = {}

		local connection = RunService.RenderStepped:Connect(function()
			local now = os.clock()

			table.insert(t, now)
			while #t > 0 and t[1] < now - 1 do
				table.remove(t, 1)
			end
			setFps(#t)

			local currentPing = math.round(Players.LocalPlayer:GetNetworkPing() * 1000)
			setPing(currentPing)

			local upTime = math.floor(ServerStats:get("ServerUptime"))
			local v1 = math.floor(upTime / 3600)
			local v2 = math.floor(upTime / 60) - v1 * 60
			local v3 = upTime - v1 * 3600 - v2 * 60
			setUptimeStr(string.format("%02d:%02d:%02d", v1, v2, v3))
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	return React.createElement("Frame", {
		Name = "DevMode",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 0, -0.005, 0),
		BorderColor3 = Color3.new(),
		ZIndex = 2,
		BorderSizePixel = 0,
		Size = UDim2.new(0.255, 0, 0.268, 0),
	}, {
		React.createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectRatio = 1.26,
		}),

		FPS = Thingy({
			Img = "rbxassetid://104340352139654", 
			Color = Color3.new(1, 1, 1), 
			Name = "FPS", 
			Order = 5,
			Text = "FPS: " .. fps
		}),
		AntiCheat = Thingy({
			Img = "rbxassetid://112890610152860", 
			Color = Color3.new(1, 0, 0.0156863), 
			Name = "AntiCheat", 
			Order = 6,
			Text = "Active"
		}),
		Ping = Thingy({
			Img = "rbxassetid://89797136405077", 
			Color = Color3.new(1,1,1), 
			Name = "Ping", 
			Order = 2,
			Text = "Ping: " .. ping
		}),
		Region = Thingy({
			Img = "rbxassetid://75255478014681", 
			Color = Color3.new(1,1,1), 
			Name = "Region", 
			Order = 1,
			Text = region
		}),
		ServerUptime = Thingy({
			Img = "rbxassetid://99133900972797", 
			Color = Color3.new(1,1,1), 
			Name = "ServerUptime", 
			Order = 3,
			Text = "Server Uptime: " .. uptimeStr
		}),
		ServerVersion = Thingy({
			Img = "rbxassetid://123051417894368", 
			Color = Color3.new(1,1,1), 
			Name = "ServerVersion", 
			Order = 4,
			Text = serverVersion
		}),

		React.createElement("UIPadding", {
			Name = "UIPadding",
			PaddingTop = UDim.new(0.3, 0),
			PaddingLeft = UDim.new(0.05, 0),
		}),

		React.createElement("UIListLayout", {
			Name = "UIListLayout",
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(-0.03, 0),
		}),

		React.createElement("UISizeConstraint", {
			Name = "UISizeConstraint",
			MinSize = Vector2.new(270, 170),
		}),
	})
end

self.dev = {
	root = nil,
	screenGui = nil,
}

local function mountUII()
	if self.dev.root then
		return
	end
	
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ReactDevMode"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 500
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	self.dev.root = ReactRoblox.createRoot(screenGui)
	self.dev.screenGui = screenGui
end

local function render()
	if not self.dev.root then
		return
	end

	self.dev.root:render(ReactRoblox.createPortal(
		React.createElement(DevMode, {}),
		self.dev.screenGui
		))
end

function self.show()
	mountUII()
	render()
end

function self.hide()
	if not self.dev.root then
		return
	end
	
	render()

	if self.dev.root then
		self.dev.root:unmount()
		self.dev.root = nil
	end
	
	if self.dev.screenGui then
		self.dev.screenGui:Destroy()
		self.dev.screenGui = nil
	end
end

return self