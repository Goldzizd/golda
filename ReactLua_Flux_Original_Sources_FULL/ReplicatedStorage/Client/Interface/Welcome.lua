local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))

local useSpring = ReactRipple.useSpring

local self = {}

local letterSpring = {
	dampingRatio = 0.65,
	frequency = 3,
}

local letterFadeSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local holderOpenSpring = {
	dampingRatio = 0.55,
	frequency = 1.6,
}

local holderFadeSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local holderCloseSpring = {
	dampingRatio = 1,
	frequency = 1.8,
}

local strokeOpenSpring = {
	dampingRatio = 0.7,
	frequency = 1.4,
}

local strokeCloseSpring = {
	dampingRatio = 1,
	frequency = 2.2,
}

local letterSize = 0.7
local letterStartDelay = 0.45

local narrow = {
	["i"] = 0.32,
	["l"] = 0.32,
	["I"] = 0.36,
	["j"] = 0.36,
	["."] = 0.3,
	[","] = 0.3,
	["!"] = 0.32,
	["'"] = 0.3,
	["t"] = 0.46,
	["f"] = 0.46,
	["r"] = 0.5,
}

local wide = {
	["m"] = 1,
	["w"] = 0.95,
	["M"] = 1.05,
	["W"] = 1.1,
}

local function charWeight(char)
	if char == " " then
		return 0.34
	end
	if narrow[char] then
		return narrow[char]
	end
	if wide[char] then
		return wide[char]
	end
	if string.match(char, "^%u$") then
		return 0.8
	end
	return 0.66
end

local function Letter(props)
	local posOffset, posSpring = useSpring(props.style == "Fancy" and -0.5 or 0, letterSpring)
	local scale, scaleSpring = useSpring(props.style == "Scale" and 0 or 1, letterSpring)
	local transparency, transSpring = useSpring(1, letterFadeSpring)
	local shakeOffset, shakeSpring = useSpring(Vector2.new(0, 0), letterSpring)

	React.useEffect(function()
		local alive = true

		local showThread = task.delay(props.delay, function()
			if not alive then
				return
			end

			if props.style == "Fancy" then
				posSpring:setGoal(0.1)
				transSpring:setGoal(0)
				task.delay(0.45, function()
					if alive then
						posSpring:setGoal(0)
					end
				end)
			elseif props.style == "Scale" then
				scaleSpring:setGoal(1)
				transSpring:setGoal(0)
			elseif props.style == "Shake" then
				transSpring:setGoal(0)
				task.spawn(function()
					local rng = Random.new()
					local interval = props.shakeInterval or 0.1
					local remaining = props.shakeCount or 5
					while alive and remaining > 0 do
						task.wait(interval)
						if not alive then
							break
						end
						shakeSpring:setGoal(Vector2.new(rng:NextNumber(-3, 3), rng:NextNumber(-3, 3)))
						remaining -= 1
					end
					if alive then
						shakeSpring:setGoal(Vector2.new(0, 0))
					end
				end)
			else
				transSpring:setGoal(0)
			end
		end)

		local hideThread = task.delay(props.exitDelay, function()
			if alive then
				transSpring:setGoal(1)
			end
		end)

		return function()
			alive = false
			task.cancel(showThread)
			task.cancel(hideThread)
		end
	end, { props.delay })

	local position = posOffset:map(function(v)
		return UDim2.new(0.5, 0, 0.5 + v, 0)
	end)

	local shakePosition = shakeOffset:map(function(v)
		return UDim2.new(0.5, v.X, 0.5, v.Y)
	end)

	local strokeTransparency = transparency:map(function(t)
		return 0.4 + 0.6 * t
	end)

	return React.createElement("Frame", {
		Name = "Letter",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.index,
		Size = UDim2.new(props.width, 0, 1, 0),
	}, {
		Text = React.createElement("TextLabel", {
			Name = "text",
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = props.style == "Shake" and shakePosition or position,
			Size = UDim2.new(1, 0, 1, 0),
			FontFace = props.font,
			Text = props.char,
			TextColor3 = props.textColor,
			TextTransparency = transparency,
			TextScaled = true,
			TextSize = 14,
		}, {
			UIScale = React.createElement("UIScale", {
				Name = "UIScale",
				Scale = scale,
			}),

			UIStroke = React.createElement("UIStroke", {
				Name = "UIStroke",
				Color = Color3.new(0, 0, 0),
				Thickness = 1,
				Transparency = strokeTransparency,
			}),
		}),
	})
