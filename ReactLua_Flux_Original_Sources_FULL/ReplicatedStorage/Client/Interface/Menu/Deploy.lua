local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local RemoteEvens = ReplicatedStorage:WaitForChild("RemoteEvents")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))
local Ripple = require(Packages:WaitForChild("Ripple"))

local useSpring = ReactRipple.useSpring

local spring = {
	dampingRatio = 1,
	frequency = 0.8,
}

local closeSpring = {
	dampingRatio = 1,
	frequency = 1.5,
}

local btnSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local self = {}

self.deploy = {
	root = nil,
	folder = nil,
}

local scaleSpring = {
	dampingRatio = 0.6,
	frequency = 2,
}

local function Button(props)
	local hoverScale, hoverSpring = useSpring(1, scaleSpring)
	local strokeTransparency, strokeSpring = useSpring(1, btnSpring)
	local volumeTween = Ripple.createTween(1, {
		easing = "sineOut",
		duration = 6,
		start = true,
	})
	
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
			props.onClick()
		end
		
		if canClick then
			local response = RemoteEvens:WaitForChild("ChooseTeam"):InvokeServer(props.Name)
			if response then
				canClick = false

				volumeTween:onChange(function(number)
					shared.Interface.Loading.track.Volume = number
				end)

				shared.Interface.Loading.loading.show("", 0.5)
				shared.Interface.Menu.delete()
				self.delete()

				task.spawn(function()
					while shared.Interface.Server:get("MapReload") == true do
						task.wait(0.1)
					end

					repeat
						task.wait(0.1)
					until shared.Data:WaitForChild("CurrentTeam").Value == props.Name
					
					task.delay(1.5, function()
						workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
						volumeTween:setGoal(0)
						shared.Interface.InterfaceBlur.set(false)
						shared.Interface.Loading.loading.hide(1)
					end)
				end)
			end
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

local springyTrans = {
	dampingRatio = 0.6,
	frequency = 1,
}

