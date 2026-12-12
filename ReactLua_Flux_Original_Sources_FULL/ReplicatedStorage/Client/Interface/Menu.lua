local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Assets = ReplicatedStorage:WaitForChild("Assets")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))
local Deploy = require(script:WaitForChild("Deploy"))
local FAQ = require(script:WaitForChild("FAQ"))

local useSpring = ReactRipple.useSpring

local camera = Workspace.CurrentCamera

local swaying = false
local swayTime = 0
local swayBaseCFrame

local spring = {
	dampingRatio = 1,
	frequency = 0.35,
}

local spring3 = {
	dampingRatio = .5,
	frequency = 0.25,
}

local spring2 = {
	dampingRatio = 1,
	frequency = 0.43,
}

local closeSpring = {
	dampingRatio = 1,
	frequency = 0.5,
}

local btnSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local function startSway()
	if swaying then
		return
	end

	swaying = true
	swayTime = 0

	RunService:BindToRenderStep("MenuCameraEffect", Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not swaying or not swayBaseCFrame then
			return
		end

		swayTime += dt

		local x = math.noise(swayTime * 0.18, 0, 0) *( 0.12 * 4)
		local y = math.noise(0, swayTime * 0.20, 0) * (0.08 * 4)
		local z = math.noise(0, 0, swayTime * 0.15) * (0.05 * 4)

		local pitch = math.noise(swayTime * 0.14, 10, 0) * math.rad(0.8 * 4)
		local yaw = math.noise(10, swayTime * 0.16, 0) * math.rad(0.8 * 4)
		local roll = math.noise(20, swayTime * 0.12, 0) * math.rad(0.35 * 4)

		camera.CFrame = swayBaseCFrame * CFrame.new(x, y, z) * CFrame.Angles(pitch, yaw, roll)
	end)
end

local function stopSway()
	if not swaying then
		return
	end

	swaying = false
	RunService:UnbindFromRenderStep("MenuCameraEffect")
	swayBaseCFrame = nil
end

local self = {}

local scaleSpring = {
	dampingRatio = 0.6,
	frequency = 2,
}

local function Button(props)
	local hoverScale, hoverSpring = useSpring(1, scaleSpring)
	local strokeTransparency, strokeSpring = useSpring(1, btnSpring)

	local function onEnter()
		if props.disabled then
			return
		end
		strokeSpring:setGoal(0)
	end

	local function onLeave()
		hoverSpring:setGoal(1)
		strokeSpring:setGoal(1)
	end

	local function onDown()
		if props.disabled then
			return
		end
		hoverSpring:setGoal(0.95)
	end

	local function onUp()
		if props.disabled then
			return
		end
		hoverSpring:setGoal(1)
	end

	local function onClick()
		if props.disabled then
			return
		end
		if props.onClick then
			props.onClick()
		end
	end

	return React.createElement(React.Fragment, nil, {
		React.createElement("UIScale", {
			Name = "UIScale",
			Scale = hoverScale,
		}),

		React.createElement("TextButton", {
			Name = "Hitbox",
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			TextColor3 = Color3.new(),
			BorderColor3 = Color3.new(),
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderSizePixel = 0,
			TextSize = 14,
			Size = UDim2.new(1, 0, 1, 0),
			[React.Event.MouseEnter] = onEnter,
			[React.Event.MouseLeave] = onLeave,
			[React.Event.MouseButton1Down] = onDown,
			[React.Event.MouseButton1Up] = onUp,
			[React.Event.MouseButton1Click] = onClick,
		}),

		React.createElement("Frame", {
			Name = "Outline",
			BackgroundTransparency = 1,
			ZIndex = 30,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			React.createElement("UIStroke", {
				Name = "Stroke",
				Thickness = 0.05,
				Transparency = strokeTransparency,
				Color = Color3.new(1, 1, 1),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			}),

			React.createElement("UICorner", {
				Name = "Corner",
				CornerRadius = UDim.new(0.3, 0),
			}),
		}),
	})
end

