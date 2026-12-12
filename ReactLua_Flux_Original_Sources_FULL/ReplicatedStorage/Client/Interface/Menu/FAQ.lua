local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))

local useSpring = ReactRipple.useSpring

local spring = {
	dampingRatio = 1,
	frequency = 0.8,
}

local closeSpring = {
	dampingRatio = 1,
	frequency = 1.5,
}

local springTrans = {
	dampingRatio = 0.6,
	frequency = 1,
}

local scaleSpring = {
	dampingRatio = 0.6,
	frequency = 2,
}

local btnSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local self = {}

self.faq = {
	root = nil,
	folder = nil,
}

local function Button(props)
	local hoverScale, hoverSpring = useSpring(1, scaleSpring)
	local strokeTransparency, strokeSpring = useSpring(1, btnSpring)

	local canClick = true

	local function onEnter()
		strokeSpring:setGoal(0)
	end

	local function onLeave()
		hoverSpring:setGoal(1)
		strokeSpring:setGoal(1)
	end

	local function onDown()
		hoverSpring:setGoal(0.95)
	end

	local function onUp()
		hoverSpring:setGoal(1)
	end

	local function onClick()
		if props.onClick and canClick then
			canClick = false
			props.onClick()
		end
	end

	local children = {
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
			Interactable = canClick,
			[React.Event.MouseEnter] = onEnter,
			[React.Event.MouseLeave] = onLeave,
			[React.Event.MouseButton1Down] = onDown,
			[React.Event.MouseButton1Up] = onUp,
			[React.Event.MouseButton1Click] = onClick,
		}),
	}

	if props.showOutline then
		table.insert(children, React.createElement("Frame", {
			Name = "Outline",
			BackgroundTransparency = 1,
			ZIndex = 30,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			React.createElement("UIStroke", {
				Name = "Stroke",
				Thickness = 0.012,
				Transparency = strokeTransparency,
				Color = Color3.new(1, 1, 1),
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			}),

			React.createElement("UICorner", {
				Name = "Corner",
				CornerRadius = UDim.new(0.0351, 0),
			}),
		}))
	end

	return React.createElement(React.Fragment, nil, children)
end

local function HeaderReveal(props)
	local offset, offsetSpring = useSpring(-0.06, spring)
	local groupTrans, groupTransSpring = useSpring(1, spring)

	React.useEffect(function()
		local activeSpring = props.visible and springTrans or closeSpring
		offsetSpring:configure(activeSpring)
		groupTransSpring:configure(activeSpring)
		offsetSpring:setGoal(props.visible and 0 or -0.06)
		groupTransSpring:setGoal(props.visible and 0 or 1)
	end, { props.visible })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, -0.16 + v, 0)
	end)

	return React.createElement("CanvasGroup", {
		Name = "Header",
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		GroupTransparency = groupTrans,
		Position = position,
		ZIndex = 4,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0.155, 0),
	}, props[React.Children] or props.children)
end

local function Card(props)
	local offset, cardSpring = useSpring(1, spring)

	React.useEffect(function()
		cardSpring:configure(props.visible and spring or closeSpring)
		cardSpring:setGoal(props.visible and 0 or 1)
	end, { props.visible })

	local base = props.base or 0.5
	local anchorY = props.base and 0 or 0.5
	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, base + v, 0)
	end)

	return React.createElement("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(0.5, anchorY),
		BackgroundTransparency = 0,
		Position = position,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, props[React.Children] or props.children)
end

