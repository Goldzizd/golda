local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
 
local Packages = ReplicatedStorage:WaitForChild("Packages")
local React = require(Packages:WaitForChild("React"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))

local useSpring = ReactRipple.useSpring

local handSpring = {
	dampingRatio = 0.55,
	frequency = 2,
}

local function Digit(props)
	local pageLayoutRef = React.useRef(nil)
	local lastIndex = React.useRef(-1)

	React.useEffect(function()
		local conn = RunService.RenderStepped:Connect(function()
			local index = props.getIndex()
			--if index ~= lastIndex.current then
				lastIndex.current = index
				local pageLayout = pageLayoutRef.current
				if pageLayout then
					pageLayout:JumpToIndex(index)
				end
			--end
		end)

		return function()
			conn:Disconnect()
		end
	end, {})

	local children = {}
	for i = 0, 9 do
		children[tostring(i)] = React.createElement("TextLabel", {
			Name = tostring(i),
			LayoutOrder = i == 0 and -1 or i - 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/Inconsolata.json",
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			TextColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(),
			Text = tostring(i),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextScaled = true,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			TextWrapped = true,
			TextSize = 14,
			Size = UDim2.new(1, 0, 1, 0),
		})
	end

	children.UIPageLayout = React.createElement("UIPageLayout", {
		Name = "UIPageLayout",
		ref = pageLayoutRef,
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		TouchInputEnabled = false,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		EasingStyle = Enum.EasingStyle.Sine,
		Circular = true,
		GamepadInputEnabled = false,
		SortOrder = Enum.SortOrder.LayoutOrder,
		TweenTime = 0.5,
	})

	return React.createElement("Frame", {
		Name = props.name,
		LayoutOrder = props.layoutOrder,
		ClipsDescendants = true,
		BackgroundTransparency = 1,
		Position = props.position,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(0.169, 0, 0.55, 0),
	}, children)
end

local function Colon()
	return React.createElement("Frame", {
		Name = ":",
		LayoutOrder = -2,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.43, 0, 0.175, 0),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(0.126, 0, 0.721, 0),
	}, {
		Text = React.createElement("TextLabel", {
			Name = "Text",
			FontFace = Font.new(
				"rbxasset://fonts/families/Inconsolata.json",
				Enum.FontWeight.Light,
				Enum.FontStyle.Normal
			),
			TextColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(),
			Text = ":",
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5),
			TextScaled = true,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			TextWrapped = true,
			TextSize = 14,
			Size = UDim2.new(1, 0, 1, 0),
		}),
	})
end