local function Card(props)
	local offset, cardSpring = useSpring(1, spring3)

	React.useEffect(function()
		cardSpring:configure(props.visible and spring or closeSpring)
		cardSpring:setGoal(props.visible and 0 or 1)
	end, { props.visible })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, 0.5 + v, 0)
	end)

	return React.createElement("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.2,
		Position = position,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, props[React.Children] or props.children)
end

local function CreateMenu(props)
	local fovValue, fovSpring = useSpring(20, spring2)
	local scaleValue, scaleSpring = useSpring(1.5, spring)
	local titleTransparency, titleTransSpring = useSpring(1, spring)
	local titleStrokeTransparency, titleStrokeSpring = useSpring(1, spring)
	local titleOffset, titleOffsetSpring = useSpring(-0.15, spring)

	React.useEffect(function()
		local activeSpring = props.opened and spring or closeSpring
		local fov = props.opened and 30 or 20
		local scale = props.opened and 1 or 1.5
		local trans = props.opened and 0 or 1
		local strokeTrans = props.opened and 0.85 or 1
		local offset = props.opened and 0 or -0.15

		fovSpring:configure(activeSpring)
		scaleSpring:configure(activeSpring)
		titleTransSpring:configure(activeSpring)
		titleStrokeSpring:configure(activeSpring)
		titleOffsetSpring:configure(activeSpring)

		fovSpring:setGoal(fov)
		scaleSpring:setGoal(scale)
		titleTransSpring:setGoal(trans)
		titleStrokeSpring:setGoal(strokeTrans)
		titleOffsetSpring:setGoal(offset)
	end, { props.opened })

	React.useEffect(function()
		local connection = fovSpring:onChange(function(v)
			if camera then
				camera.FieldOfView = v
			end
		end)
		return connection
	end, {})

	local titlePosition = titleOffset:map(function(v)
		return UDim2.new(0.5, 0, 1 + v, 0)
	end)

	return React.createElement("CanvasGroup", {
		Name = "Menu",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 0.2,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BorderColor3 = Color3.new(),
		BackgroundColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		React.createElement("UIScale", {
			Name = "UIScale",
			Scale = scaleValue,
		}),

		React.createElement("Frame", {
			Name = "Header",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0.1, 0),
		}, {
			React.createElement("ImageLabel", {
				Name = "Title",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = .25,
				Position = titlePosition,
				ImageTransparency = titleTransparency,
				BackgroundColor3 = Color3.fromRGB(8, 9, 11),
				Size = UDim2.new(.3, 0, 0.8, 0),
				Image = "rbxassetid://92942216174555",
				ScaleType = Enum.ScaleType.Fit
			}, {
				React.createElement("UIShadow", {
					Name = "UIShadow",
					BlurRadius = UDim.new(0, 20),
					Transparency = titleTransparency
				}),

				React.createElement("Frame", {
					Name = "BevelOverlay",
					BackgroundTransparency = 1,
					ZIndex = 29,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					React.createElement("UICorner", {
						Name = "Corner",
						TopLeftRadius = UDim.new(0.3, 0),
						BottomLeftRadius = UDim.new(0.3, 0),
						TopRightRadius = UDim.new(0.3, 0),
						BottomRightRadius = UDim.new(0.3, 0),
						CornerRadius = UDim.new(0.3, 0),
					}),

					React.createElement("UIStroke", {
						Name = "Stroke",
						Thickness = 0.02,
						Transparency = 0.12,
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						Color = Color3.new(1, 1, 1),
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					}, {
						React.createElement("UIGradient", {
							Name = "Gradient",
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
								ColorSequenceKeypoint.new(1, Color3.new())
							}),
							Rotation = -90,
						}),
					}),
				}),

				React.createElement("UICorner", {
					Name = "UICorner",
					TopLeftRadius = UDim.new(0.3, 0),
					BottomLeftRadius = UDim.new(0.3, 0),
					TopRightRadius = UDim.new(0.3, 0),
					BottomRightRadius = UDim.new(0.3, 0),
					CornerRadius = UDim.new(0.3, 0),
				}),
			}),

			React.createElement("UIAspectRatioConstraint", {
				Name = "UIAspectRatioConstraint",
				AspectRatio = 17.2,
			}),
		}),

		React.createElement("UIGradient", {
			Name = "UIGradient",
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.313, 1),
				NumberSequenceKeypoint.new(1, 1)
			}),
		}),

		React.createElement("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.9, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(0.25, 0, 0.55, 0),
		}, {
			React.createElement("UIListLayout", {
				Name = "UIListLayout",
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.01, 0),
				FillDirection = Enum.FillDirection.Horizontal,
			}),

			React.createElement("Frame", {
				Name = "FAQ",
				LayoutOrder = 1,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(0.6, 0, 0.12, 0),
			}, {
				React.createElement(Card, { visible = props.buttonsVisible.FAQ }, {
					React.createElement("TextLabel", {
						Name = "Text",
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.SemiBold,
							Enum.FontStyle.Normal
						),
						BackgroundColor3 = Color3.new(1, 1, 1),
						TextColor3 = Color3.new(1, 1, 1),
						TextStrokeColor3 = Color3.new(1, 1, 1),
						Text = "Game Rules",
						BorderSizePixel = 0,
						TextScaled = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextWrapped = true,
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BorderColor3 = Color3.new(),
						TextSize = 20,
						Size = UDim2.new(1, 0, 0.5, 0),
					}),

					React.createElement(Button, { onClick = props.onFAQ, disabled = props.submenuOpen }),

					React.createElement("UICorner", {
						Name = "UICorner",
						CornerRadius = UDim.new(0.3, 0),
					}),

					React.createElement("Frame", {
						Name = "BevelOverlay",
						BackgroundTransparency = 1,
						ZIndex = 29,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
					}, {
						React.createElement("UICorner", {
							Name = "Corner",
							CornerRadius = UDim.new(0.3, 0),
						}),
						React.createElement("UIStroke", {
							Name = "Stroke",
							Thickness = 0.04,
							Transparency = 0.12,
							Color = Color3.new(1, 1, 1),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						}, {
							React.createElement("UIGradient", {
								Name = "Gradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.new(0.745, 0.761, 0.8)),
									ColorSequenceKeypoint.new(0.48, Color3.new(0.4, 0.416, 0.459)),
									ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.161, 0.188))
								}),
								Rotation = 90,
							}),
						}),
					}),

				}),
			}),

			React.createElement("Frame", {
				Name = "Deploy",
				LayoutOrder = 2,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				ClipsDescendants = true,
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(0.6, 0, 0.12, 0),
			}, {
				React.createElement(Card, { visible = props.buttonsVisible.Deploy }, {
					React.createElement("UICorner", {
						Name = "UICorner",
						CornerRadius = UDim.new(0.3, 0),
					}),

					React.createElement("Frame", {
						Name = "BevelOverlay",
						BackgroundTransparency = 1,
						ZIndex = 29,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
					}, {
						React.createElement("UICorner", {
							Name = "Corner",
							CornerRadius = UDim.new(0.3, 0),
						}),
						React.createElement("UIStroke", {
							Name = "Stroke",
							Thickness = 0.04,
							Transparency = 0.12,
							Color = Color3.new(1, 1, 1),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						}, {
							React.createElement("UIGradient", {
								Name = "Gradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.new(0.745, 0.761, 0.8)),
									ColorSequenceKeypoint.new(0.48, Color3.new(0.4, 0.416, 0.459)),
									ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.161, 0.188))
								}),
								Rotation = 90,
							}),
						}),
					}),

					React.createElement("TextLabel", {
						Name = "Text",
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.SemiBold,
							Enum.FontStyle.Normal
						),
						BackgroundColor3 = Color3.new(1, 1, 1),
						TextColor3 = Color3.new(1, 1, 1),
						TextStrokeColor3 = Color3.new(1, 1, 1),
						Text = "Deploy",
						BorderSizePixel = 0,
						TextScaled = true,
						AnchorPoint = Vector2.new(0.5, 0.5),
						TextWrapped = true,
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BorderColor3 = Color3.new(),
						TextSize = 20,
						Size = UDim2.new(1, 0, 0.5, 0),
					}),

					React.createElement(Button, { onClick = props.onDeploy, disabled = props.submenuOpen }),
				}),
			}),
		}),
	})