local function createFAQ(props)
	return React.createElement("Frame", {
		Name = "FAQ",
		LayoutOrder = 2,
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		Size = UDim2.new(0.3, 0, 0.65, 0),
	}, {
		React.createElement(HeaderReveal, {visible = props.visible}, {
			React.createElement("Frame", {
				Name = "Main",
				LayoutOrder = 2,
				BackgroundTransparency = 0.25,
				BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
				ZIndex = 4,
				BorderSizePixel = 0,
				Size = UDim2.new(0.9, 0, 0.38, 0),
			}, {
				 React.createElement("UIShadow", {
					Name = "UIShadow",
					Transparency = 0.5,
					BlurRadius = UDim.new(0, 20),
				}),

				 React.createElement("Frame", {
					Name = "Outline",
					BackgroundTransparency = 1,
					ZIndex = 30,
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					 React.createElement("UICorner", {
						Name = "Corner",
						TopLeftRadius = UDim.new(0.4, 0),
						BottomLeftRadius = UDim.new(0.4, 0),
						TopRightRadius = UDim.new(0.4, 0),
						BottomRightRadius = UDim.new(0.4, 0),
						CornerRadius = UDim.new(0.4, 0),
					}),
				}),

				 React.createElement("TextLabel", {
					Name = "Label",
					FontFace = Font.new(
						"rbxassetid://11702779517",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					TextColor3 = Color3.new(1, 1, 1),
					Text = "Game Rules",
					AnchorPoint = Vector2.new(0.5, 0.5),
					TextWrapped = true,
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					TextScaled = true,
					ZIndex = 5,
					TextSize = 14,
					Size = UDim2.new(1, 0, 0.9, 0),
				}, {
					 React.createElement("UIStroke", {
						Name = "UIStroke",
						Thickness = 0.1,
						Transparency = 0.85,
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						LineJoinMode = Enum.LineJoinMode.Bevel,
					}),
				}),

				 React.createElement("UIStroke", {
					Name = "UIStroke",
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Transparency = 0.9,
					Thickness = 0.07,
				}),

				 React.createElement("UICorner", {
					Name = "Corner",
					TopLeftRadius = UDim.new(0.4, 0),
					BottomLeftRadius = UDim.new(0.4, 0),
					TopRightRadius = UDim.new(0.4, 0),
					BottomRightRadius = UDim.new(0.4, 0),
					CornerRadius = UDim.new(0.4, 0),
				}),

				 React.createElement("Frame", {
					Name = "Exit",
					Active = true,
					BorderColor3 = Color3.new(),
					BackgroundColor3 = Color3.new(1, 1, 1),
					AnchorPoint = Vector2.new(1, 0.5),
					Selectable = true,
					BackgroundTransparency = 1,
					Position = UDim2.new(1, 0, 0.5, 0),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					BorderSizePixel = 0,
					Size = UDim2.new(0.09, 0, 0.09, 0),
				}, {
					 React.createElement("Frame", {
						Name = "Card",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.new(1, 0, 0),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BorderColor3 = Color3.new(),
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
					}, {
						 React.createElement("ImageLabel", {
							Name = "ImageLabel",
							ScaleType = Enum.ScaleType.Fit,
							BackgroundColor3 = Color3.new(1, 1, 1),
							AnchorPoint = Vector2.new(0.5, 0.5),
							Image = "rbxassetid://104491962001080",
							BackgroundTransparency = 1,
							Position = UDim2.new(0.5, 0, 0.5, 0),
							BorderColor3 = Color3.new(),
							BorderSizePixel = 0,
							Size = UDim2.new(0.55, 0, 0.55, 0),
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
						}),

						 React.createElement("UIStroke", {
							Name = "UIStroke",
							Thickness = 0.065,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.new(0.741, 0.0667, 0.0784),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						}),

						 React.createElement("UICorner", {
							Name = "UICorner",
							TopLeftRadius = UDim.new(0.3, 0),
							BottomLeftRadius = UDim.new(0.3, 0),
							TopRightRadius = UDim.new(0.3, 0),
							BottomRightRadius = UDim.new(0.3, 0),
							CornerRadius = UDim.new(0.3, 0),
						 }),
						 
						React.createElement(Button, { onClick = props.onExit }),
					}),
				}),
			}),

			 React.createElement("UIListLayout", {
				Name = "Layout",
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0, 8),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		}),

		 React.createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Height,
			AspectRatio = 0.792,
		}),

		 React.createElement("Frame", {
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(0.9, 0, 0.95, 0),
		}, {
			 React.createElement("CanvasGroup", {
				Name = "RevealClip",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderSizePixel = 0,
				Size = UDim2.new(1.04, 0, 1.03, 0),
			}, {
				 React.createElement(Card, {visible = props.visible}, {
					 React.createElement("Frame", {
						Name = "Outline",
						BackgroundTransparency = 1,
						ZIndex = 30,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
					}, {
						 React.createElement("UICorner", {
							Name = "Corner",
							TopLeftRadius = UDim.new(0.0351, 0),
							BottomLeftRadius = UDim.new(0.0351, 0),
							TopRightRadius = UDim.new(0.0351, 0),
							BottomRightRadius = UDim.new(0.0351, 0),
							CornerRadius = UDim.new(0.0351, 0),
						}),

						 React.createElement("UIStroke", {
							Name = "Stroke",
							Thickness = 0.008,
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.new(1, 1, 1),
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						}),
					}),

					 React.createElement("UIGradient", {
						Name = "UIGradient",
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.new()),
							ColorSequenceKeypoint.new(0.467, Color3.new(0.129, 0.133, 0.149)),
							ColorSequenceKeypoint.new(1, Color3.new(0.0824, 0.0902, 0.106))
						}),
						Rotation = 90,
					}),

					 React.createElement("CanvasGroup", {
						Name = "Surface",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BackgroundColor3 = Color3.new(),
						BorderSizePixel = 0,
						Size = UDim2.new(0.988, 0, 0.992, 0),
					}, {
						 React.createElement("UICorner", {
							Name = "Corner",
							TopLeftRadius = UDim.new(0.0296, 0),
							BottomLeftRadius = UDim.new(0.0296, 0),
							TopRightRadius = UDim.new(0.0296, 0),
							BottomRightRadius = UDim.new(0.0296, 0),
							CornerRadius = UDim.new(0.0296, 0),
						}),

						 React.createElement("Frame", {
							Name = "Artwork",
							BackgroundTransparency = 1,
							ClipsDescendants = true,
							BackgroundColor3 = Color3.new(),
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 1, 0),
						}, {
							 React.createElement("ImageLabel", {
								Name = "Image",
								ScaleType = Enum.ScaleType.Fit,
								ImageTransparency = 0.47,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Image = "rbxassetid://128015840496453",
								BackgroundTransparency = 1,
								Position = UDim2.new(0.5, 0, 0.5, 0),
								BackgroundColor3 = Color3.new(0.239, 0.251, 0.282),
								Size = UDim2.new(1, 0, 0.7, 0),
							}),

							 React.createElement("UICorner", {
								Name = "Corner",
								TopLeftRadius = UDim.new(0.0296, 0),
								BottomLeftRadius = UDim.new(0.0296, 0),
								TopRightRadius = UDim.new(0.0296, 0),
								BottomRightRadius = UDim.new(0.0296, 0),
								CornerRadius = UDim.new(0.0296, 0),
							}),
						}),
					}),

					 React.createElement("Frame", {
						Name = "VoprosOtvet",
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.new(1, 1, 1),
						BackgroundTransparency = 1,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BorderColor3 = Color3.new(),
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, 0),
					}, {
						 React.createElement("UIListLayout", {
							Name = "UIListLayout",
							Wraps = true,
							SortOrder = Enum.SortOrder.LayoutOrder,
							Padding = UDim.new(0.01, 0),
						}),

						 React.createElement("UIPadding", {
							Name = "UIPadding",
							PaddingTop = UDim.new(0.05, 0),
							PaddingBottom = UDim.new(0.05, 0),
							PaddingRight = UDim.new(0.05, 0),
							PaddingLeft = UDim.new(0.05, 0),
						}),

						 React.createElement("Frame", {
							Name = "Frame",
							BackgroundTransparency = 1,
							BackgroundColor3 = Color3.new(1, 1, 1),
							BorderColor3 = Color3.new(),
							BorderSizePixel = 0,
							Size = UDim2.new(1, 0, 0.1, 0),
						}, {
							 React.createElement("TextLabel", {
								Name = "Answer",
								TextWrapped = true,
								TextColor3 = Color3.new(1, 1, 1),
								BorderColor3 = Color3.new(),
								Text = "A: Otvet",
								BackgroundColor3 = Color3.new(1, 1, 1),
								BorderSizePixel = 0,
								TextScaled = true,
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Heavy,
									Enum.FontStyle.Normal
								),
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextTruncate = Enum.TextTruncate.AtEnd,
								TextSize = 21,
								Size = UDim2.new(1, 0, 0.5, 0),
							}),

							 React.createElement("UIListLayout", {
								Name = "UIListLayout",
								SortOrder = Enum.SortOrder.LayoutOrder,
								Padding = UDim.new(0.01, 0),
							}),

							 React.createElement("TextLabel", {
								Name = "Question",
								TextWrapped = true,
								TextColor3 = Color3.new(1, 1, 1),
								BorderColor3 = Color3.new(),
								Text = "Q: Vopros",
								BackgroundColor3 = Color3.new(1, 1, 1),
								BorderSizePixel = 0,
								TextScaled = true,
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextTruncate = Enum.TextTruncate.AtEnd,
								FontFace = Font.new(
									"rbxasset://fonts/families/GothamSSm.json",
									Enum.FontWeight.Medium,
									Enum.FontStyle.Italic
								),
								TextSize = 21,
								Size = UDim2.new(1, 0, 0.5, 0),
							}),
						}),
					}),

					 React.createElement("UICorner", {
						Name = "UICorner",
						TopLeftRadius = UDim.new(0.0351, 0),
						BottomLeftRadius = UDim.new(0.0351, 0),
						TopRightRadius = UDim.new(0.0351, 0),
						BottomRightRadius = UDim.new(0.0351, 0),
						CornerRadius = UDim.new(0.0351, 0),
					}),
				}),
			}),
		}),
	})