local function PlayersReveal(props)
	local offset, offsetSpring = useSpring(-0.06, spring)
	local groupTrans, groupTransSpring = useSpring(1, spring)

	React.useEffect(function()
		local activeSpring = props.visible and springyTrans or closeSpring
		offsetSpring:configure(activeSpring)
		groupTransSpring:configure(activeSpring)
		offsetSpring:setGoal(props.visible and 0 or -0.06)
		groupTransSpring:setGoal(props.visible and 0 or 1)
	end, { props.visible })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, -0.16 + v, 0)
	end)

	return React.createElement("CanvasGroup", {
		Name = "Players",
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
		BackgroundTransparency = 1,
		Position = position,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, props[React.Children] or props.children)
end

local function createDeploy(props)
	local titleTransparency, titleTransSpring = useSpring(1, spring)
	local titleStrokeTransparency, titleStrokeSpring = useSpring(1, spring)
	local titleOffset, titleOffsetSpring = useSpring(-0.15, spring)

	React.useEffect(function()
		local activeSpring = props.opened and spring or closeSpring
		local trans = props.opened and 0 or 1
		local strokeTrans = props.opened and 0.85 or 1
		local offset = props.opened and 0 or -0.15

		titleTransSpring:configure(activeSpring)
		titleStrokeSpring:configure(activeSpring)
		titleOffsetSpring:configure(activeSpring)

		titleTransSpring:setGoal(trans)
		titleStrokeSpring:setGoal(strokeTrans)
		titleOffsetSpring:setGoal(offset)
	end, { props.opened })

	local titlePosition = titleOffset:map(function(v)
		return UDim2.new(0.5, 0, 1 + v, 0)
	end)

	return React.createElement("Frame", {
		Name = "Teams",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BorderColor3 = Color3.new(),
		BackgroundColor3 = Color3.new(0.0275, 0.051, 0.0706),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		React.createElement("UIGradient", {
			Name = "UIGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(0.0235, 0.122, 0.165)),
				ColorSequenceKeypoint.new(0.48, Color3.new(0.0275, 0.051, 0.0706)),
				ColorSequenceKeypoint.new(1, Color3.new(0.0118, 0.0275, 0.0392))
			}),
			Rotation = 8,
		}),

		React.createElement("Frame", {
			Name = "Header",
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0.1, 0),
		}, {
			React.createElement("UIAspectRatioConstraint", {
				Name = "UIAspectRatioConstraint",
				AspectRatio = 17.2,
			}),

			React.createElement("Frame", {
				Name = "Exit",
				Active = true,
				BorderColor3 = Color3.new(),
				BackgroundColor3 = Color3.new(1, 1, 1),
				AnchorPoint = Vector2.new(0.7, 1),
				Selectable = true,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.65, 0, 1, 0),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BorderSizePixel = 0,
				Size = UDim2.new(0.03, 0, 0.03, 0),
			}, {
				React.createElement("Frame", {
					Name = "Card",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(1, 0, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BackgroundTransparency = titleTransparency,
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Size = UDim2.new(1, 0, 1, 0),
				}, {
					React.createElement("UIStroke", {
						Name = "UIStroke",
						Thickness = 0.065,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.new(0.741, 0.0667, 0.0784),
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						Transparency = titleTransparency,
					}),

					React.createElement("ImageLabel", {
						Name = "ImageLabel",
						ScaleType = Enum.ScaleType.Fit,
						BackgroundColor3 = Color3.new(1, 1, 1),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Image = "rbxassetid://104491962001080",
						BackgroundTransparency = 1,
						ImageTransparency = titleTransparency,
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BorderColor3 = Color3.new(),
						BorderSizePixel = 0,
						Size = UDim2.new(0.55, 0, 0.55, 0),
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

			React.createElement("TextLabel", {
				Name = "Title",
				TextWrapped = true,
				TextColor3 = Color3.new(1, 1, 1),
				Text = "Choose your Team",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				Position = titlePosition,
				TextTransparency = titleTransparency,
				BackgroundColor3 = Color3.new(1, 1, 1),
				FontFace = Font.new(
					"rbxasset://fonts/families/Montserrat.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				TextSize = 32,
				Size = UDim2.new(1, 0, 0.5, 0),
			}, {
				React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.1,
					Transparency = titleStrokeTransparency,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					LineJoinMode = Enum.LineJoinMode.Bevel,
				}),
			}),
		}),

		React.createElement("Frame", {
			Name = "Browser",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(0.0275, 0.051, 0.0706),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, {
			React.createElement("Frame", {
				Name = "Team_operators",
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0.25, 0, 0.6, 0),
			}, {
				React.createElement("Frame", {
					Name = "RevealClip",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BorderSizePixel = 0,
					Size = UDim2.new(1.04, 0, 1.03, 0),
				}, {
					React.createElement(Card, { visible = props.teamsVisible.Operators }, {
						React.createElement("Frame", {
							Name = "Card",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							BackgroundColor3 = Color3.new(1, 1, 1),
							BorderSizePixel = 0,
							Size = UDim2.new(0.961, 0, 0.971, 0),
						}, {
							React.createElement("UIGradient", {
								Name = "UIGradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.new(0.745, 0.761, 0.8)),
									ColorSequenceKeypoint.new(0.48, Color3.new(0.4, 0.416, 0.459)),
									ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.161, 0.188))
								}),
								Rotation = 90,
							}),


							React.createElement(Button, { showOutline = true, Name = "Operators" }),

							React.createElement("Frame", {
								Name = "BevelOverlay",
								BackgroundTransparency = 1,
								ZIndex = 29,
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
									Thickness = 0.00585,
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

							React.createElement("CanvasGroup", {
								Name = "Surface",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.new(0.5, 0, 0.5, 0),
								BackgroundColor3 = Color3.new(0.106, 0.11, 0.125),
								BorderSizePixel = 0,
								Size = UDim2.new(0.988, 0, 0.992, 0),
							}, {
								React.createElement("Frame", {
									Name = "Info",
									BackgroundColor3 = Color3.new(0.0706, 0.0745, 0.0902),
									Position = UDim2.new(0, 0, 0.691, 0),
									ZIndex = 3,
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.309, 0),
								}, {
									React.createElement("Frame", {
										Name = "Content",
										BackgroundTransparency = 1,
										Position = UDim2.new(0.0474, 0, 0.507, 0),
										ZIndex = 4,
										Size = UDim2.new(0.905, 0, 0.459, 0),
									}, {
										React.createElement("TextLabel", {
											Name = "Subtitle",
											LayoutOrder = 2,
											TextWrapped = true,
											TextColor3 = Color3.new(0.796, 0.796, 0.796),
											Text = "\"Description\"",
											BackgroundColor3 = Color3.new(1, 1, 1),
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Medium,
												Enum.FontStyle.Normal
											),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											TextYAlignment = Enum.TextYAlignment.Top,
											ZIndex = 4,
											TextSize = 16,
											Size = UDim2.new(1, 0, 0.552, 0),
										}),

										React.createElement("UIListLayout", {
											Name = "Layout",
											SortOrder = Enum.SortOrder.LayoutOrder,
											Padding = UDim.new(0.0448, 0),
										}),

										React.createElement("TextLabel", {
											Name = "Title",
											LayoutOrder = 1,
											TextWrapped = true,
											TextColor3 = Color3.new(1, 1, 1),
											Text = "Operators",
											BackgroundColor3 = Color3.new(1, 1, 1),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Heavy,
												Enum.FontStyle.Normal
											),
											ZIndex = 4,
											TextSize = 20,
											Size = UDim2.new(1, 0, 0.403, 0),
										}),
									}),

									React.createElement("UIGradient", {
										Name = "Gradient",
										Rotation = 90,
										Transparency = NumberSequence.new({
											NumberSequenceKeypoint.new(0, 1),
											NumberSequenceKeypoint.new(0.326, 0.12),
											NumberSequenceKeypoint.new(0.466, 0),
											NumberSequenceKeypoint.new(1, 0)
										}),
									}),
								}),

								React.createElement("Frame", {
									Name = "Artwork",
									BackgroundTransparency = 1,
									ClipsDescendants = true,
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.835, 0),
								}, {
									React.createElement("UICorner", {
										Name = "Corner",
										TopLeftRadius = UDim.new(0.0296, 0),
										BottomLeftRadius = UDim.new(0.0296, 0),
										TopRightRadius = UDim.new(0.0296, 0),
										BottomRightRadius = UDim.new(0.0296, 0),
										CornerRadius = UDim.new(0.0296, 0),
									}),

									React.createElement("ImageLabel", {
										Name = "Image",
										AnchorPoint = Vector2.new(0.5, 0.5),
										Image = "rbxassetid://102599409279013",
										BackgroundColor3 = Color3.new(0.239, 0.251, 0.282),
										Position = UDim2.new(0.5, 0, 0.5, 0),
										ScaleType = Enum.ScaleType.Crop,
										Size = UDim2.new(1, 0, 1, 0),
									}),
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

				React.createElement(PlayersReveal, { visible = props.teamsVisible.Operators }, {
						React.createElement("UIListLayout", {
						Name = "Layout",
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					React.createElement("Frame", {
						Name = "PlayerCount",
						LayoutOrder = 2,
						BackgroundTransparency = 0.25,
						BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
						ZIndex = 4,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0.38, 0),
					}, {
						React.createElement("UIStroke", {
							Name = "UIStroke",
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Transparency = 0.9,
							Thickness = 0.07,
						}),

						React.createElement("UIShadow", {
							Name = "UIShadow",
							Transparency = 0.5,
							BlurRadius = UDim.new(0, 20),
							Inset = true,
						}),

						React.createElement("TextLabel", {
							Name = "Label",
							FontFace = Font.new(
								"rbxassetid://11702779517",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							TextColor3 = Color3.new(1, 1, 1),
							Text = "0 Players",
							AnchorPoint = Vector2.new(0.5, 0.5),
							TextWrapped = true,
							BackgroundTransparency = 1,
							Position = UDim2.new(0.5, 0, 0.5, 0),
							TextScaled = true,
							ZIndex = 5,
							TextSize = 14,
							Size = UDim2.new(0.6, 0, 0.6, 0),
						}, {
							React.createElement("UIPadding", {
								Name = "Padding",
								PaddingRight = UDim.new(0, 10),
								PaddingLeft = UDim.new(0, 10),
							}),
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

						React.createElement("UICorner", {
							Name = "Corner",
							TopLeftRadius = UDim.new(0.4, 0),
							BottomLeftRadius = UDim.new(0.4, 0),
							TopRightRadius = UDim.new(0.4, 0),
							BottomRightRadius = UDim.new(0.4, 0),
							CornerRadius = UDim.new(0.4, 0),
						}),
					}),
				}),
			}),

			React.createElement("Frame", {
				Name = "Team_civillians",
				LayoutOrder = 2,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0.25, 0, 0.6, 0),
			}, {
				React.createElement(PlayersReveal, { visible = props.teamsVisible.Civillians }, {
						React.createElement("Frame", {
						Name = "PlayerCount",
						LayoutOrder = 2,
						BackgroundTransparency = 0.25,
						BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
						ZIndex = 4,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0.38, 0),
					}, {
						React.createElement("TextLabel", {
							Name = "Label",
							FontFace = Font.new(
								"rbxassetid://11702779517",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							TextColor3 = Color3.new(1, 1, 1),
							Text = "0 Players",
							AnchorPoint = Vector2.new(0.5, 0.5),
							TextWrapped = true,
							BackgroundTransparency = 1,
							Position = UDim2.new(0.5, 0, 0.5, 0),
							TextScaled = true,
							ZIndex = 5,
							TextSize = 14,
							Size = UDim2.new(0.6, 0, 0.6, 0),
						}, {
							React.createElement("UIPadding", {
								Name = "Padding",
								PaddingRight = UDim.new(0, 10),
								PaddingLeft = UDim.new(0, 10),
							}),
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

						React.createElement("UICorner", {
							Name = "Corner",
							TopLeftRadius = UDim.new(0.4, 0),
							BottomLeftRadius = UDim.new(0.4, 0),
							TopRightRadius = UDim.new(0.4, 0),
							BottomRightRadius = UDim.new(0.4, 0),
							CornerRadius = UDim.new(0.4, 0),
						}),

						React.createElement("UIStroke", {
							Name = "UIStroke",
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Transparency = 0.9,
							Thickness = 0.07,
						}),

						React.createElement("UIShadow", {
							Name = "UIShadow",
							Transparency = 0.5,
							BlurRadius = UDim.new(0, 20),
							Inset = true,
						}),
					}),

					React.createElement("UIListLayout", {
						Name = "Layout",
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				}),

				React.createElement("Frame", {
					Name = "RevealClip",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BorderSizePixel = 0,
					Size = UDim2.new(1.04, 0, 1.03, 0),
				}, {
					React.createElement(Card, { visible = props.teamsVisible.Civillians }, {
						React.createElement("Frame", {
							Name = "Card",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							BackgroundColor3 = Color3.new(1, 1, 1),
							BorderSizePixel = 0,
							Size = UDim2.new(0.961, 0, 0.971, 0),
						}, {

							React.createElement("UICorner", {
								Name = "UICorner",
								TopLeftRadius = UDim.new(0.0351, 0),
								BottomLeftRadius = UDim.new(0.0351, 0),
								TopRightRadius = UDim.new(0.0351, 0),
								BottomRightRadius = UDim.new(0.0351, 0),
								CornerRadius = UDim.new(0.0351, 0),
							}),

							React.createElement(Button, { showOutline = true, Name = "Civillians" }),

							React.createElement("UIGradient", {
								Name = "UIGradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.new(0.745, 0.761, 0.8)),
									ColorSequenceKeypoint.new(0.48, Color3.new(0.4, 0.416, 0.459)),
									ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.161, 0.188))
								}),
								Rotation = 90,
							}),

							React.createElement("CanvasGroup", {
								Name = "Surface",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.new(0.5, 0, 0.5, 0),
								BackgroundColor3 = Color3.new(0.106, 0.11, 0.125),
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
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.835, 0),
								}, {
									React.createElement("UICorner", {
										Name = "Corner",
										TopLeftRadius = UDim.new(0.0296, 0),
										BottomLeftRadius = UDim.new(0.0296, 0),
										TopRightRadius = UDim.new(0.0296, 0),
										BottomRightRadius = UDim.new(0.0296, 0),
										CornerRadius = UDim.new(0.0296, 0),
									}),

									React.createElement("ImageLabel", {
										Name = "Image",
										AnchorPoint = Vector2.new(0.5, 0.5),
										Image = "rbxassetid://102599409279013",
										BackgroundColor3 = Color3.new(0.239, 0.251, 0.282),
										Position = UDim2.new(0.5, 0, 0.5, 0),
										ScaleType = Enum.ScaleType.Crop,
										Size = UDim2.new(1, 0, 1, 0),
									}),
								}),

								React.createElement("Frame", {
									Name = "Info",
									BackgroundColor3 = Color3.new(0.0706, 0.0745, 0.0902),
									Position = UDim2.new(0, 0, 0.691, 0),
									ZIndex = 3,
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.309, 0),
								}, {
									React.createElement("Frame", {
										Name = "Content",
										BackgroundTransparency = 1,
										Position = UDim2.new(0.0474, 0, 0.507, 0),
										ZIndex = 4,
										Size = UDim2.new(0.905, 0, 0.459, 0),
									}, {
										React.createElement("UIListLayout", {
											Name = "Layout",
											SortOrder = Enum.SortOrder.LayoutOrder,
											Padding = UDim.new(0.0448, 0),
										}),

										React.createElement("TextLabel", {
											Name = "Subtitle",
											LayoutOrder = 2,
											TextWrapped = true,
											TextColor3 = Color3.new(0.796, 0.796, 0.796),
											Text = "\"Description\"",
											BackgroundColor3 = Color3.new(1, 1, 1),
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Medium,
												Enum.FontStyle.Normal
											),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											TextYAlignment = Enum.TextYAlignment.Top,
											ZIndex = 4,
											TextSize = 16,
											Size = UDim2.new(1, 0, 0.552, 0),
										}),

										React.createElement("TextLabel", {
											Name = "Title",
											LayoutOrder = 1,
											TextWrapped = true,
											TextColor3 = Color3.new(1, 1, 1),
											Text = "Civillians",
											BackgroundColor3 = Color3.new(1, 1, 1),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Heavy,
												Enum.FontStyle.Normal
											),
											ZIndex = 4,
											TextSize = 20,
											Size = UDim2.new(1, 0, 0.403, 0),
										}),
									}),

									React.createElement("UIGradient", {
										Name = "Gradient",
										Rotation = 90,
										Transparency = NumberSequence.new({
											NumberSequenceKeypoint.new(0, 1),
											NumberSequenceKeypoint.new(0.326, 0.12),
											NumberSequenceKeypoint.new(0.466, 0),
											NumberSequenceKeypoint.new(1, 0)
										}),
									}),
								}),
							}),

							React.createElement("Frame", {
								Name = "BevelOverlay",
								BackgroundTransparency = 1,
								ZIndex = 29,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 1, 0),
							}, {
								React.createElement("UIStroke", {
									Name = "Stroke",
									Thickness = 0.00585,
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

								React.createElement("UICorner", {
									Name = "Corner",
									TopLeftRadius = UDim.new(0.0351, 0),
									BottomLeftRadius = UDim.new(0.0351, 0),
									TopRightRadius = UDim.new(0.0351, 0),
									BottomRightRadius = UDim.new(0.0351, 0),
									CornerRadius = UDim.new(0.0351, 0),
								}),
							}),
						}),
					}),
				}),
			}),

			React.createElement("Frame", {
				Name = "Team_defenders",
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.new(0.25, 0, 0.6, 0),
			}, {
				React.createElement(PlayersReveal, { visible = props.teamsVisible.Defenders }, {
					React.createElement("Frame", {
						Name = "PlayerCount",
						LayoutOrder = 2,
						BackgroundTransparency = 0.25,
						BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
						ZIndex = 4,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 0.38, 0),
					}, {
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

						React.createElement("UIShadow", {
							Name = "UIShadow",
							Transparency = 0.5,
							BlurRadius = UDim.new(0, 20),
							Inset = true,
						}),

						React.createElement("UICorner", {
							Name = "Corner",
							TopLeftRadius = UDim.new(0.4, 0),
							BottomLeftRadius = UDim.new(0.4, 0),
							TopRightRadius = UDim.new(0.4, 0),
							BottomRightRadius = UDim.new(0.4, 0),
							CornerRadius = UDim.new(0.4, 0),
						}),

						React.createElement("TextLabel", {
							Name = "Label",
							FontFace = Font.new(
								"rbxassetid://11702779517",
								Enum.FontWeight.Bold,
								Enum.FontStyle.Normal
							),
							TextColor3 = Color3.new(1, 1, 1),
							Text = "0 Players",
							AnchorPoint = Vector2.new(0.5, 0.5),
							TextWrapped = true,
							BackgroundTransparency = 1,
							Position = UDim2.new(0.5, 0, 0.5, 0),
							TextScaled = true,
							ZIndex = 5,
							TextSize = 14,
							Size = UDim2.new(0.6, 0, 0.6, 0),
						}, {
							React.createElement("UIPadding", {
								Name = "Padding",
								PaddingRight = UDim.new(0, 10),
								PaddingLeft = UDim.new(0, 10),
							}),
						}),

						React.createElement("UIStroke", {
							Name = "UIStroke",
							StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
							Transparency = 0.9,
							Thickness = 0.07,
						}),
					}),

					React.createElement("UIListLayout", {
						Name = "Layout",
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, 8),
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
				}),

				React.createElement("Frame", {
					Name = "RevealClip",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BorderSizePixel = 0,
					Size = UDim2.new(1.04, 0, 1.03, 0),
				}, {
					React.createElement(Card, { visible = props.teamsVisible.Defenders }, {
						React.createElement("Frame", {
							Name = "Card",
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.new(0.5, 0, 0.5, 0),
							BackgroundColor3 = Color3.new(1, 1, 1),
							BorderSizePixel = 0,
							Size = UDim2.new(0.961, 0, 0.971, 0),
						}, {
							React.createElement("CanvasGroup", {
								Name = "Surface",
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.new(0.5, 0, 0.5, 0),
								BackgroundColor3 = Color3.new(0.106, 0.11, 0.125),
								BorderSizePixel = 0,
								Size = UDim2.new(0.988, 0, 0.992, 0),
							}, {
								React.createElement("Frame", {
									Name = "Artwork",
									BackgroundTransparency = 1,
									ClipsDescendants = true,
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.835, 0),
								}, {
									React.createElement("UICorner", {
										Name = "Corner",
										TopLeftRadius = UDim.new(0.0296, 0),
										BottomLeftRadius = UDim.new(0.0296, 0),
										TopRightRadius = UDim.new(0.0296, 0),
										BottomRightRadius = UDim.new(0.0296, 0),
										CornerRadius = UDim.new(0.0296, 0),
									}),

									React.createElement("ImageLabel", {
										Name = "Image",
										AnchorPoint = Vector2.new(0.5, 0.5),
										Image = "rbxassetid://102599409279013",
										BackgroundColor3 = Color3.new(0.239, 0.251, 0.282),
										Position = UDim2.new(0.5, 0, 0.5, 0),
										ScaleType = Enum.ScaleType.Crop,
										Size = UDim2.new(1, 0, 1, 0),
									}),
								}),

								React.createElement("UICorner", {
									Name = "Corner",
									TopLeftRadius = UDim.new(0.0296, 0),
									BottomLeftRadius = UDim.new(0.0296, 0),
									TopRightRadius = UDim.new(0.0296, 0),
									BottomRightRadius = UDim.new(0.0296, 0),
									CornerRadius = UDim.new(0.0296, 0),
								}),

								React.createElement("Frame", {
									Name = "Info",
									BackgroundColor3 = Color3.new(0.0706, 0.0745, 0.0902),
									Position = UDim2.new(0, 0, 0.691, 0),
									ZIndex = 3,
									BorderSizePixel = 0,
									Size = UDim2.new(1, 0, 0.309, 0),
								}, {
									React.createElement("UIGradient", {
										Name = "Gradient",
										Rotation = 90,
										Transparency = NumberSequence.new({
											NumberSequenceKeypoint.new(0, 1),
											NumberSequenceKeypoint.new(0.326, 0.12),
											NumberSequenceKeypoint.new(0.466, 0),
											NumberSequenceKeypoint.new(1, 0)
										}),
									}),

									React.createElement("Frame", {
										Name = "Content",
										BackgroundTransparency = 1,
										Position = UDim2.new(0.0474, 0, 0.507, 0),
										ZIndex = 4,
										Size = UDim2.new(0.905, 0, 0.459, 0),
									}, {
										React.createElement("TextLabel", {
											Name = "Subtitle",
											LayoutOrder = 2,
											TextWrapped = true,
											TextColor3 = Color3.new(0.796, 0.796, 0.796),
											Text = "\"Description\"",
											BackgroundColor3 = Color3.new(1, 1, 1),
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Medium,
												Enum.FontStyle.Normal
											),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											TextYAlignment = Enum.TextYAlignment.Top,
											ZIndex = 4,
											TextSize = 16,
											Size = UDim2.new(1, 0, 0.552, 0),
										}),

										React.createElement("TextLabel", {
											Name = "Title",
											LayoutOrder = 1,
											TextWrapped = true,
											TextColor3 = Color3.new(1, 1, 1),
											Text = "Defenders",
											BackgroundColor3 = Color3.new(1, 1, 1),
											BackgroundTransparency = 1,
											TextTruncate = Enum.TextTruncate.AtEnd,
											FontFace = Font.new(
												"rbxasset://fonts/families/Montserrat.json",
												Enum.FontWeight.Heavy,
												Enum.FontStyle.Normal
											),
											ZIndex = 4,
											TextSize = 20,
											Size = UDim2.new(1, 0, 0.403, 0),
										}),

										React.createElement("UIListLayout", {
											Name = "Layout",
											SortOrder = Enum.SortOrder.LayoutOrder,
											Padding = UDim.new(0.0448, 0),
										}),
									}),
								}),
							}),

							React.createElement("UIGradient", {
								Name = "UIGradient",
								Color = ColorSequence.new({
									ColorSequenceKeypoint.new(0, Color3.new(0.745, 0.761, 0.8)),
									ColorSequenceKeypoint.new(0.48, Color3.new(0.4, 0.416, 0.459)),
									ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.161, 0.188))
								}),
								Rotation = 90,
							}),

							React.createElement(Button, { showOutline = true , Name = "Defenders" }),


							React.createElement("Frame", {
								Name = "BevelOverlay",
								BackgroundTransparency = 1,
								ZIndex = 29,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 1, 0),
							}, {
								React.createElement("UIStroke", {
									Name = "Stroke",
									Thickness = 0.00585,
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

								React.createElement("UICorner", {
									Name = "Corner",
									TopLeftRadius = UDim.new(0.0351, 0),
									BottomLeftRadius = UDim.new(0.0351, 0),
									TopRightRadius = UDim.new(0.0351, 0),
									BottomRightRadius = UDim.new(0.0351, 0),
									CornerRadius = UDim.new(0.0351, 0),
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
			}),

			React.createElement("UIAspectRatioConstraint", {
				Name = "UIAspectRatioConstraint",
				AspectRatio = 1.72,
			}),

			React.createElement("UIListLayout", {
				Name = "UIListLayout",
				VerticalAlignment = Enum.VerticalAlignment.Center,
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.01, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		}),
	})
end

local function mountRoot()
	if self.deploy.root then
		return
	end
	
	local folder = Instance.new("Folder")
	folder.Name = "DeployRoot"
	folder.Parent = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("ReactRoots")
	
	self.deploy.folder = folder
	self.deploy.root = ReactRoblox.createRoot(folder)
end

local teamsOrder = {"Operators", "Civillians", "Defenders"}
local stagger = 0.22
local closeStagger = 0.02

local deployGui
local teamsVisible = {Operators = false, Civillians = false, Defenders = false}

local function render()
	self.deploy.root:render(ReactRoblox.createPortal(
		React.createElement(createDeploy, {
			opened = self.deploy.opened,
			teamsVisible = teamsVisible,
			onExit = function() self.onExit() end,
		}),
		deployGui
	))
end

function self.open()
	mountRoot()

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	deployGui = playerGui:FindFirstChild("ReactDeploy")

	if not deployGui then
		deployGui = Instance.new("ScreenGui")
		deployGui.Name = "ReactDeploy"
		deployGui.ResetOnSpawn = false
		deployGui.IgnoreGuiInset = true
		deployGui.Parent = playerGui
		deployGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		deployGui.DisplayOrder = 999
	end

	teamsVisible = {Operators = false, Civillians = false, Defenders = false}

	self.deploy.opened = true
	render()

	task.spawn(function()
		for _, name in ipairs(teamsOrder) do
			task.wait(stagger)
			teamsVisible[name] = true
			render()
		end
	end)
end

function self.close()
	if not self.deploy.root then
		return
	end

	self.deploy.opened = false

	task.spawn(function()
		for i = #teamsOrder, 1, -1 do
			teamsVisible[teamsOrder[i]] = false
			render()
			task.wait(closeStagger)
		end
	end)
end

function self.delete()
	if not self.deploy.root then
		return
	end

	self.deploy.opened = false

	task.spawn(function()
		for i = #teamsOrder, 1, -1 do
			teamsVisible[teamsOrder[i]] = false
			render()
			task.wait(closeStagger)
		end

		task.wait(1 / closeSpring.frequency)

		self.deploy.root:unmount()
		self.deploy.root = nil

		if self.deploy.folder then
			self.deploy.folder:Destroy()
			self.deploy.folder = nil
		end

		if deployGui then
			deployGui:Destroy()
			deployGui = nil
		end
	end)
end

return self