end

self.menu = {
	root = nil,
	folder = nil,
}

local function mountRoot()
	if self.menu.root then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "MenuRoot"
	folder.Parent = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("ReactRoots")

	self.menu.folder = folder
	self.menu.root = ReactRoblox.createRoot(folder)
end

local buttonOrder = {"FAQ", "Deploy"}
local buttonStagger = 0.22
local closeButtonStagger = 0.05

local buttonsVisible = {FAQ = false, Deploy = false}
local menuScreenGui

local submenuOpen = false

local function render()
	self.menu.root:render(ReactRoblox.createPortal(
		React.createElement(CreateMenu, {
			opened = self.menu.opened,
			buttonsVisible = buttonsVisible,
			submenuOpen = submenuOpen,
			onFAQ = self.onFAQ,
			onDeploy = self.onDeploy,
		}),
		menuScreenGui
		))
end

function self.setSubmenuOpen(state)
	submenuOpen = state
	render()
end

function self.open()
	mountRoot()
	Players.LocalPlayer:AddTag("disableShift")
	Players.LocalPlayer:AddTag("disableCamEffects")

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	menuScreenGui = playerGui:FindFirstChild("ReactMenu")

	if not menuScreenGui then
		menuScreenGui = Instance.new("ScreenGui")
		menuScreenGui.Name = "ReactMenu"
		menuScreenGui.ResetOnSpawn = false
		menuScreenGui.IgnoreGuiInset = true
		menuScreenGui.Parent = playerGui
		menuScreenGui.DisplayOrder = 998
	end

	local camPart = Assets:WaitForChild("Models"):WaitForChild("Menu"):WaitForChild("Cam")
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = camPart.CFrame

	swayBaseCFrame = camPart.CFrame
	startSway()

	buttonsVisible = { FAQ = false, Deploy = false}

	self.menu.opened = true
	render()

	task.spawn(function()
		for _, name in ipairs(buttonOrder) do
			task.wait(buttonStagger)
			buttonsVisible[name] = true
			render()
		end
		
		task.delay(.4, function()
			shared.Interface.InterfaceBlur.set(true)
		end)
	end)