end

local function mountRoot()
	if self.faq.root then
		return
	end
	
	local folder = Instance.new("Folder")
	folder.Name = "FAQRoot"
	folder.Parent = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("ReactRoots")

	self.faq.folder = folder
	self.faq.root = ReactRoblox.createRoot(folder) 
end

local gui
local Visible = false

local function render()
	self.faq.root:render(ReactRoblox.createPortal(
		React.createElement(createFAQ, {
			opened = self.faq.opened,
			visible = Visible,
			onExit = function() self.onExit() end,
		}),
		gui
		))
end

function self.open()
	mountRoot()
	
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = playerGui:FindFirstChild("ReactFAQ")
	
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "ReactDeploy"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.Parent = playerGui
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		gui.DisplayOrder = 999
	end
	
	Visible = false
	
	self.faq.opened = true
	render()
	
	task.spawn(function()
		task.wait(0.22)
		Visible = true
		render()
	end)
end

function self.close()
	if not self.faq.root then
		return
	end
	
	self.faq.opened = false
	
	Visible = false
	
	render()
end

function self.delete()
	if not self.faq.root then
		return
	end

	self.faq.opened = false

	task.spawn(function()
		Visible = false
		render()

		task.wait((1 / closeSpring.frequency))

		if gui then
			gui.Enabled = false
		end
		
		pcall(function()
			self.faq.root:unmount()
			self.faq.root = nil
		end)

		if self.faq.folder then
			self.faq.folder:Destroy()
			self.faq.folder = nil
		end

		if gui then
			gui:Destroy()
			gui = nil
		end
	end)
end

return self