local function Hand(props)
	local rotation, tween = useSpring(0, handSpring)

	React.useEffect(function()
		tween:setGoal(props.rotation)
	end, { props.rotation })

	return React.createElement("Frame", {
		Name = props.name,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BorderColor3 = Color3.new(),
		ZIndex = props.zIndex,
		Rotation = rotation,
		BorderSizePixel = 0,
		Size = UDim2.new(0.11, 0, 0.11, 0),
	}, {
		Frame = React.createElement("Frame", {
			Name = "Frame",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = props.color,
			Position = UDim2.new(0.5, 0, 0.338, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = props.size,
		}, {
			UICorner = React.createElement("UICorner", {
				Name = "UICorner",
				CornerRadius = UDim.new(1, 0),
			}),
		}),

		UICorner = React.createElement("UICorner", {
			Name = "UICorner",
			CornerRadius = UDim.new(1, 0),
		}),
	})
end

local function Clock(props)
	local minutes = math.floor(props.elapsed / 60) % 60
	local seconds = math.floor(props.elapsed) % 60

	local minutesRotation = (minutes % 60) / 60 * 360
	local secondsRotation = (seconds % 60) / 60 * 360

	local elapsedRef = React.useRef(props.elapsed)
	elapsedRef.current = props.elapsed

	local function getMinTens()
		local m = math.floor(elapsedRef.current / 60) % 60
		return math.floor(m / 10)
	end
	local function getMinOnes()
		local m = math.floor(elapsedRef.current / 60) % 60
		return m % 10
	end
	local function getSecTens()
		local s = math.floor(elapsedRef.current) % 60
		return math.floor(s / 10)
	end
	local function getSecOnes()
		local s = math.floor(elapsedRef.current) % 60
		return s % 10
	end

	return React.createElement(React.Fragment, nil, {
		Clock = React.createElement("Frame", {
			Name = "Clock",
			BorderColor3 = Color3.new(),
			AnchorPoint = Vector2.new(0, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 1, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BorderSizePixel = 0,
			Size = UDim2.new(0.044, 0, 0.079, 0),
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				Name = "UISizeConstraint",
				MinSize = Vector2.new(85, 85),
				MaxSize = Vector2.new(125, 125),
			}),

			Tuff = React.createElement("Frame", {
				Name = "Tuff",
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, -0.1, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(0.32, 0, -0.1, 0),
			}, {
				UICorner = React.createElement("UICorner", { Name = "UICorner" }),
				UIStroke = React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.25,
					Color = Color3.new(1, 1, 1),
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				}),
			}),

			Big = React.createElement(Hand, {
				name = "Big",
				zIndex = 16,
				rotation = minutesRotation,
				color = Color3.new(1, 1, 1),
				size = UDim2.new(0.5, 0, 3.35, 0),
			}),

			Circle = React.createElement("Frame", {
				Name = "Circle",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				ZIndex = 15,
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				UIStroke = React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.03,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Color = Color3.new(1, 1, 1),
				}),

				Frame = React.createElement("Frame", {
					Name = "Frame",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderColor3 = Color3.new(),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					ZIndex = 4,
					BorderSizePixel = 0,
					Size = UDim2.new(0.11, 0, 0.11, 0),
				}, {
					UIShadow = React.createElement("UIShadow", {
						Name = "UIShadow",
						BlurRadius = UDim.new(1, 0),
					}),
					UICorner = React.createElement("UICorner", {
						Name = "UICorner",
						CornerRadius = UDim.new(1, 0),
					}),
				}),

				UICorner = React.createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(1, 0),
				}),
			}),

			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				Name = "UIAspectRatioConstraint",
			}),

			Small = React.createElement(Hand, {
				name = "Small",
				zIndex = 14,
				rotation = secondsRotation,
				color = Color3.new(0.89, 0.89, 0.89),
				size = UDim2.new(0.4, 0, 2.35, 0),
			}),
		}),

		TimerGroup = React.createElement("CanvasGroup", {
			Name = "Clock",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.11, 0, 1.04, 0),
			BorderColor3 = Color3.new(),
			ZIndex = 10,
			BorderSizePixel = 0,
			Size = UDim2.new(0.463, 0, 0.2, 0),
		}, {
			UISizeConstraint = React.createElement("UISizeConstraint", {
				Name = "UISizeConstraint",
				MinSize = Vector2.new(85, 85),
				MaxSize = Vector2.new(100, 100),
			}),

			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				Name = "UIAspectRatioConstraint",
			}),

			UIGradient = React.createElement("UIGradient", {
				Name = "UIGradient",
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.302, 1),
					NumberSequenceKeypoint.new(0.364, 0),
					NumberSequenceKeypoint.new(0.679, 0),
					NumberSequenceKeypoint.new(0.775, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
			
			UIListLayout = React.createElement("UIListLayout", {
				Name = "UIListLayout",
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.01, 0),
				FillDirection = Enum.FillDirection.Horizontal,
			}),

			Timer = React.createElement("Frame", {
				Name = "Timer",
				BackgroundTransparency = 1,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				MinTens = React.createElement(Digit, {
					name = "1",
					layoutOrder = -4,
					position = UDim2.new(0.0688, 0, 0.261, 0),
					getIndex = getMinTens,
				}),
				MinOnes = React.createElement(Digit, {
					name = "2",
					layoutOrder = -3,
					position = UDim2.new(0.249, 0, 0.261, 0),
					getIndex = getMinOnes,
				}),
				Colon = React.createElement(Colon),
				SecTens = React.createElement(Digit, {
					name = "3",
					layoutOrder = 1,
					position = UDim2.new(0.567, 0, 0.261, 0),
					getIndex = getSecTens,
				}),
				SecOnes = React.createElement(Digit, {
					name = "4",
					layoutOrder = 2,
					position = UDim2.new(0.747, 0, 0.261, 0),
					getIndex = getSecOnes,
				}),


			}),
		}),
	})
end

return Clock