end

function self.close()
	if not self.menu.root then
		return
	end

	self.menu.opened = false

	task.spawn(function()
		for i = #buttonOrder, 1, -1 do
			buttonsVisible[buttonOrder[i]] = false
			render()
			task.wait(closeButtonStagger)
		end
	end)
end

function self.delete()
	if not self.menu.root then
		return
	end

	stopSway()
	Players.LocalPlayer:RemoveTag("disableCamEffects")
	Players.LocalPlayer:RemoveTag("disableShift")
	self.menu.opened = false
	self.menu.root:unmount()
	self.menu.root = nil

	if self.menu.folder then
		self.menu.folder:Destroy()
		self.menu.folder = nil
	end
	
	if menuScreenGui then
		menuScreenGui:Destroy()
		menuScreenGui = nil
	end
end

function self.onDeploy()
	self.setSubmenuOpen(true)
	self.close()
	Deploy.open()
end

Deploy.onExit = function()
	Deploy.delete()
	self.setSubmenuOpen(false)
	self.open()
end

function self.onFAQ()
	self.setSubmenuOpen(true)
	self.close()
	FAQ.open()
end

FAQ.onExit = function()
	FAQ.delete()
	self.setSubmenuOpen(false)
	self.open()
end

function self.init()
	if not shared.Interface.Interface.Loaded then
		shared.Interface.Interface.InterfaceLoaded:Wait()
	end
	
	self.open()
end

return self