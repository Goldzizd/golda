local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ContentProvider = game:GetService("ContentProvider")

local Assets = ReplicatedStorage:WaitForChild("Assets")
local Packages = ReplicatedStorage:WaitForChild("Packages")
local PlayersReplicated = ReplicatedStorage:WaitForChild("Replicated"):WaitForChild("PlayersReplicated")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))
local DataStore = require(Packages:WaitForChild("PlayerStateClient"))
local Clock = require(script.Parent:WaitForChild("Clock"))

local useSpring = ReactRipple.useSpring

local servicesToLoad = {ReplicatedStorage, workspace}

local self = {}

local springyTrans = {
	dampingRatio = 0.6,
	frequency = 1,
}

local closeSpring = {
	dampingRatio = 1,
	frequency = 1.5,
}

local function Versionn(props)
	local offset, offsetSpring = useSpring(-0.06, {
		dampingRatio = 1,
		frequency = 0.8,
	})
	local groupTrans, groupTransSpring = useSpring(1, {
		dampingRatio = 1,
		frequency = 0.8,
	})

	React.useEffect(function()
		local activeSpring = props.isFading and springyTrans or closeSpring
		offsetSpring:configure(activeSpring)
		groupTransSpring:configure(activeSpring)
		offsetSpring:setGoal(props.isFading and 0 or -0.06)
		groupTransSpring:setGoal(props.isFading and 0 or 1)
	end, { props.isFading })

	local position = offset:map(function(v)
		return UDim2.new(1, 0, 1 + v, 0)
	end)

	return React.createElement("TextLabel", {
		Name = "Version",
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		TextTransparency = groupTrans,
		Position = position,
		ZIndex = 4,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = shared.Interface.GameVersion.current,
		Size = UDim2.new(1, 0, 0.023, 0),
	}, props[React.Children] or props.children)
end

local function LoadingUI(props)
	local transparency, tween = useSpring(1, {
		dampingRatio = 1,
		frequency = 1.2,
	})

	React.useEffect(function()
		tween:setGoal(props.isFading and 1 or 0)
	end, { props.isFading })

	return React.createElement("CanvasGroup", {
		Name = "LoadingScreen",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		GroupTransparency = transparency,
	}, {
		MainFrame = React.createElement("CanvasGroup", {
			Name = "MainFrame",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BackgroundColor3 = Color3.new(),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			UIPadding = React.createElement("UIPadding", {
				Name = "UIPadding",
				PaddingBottom = UDim.new(0.02, 0),
				PaddingLeft = UDim.new(0.01, 0),
				PaddingRight = UDim.new(0.01, 0),
			}),

			Clock = React.createElement(Clock, {
				elapsed = props.elapsed,
			}),
		}),

		Versionn = React.createElement(Versionn, { isFading = not props.isFading }),
	})
end

self.loading = {
	root = nil,
	screenGui = nil,
	isFading = false,
	renderUI = nil,
	elapsed = 0,
	timerThread = nil,
}

local function startTimer()
	if self.loading.timerThread then return end

	self.loading.elapsed = 0
	self.loading.timerThread = task.spawn(function()
		while self.loading.root do
			task.wait(1)
			if not self.loading.root then break end
			self.loading.elapsed += 1
			if self.loading.renderUI then
				self.loading.renderUI(self.loading.isFading)
			end
		end
	end)
end

local function stopTimer()
	self.loading.timerThread = nil
end

local function mountUI()
	if self.loading.root then return end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ReactLoadingScreen"
	screenGui.DisplayOrder = 1000
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local root = ReactRoblox.createRoot(screenGui)

	local function renderUI(isFading)
		self.loading.isFading = isFading
		root:render(ReactRoblox.createPortal(
			React.createElement(LoadingUI, {
				isFading = isFading,
				elapsed = self.loading.elapsed,
			}),
			screenGui
			))
	end

	self.loading.root = root
	self.loading.screenGui = screenGui
	self.loading.renderUI = renderUI
	self.loading.isFading = false

	renderUI(false)
	startTimer()
end

function self.loading.show()
	if not self.loading.root then
		mountUI()
	else
		self.loading.isFading = false
		if self.loading.renderUI then
			self.loading.renderUI(false)
		end
		startTimer()
	end

	self.isLoading = true
end

function self.loading.hide(fadeDuration)
	fadeDuration = fadeDuration or 0.8

	self.isLoading = false

	if self.loading.renderUI and self.loading.root then
		self.loading.renderUI(true)
		task.wait(fadeDuration)
	end

	self.loading.destroy()
end

function self.loading.destroy()
	stopTimer()
	if self.loading.root then
		self.loading.root:unmount()
		self.loading.root = nil
	end
	if self.loading.screenGui then
		self.loading.screenGui:Destroy()
		self.loading.screenGui = nil
	end
	self.loading.renderUI = nil
	self.loading.isFading = false
	self.loading.elapsed = 0
end

local function preload(roots, onProgress)
	local allInstances = {}
	local seen = {}

	for _, root in ipairs(roots) do
		if root and not seen[root] then
			seen[root] = true
			table.insert(allInstances, root)

			for _, instance in ipairs(root:GetDescendants()) do
				if not seen[instance] then
					seen[instance] = true
					table.insert(allInstances, instance)
				end
			end
		end
	end

	local processedAssets = {}

	local success, err = pcall(function()
		ContentProvider:PreloadAsync(allInstances, function(contentId, status)
			processedAssets[contentId] = true

			local loadedCount = 0
			for _ in pairs(processedAssets) do
				loadedCount += 1
			end

			if onProgress then
				onProgress(loadedCount, 0, 0)
			end
		end)
	end)

	if onProgress then
		onProgress(1, 1, 100)
	end

	return success
end

local function getRandomMenuTrack()
	local audioFolder = Assets:FindFirstChild("Audio")
	local menuFolder = audioFolder and audioFolder:FindFirstChild("Menu")
	if not menuFolder then return nil end

	local music = menuFolder:GetChildren()
	if #music == 0 then return nil end

	return music[math.random(1, #music)]
end

function self.init()
	self.isLoading = true
	self.loading.show()

	repeat
		task.wait()
	until PlayersReplicated:FindFirstChild(Players.LocalPlayer.Name) and DataStore:IsReady()

	task.spawn(function()
		local pastHalfway = false
		
		-- ya znay eto kolhoz :3
		ContentProvider:PreloadAsync({ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Animations"):WaitForChild("Spawn")})
		
		local track = nil
		preload(servicesToLoad, function(loadedCount, totalCount, percent)
			if not pastHalfway and percent >= 50 then
				pastHalfway = true
				track = getRandomMenuTrack()
				if track ~= nil then
					track:Play()
					self.track = track
				end
			end
		end)

		if track == nil then
			warn("no menu music found???")
		end

		shared.Interface.Interface.InterfaceLoaded:Fire()
		shared.Data = Players.LocalPlayer:WaitForChild("ReplicatedData").Value

		Players.LocalPlayer:WaitForChild("ReplicatedData").Value:WaitForChild("ClientLoaded").Value = true

		self.loading.hide(1)
		self.isLoading = false
	end)
end

return self