end

local function Dialogue(props)
	local textKey = table.concat(props.lines, "\n")

	local layout = React.useMemo(function()
		local lines = {}
		local maxWeight = 0
		local index = 0
		local extra = 0
		local lastDelay = 0
		local charDelay = props.charDelay or 0.045
		local startDelay = props.startDelay or 0

		for lineIndex, lineText in ipairs(props.lines) do
			local chars = {}
			local total = 0

			for char in string.gmatch(lineText, utf8.charpattern) do
				index += 1
				local weight = charWeight(char)
				total += weight

				local delay = startDelay + index * charDelay + extra
				lastDelay = delay

				table.insert(chars, {
					char = char,
					weight = weight,
					delay = delay,
					index = index,
				})

				if char == "," then
					extra += 0.5
				elseif char == "." then
					extra += 0.75
				elseif char == "-" then
					extra += 1
				end
			end

			maxWeight = math.max(maxWeight, total)
			lines[lineIndex] = chars
		end

		return {
			lines = lines,
			maxWeight = maxWeight,
			count = index,
			lastDelay = lastDelay,
		}
	end, { textKey })

	local endTime = layout.lastDelay + 0.6 + (props.holdDuration or 2.5)
	local exitStagger = 0.015

	React.useEffect(function()
		if not props.onDone then
			return
		end

		local thread = task.delay(endTime + layout.count * exitStagger + 0.7, function()
			props.onDone()
		end)

		return function()
			task.cancel(thread)
		end
	end, { textKey })

	local denominator = math.max(layout.maxWeight, 8) * 1.04 / letterSize
	local lineCount = #layout.lines
	local children = {}

	for lineIndex, chars in ipairs(layout.lines) do
		local letters = {
			UIListLayout = React.createElement("UIListLayout", {
				Name = "UIListLayout",
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		}

		for i, data in ipairs(chars) do
			if data.char == " " then
				letters["Space" .. i] = React.createElement("Frame", {
					Name = "Space",
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					LayoutOrder = data.index,
					Size = UDim2.new(data.weight / denominator, 0, 1, 0),
				})
			else
				letters["Letter" .. i] = React.createElement(Letter, {
					char = data.char,
					font = props.font,
					style = props.style,
					index = data.index,
					width = data.weight / denominator,
					delay = data.delay,
					exitDelay = endTime + data.index * exitStagger,
					textColor = props.textColor or Color3.new(1, 1, 1),
					shakeInterval = props.shakeInterval,
					shakeCount = props.shakeCount,
				})
			end
		end

		children["Line" .. lineIndex] = React.createElement("Frame", {
			Name = "Line" .. lineIndex,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = lineIndex,
			Size = UDim2.new(1, 0, letterSize / lineCount, 0),
		}, letters)
	end

	children.UIListLayout = React.createElement("UIListLayout", {
		Name = "UIListLayout",
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return React.createElement("Frame", {
		Name = "Dialogue",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, children)
end

local function Welcome(props)
	local offset, offsetSpring = useSpring(-0.14, holderOpenSpring)
	local groupTrans, groupTransSpring = useSpring(1, holderFadeSpring)
	local holderScale, holderScaleSpring = useSpring(0.85, holderOpenSpring)
	local strokeHeight, strokeHeightSpring = useSpring(0, strokeOpenSpring)

	React.useEffect(function()
		local thread

		if props.visible then
			strokeHeightSpring:configure(strokeOpenSpring)
			strokeHeightSpring:setGoal(1)

			thread = task.delay(0.15, function()
				offsetSpring:configure(holderOpenSpring)
				holderScaleSpring:configure(holderOpenSpring)
				groupTransSpring:configure(holderFadeSpring)
				offsetSpring:setGoal(0)
				holderScaleSpring:setGoal(1)
				groupTransSpring:setGoal(0)
			end)
		else
			offsetSpring:configure(holderCloseSpring)
			holderScaleSpring:configure(holderCloseSpring)
			groupTransSpring:configure(holderCloseSpring)
			strokeHeightSpring:configure(strokeCloseSpring)
			offsetSpring:setGoal(-0.14)
			holderScaleSpring:setGoal(0.85)
			groupTransSpring:setGoal(1)
			strokeHeightSpring:setGoal(0)
		end

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { props.visible })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, 0.1 + v, 0)
	end)

	local strokeSize = strokeHeight:map(function(h)
		return UDim2.new(0.005, 0, h, 0)
	end)

	return React.createElement("CanvasGroup", {
		Name = "Holder",
		GroupTransparency = groupTrans,
		BorderColor3 = Color3.new(),
		AnchorPoint = Vector2.new(0.5, 0.1),
		BackgroundTransparency = 1,
		Position = position,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Size = UDim2.new(0.26, 0, 0.13, 0),
	}, {
		UIScale = React.createElement("UIScale", {
			Name = "UIScale",
			Scale = holderScale,
		}),

		Popup = React.createElement("Frame", {
			Name = "Popup",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			ZIndex = 5,
			BorderSizePixel = 0,
			Size = UDim2.new(0.95, 0, 1, 0),
		}, {
			Dialogue = props.visible and React.createElement(Dialogue, {
				lines = {
					"Welcome to Reignited,",
					props.playerName or "",
				},
				font = props.font or Font.new(
					"rbxasset://fonts/families/Merriweather.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				style = props.style or "Fade",
				charDelay = 0.045,
				startDelay = letterStartDelay,
				holdDuration = 2.5,
				textColor = Color3.new(1, 1, 1),
				onDone = props.onTextDone,
			}) or nil,
		}),

		RightStroke = React.createElement("Frame", {
			Name = "RightStroke",
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = UDim2.new(1, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = strokeSize,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Name = "UIGradient",
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.503, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),

		LeftStroke = React.createElement("Frame", {
			Name = "LeftStroke",
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			Position = UDim2.new(0, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = strokeSize,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Name = "UIGradient",
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.503, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),

		UIPadding = React.createElement("UIPadding", {
			Name = "UIPadding",
			PaddingTop = UDim.new(0.2, 0),
			PaddingBottom = UDim.new(0.2, 0),
			PaddingRight = UDim.new(0.1, 0),
			PaddingLeft = UDim.new(0.1, 0),
		}),

		UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectType = Enum.AspectType.ScaleWithParentSize,
			AspectRatio = 3.51,
		}),
	})
end

self.welcome = {
	root = nil,
	screenGui = nil,
	visible = false,
}

local function mountUI()
	if self.welcome.root then
		return
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ReactWelcome"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.DisplayOrder = 500
	screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	self.welcome.root = ReactRoblox.createRoot(screenGui)
	self.welcome.screenGui = screenGui
end

local function render()
	if not self.welcome.root then
		return
	end

	self.welcome.root:render(ReactRoblox.createPortal(
		React.createElement(Welcome, {
			visible = self.welcome.visible,
			playerName = Players.LocalPlayer.DisplayName,
			onTextDone = function()
				self.hide()
			end,
		}),
		self.welcome.screenGui
		))
end

function self.show()
	mountUI()
	self.welcome.visible = false
	render()

	task.spawn(function()
		task.wait(0.05)
		self.welcome.visible = true
		render()
	end)
end

function self.hide()
	if not self.welcome.root then
		return
	end

	self.welcome.visible = false
	render()

	task.spawn(function()
		task.wait((1 / holderCloseSpring.frequency) + 0.3)

		if self.welcome.screenGui then
			self.welcome.screenGui.Enabled = false
		end

		if self.welcome.root then
			self.welcome.root:unmount()
			self.welcome.root = nil
		end
		if self.welcome.screenGui then
			self.welcome.screenGui:Destroy()
			self.welcome.screenGui = nil
		end
	end)
end

return self