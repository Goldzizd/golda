local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Assets = ReplicatedStorage:WaitForChild("Assets")

local Shop = Assets:WaitForChild("Inventory")
local Remotes = ReplicatedStorage:WaitForChild("RemoteEvents")

local Purchase = Remotes:WaitForChild("Purchase")
local SelectAsset = Remotes:WaitForChild("Spawn")

local React = require(Packages:WaitForChild("React"))
local ReactRoblox = require(Packages:WaitForChild("ReactRoblox"))
local ReactRipple = require(Packages:WaitForChild("ReactRipple"))
local PlayerStateClient = require(Packages:WaitForChild("PlayerStateClient"))
local Promise = require(Packages:WaitForChild("Promise"))

local useSpring = ReactRipple.useSpring

local self = {}

self.inv = {
	root = nil,
	folder = nil,
	opened = false,
}

local spring = {
	dampingRatio = 1,
	frequency = 0.8,
}

local btnSpring = {
	dampingRatio = 1,
	frequency = 2,
}

local scaleSpring = {
	dampingRatio = 0.6,
	frequency = 2,
}

local closeSpring = {
	dampingRatio = 1,
	frequency = 1.5,
}

local closeSpring2 = {
	dampingRatio = 1,
	frequency = 10,
}

local cardSpring = {
	dampingRatio = 0.7,
	frequency = 2.2,
}

local cardSpring2 = {
	dampingRatio = 0.7,
	frequency = 8,
}

local bounceSpring = {
	dampingRatio = 0.55,
	frequency = 2.6,
}

local fadeSpring = {
	dampingRatio = 1,
	frequency = 3,
}

local function GetGuiType(props)
	local instance = props.Instance
	local priceValue = instance:FindFirstChild("Price")
	local robuxFlag = instance:FindFirstChild("Robux")

	local price = priceValue and priceValue.Value or 0
	local hasRobux = robuxFlag ~= nil and robuxFlag.Value == true

	if not props.Locked then
		return "unlocked"
	end

	if hasRobux and price > 0 then
		return "dual"
	elseif hasRobux then
		return "robux"
	elseif price > 0 then
		return "coins"
	end

	return "unknown"
end

local function getItems()
	return Promise.new(function(resolve, reject)
		local items = {}
		local inventory = PlayerStateClient.Get("Inventory") or {}
		local shop = Shop:GetChildren()

		if #shop == 0 then
			return reject("no items")
		end

		for _, itemVal in ipairs(shop) do
			if itemVal:IsA("RayValue") then
				local itemName = itemVal.Name
				local isOwned = inventory[itemName] == true
				local classValue = itemVal:FindFirstChild("Class")

				table.insert(items, {
					Name = itemName,
					Locked = not isOwned,
					Instance = itemVal,
					Class = classValue and classValue.Value or "Other",
				})
			end
		end

		resolve(items)
	end)
end

self.getItems = getItems
self.GetGuiType = GetGuiType

local function Selector(props)
	local hoverScale, hoverSpring = useSpring(1, scaleSpring)
	local busy, setBusy = React.useState(false)
	local locallyOwned, setLocallyOwned = React.useState(not props.Locked)

	local Colors = {
		Coins = Color3.fromRGB(112, 231, 142),
		Robux = Color3.fromRGB(255, 186, 11),
		Select = Color3.fromRGB(112, 231, 142),
	}

	local function onEnter()
		hoverSpring:setGoal(1.2)
	end

	local function onLeave()
		hoverSpring:setGoal(1)
	end

	local function onDown()
		hoverSpring:setGoal(0.95)
	end

	local function onUp()
		hoverSpring:setGoal(1)
	end

	React.useEffect(function()
		setLocallyOwned(not props.Locked)
	end, { props.Locked })

	local uiType = locallyOwned and "unlocked" or GetGuiType(props)
	local itemName = props.Instance.Name

	local function doPurchase(currency)
		if busy then
			return
		end

		setBusy(true)

		task.spawn(function()
			local ok, result = pcall(function()
				return Purchase:InvokeServer(itemName, currency)
			end)

			if ok and result then
				setLocallyOwned(true)

				if props.OnPurchased then
					props.OnPurchased(itemName)
				end
			end

			setBusy(false)
		end)
	end

	local function doSelect()
		if busy then
			return
		end

		setBusy(true)

		task.spawn(function()
			local ok, result = pcall(function()
				return SelectAsset:InvokeServer(itemName)
			end)

			if ok and props.OnSelected then
				props.OnSelected(itemName, result)
			end

			setBusy(false)
		end)
	end

	local function button(config)
		local strokeTransparency, strokeSpring = useSpring(1, btnSpring)

		return React.createElement("Frame", {
			Name = config.Name or "Frame",
			BackgroundColor3 = config.Color,
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			LayoutOrder = config.LayoutOrder or 1,
			Size = UDim2.new(0.55, 0, 0.55, 0),
		}, {
			React.createElement("Frame", {
				Name = "Stroke2",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.05,
					Color = config.Color,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				}),

				React.createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(0.25, 0),
				}),
			}),

			React.createElement("TextLabel", {
				Name = "TextLabel",
				TextWrapped = true,
				BackgroundColor3 = Color3.new(1, 1, 1),
				TextColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(),
				Text = config.Text,
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextScaled = true,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				TextYAlignment = Enum.TextYAlignment.Bottom,
				TextSize = 14,
				Size = UDim2.new(1, 0, 0.65, 0),
			}, {
				React.createElement("UIStroke", {
					Name = "UIStroke",
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Transparency = 0.55,
					Thickness = 0.1,
				}),
			}),

			React.createElement("Frame", {
				Name = "Stroke",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.08,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Color = Color3.new(1, 1, 1),
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				}),

				React.createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(0.25, 0),
				}),
			}),

			React.createElement("UICorner", {
				Name = "UICorner",
				CornerRadius = UDim.new(0.25, 0),
			}),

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
				BackgroundColor3 = Color3.new(0.5, 0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderSizePixel = 0,
				TextSize = 14,
				Size = UDim2.new(1, 0, 1, 0),
				Interactable = not busy,
				[React.Event.MouseEnter] = onEnter,
				[React.Event.MouseLeave] = onLeave,
				[React.Event.MouseButton1Down] = onDown,
				[React.Event.MouseButton1Up] = onUp,
				[React.Event.MouseButton1Click] = config.OnClick,
			}),
		})
	end

	local children = {
		React.createElement("UIListLayout", {
			Name = "UIListLayout",
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.1, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	if uiType == "unlocked" then
		children.SelectBtn = button({
			Name = "Select",
			Color = Colors.Select,
			Text = "Select",
			LayoutOrder = 1,
			OnClick = doSelect,
		})
	elseif uiType == "coins" then
		children.CoinsBtn = button({
			Name = "Coins",
			Color = Colors.Coins,
			Text = " " .. tostring(props.Instance.Price.Value),
			LayoutOrder = 1,
			OnClick = function() doPurchase("Coins") end,
		})
	elseif uiType == "robux" then
		children.RobuxBtn = button({
			Name = "Robux",
			Color = Colors.Robux,
			Text = " " .. tostring(props.Instance.Robux.Id.Value),
			LayoutOrder = 1,
			OnClick = function() doPurchase("Robux") end,
		})
	elseif uiType == "dual" then
		children.CoinsBtn = button({
			Name = "Coins",
			Color = Colors.Coins,
			Text = " " .. tostring(props.Instance.Price.Value),
			LayoutOrder = 1,
			OnClick = function() doPurchase("Coins") end,
		})
		children.RobuxBtn = button({
			Name = "Robux",
			Color = Colors.Robux,
			Text = " " .. tostring(props.Instance.Robux.Id.Value),
			LayoutOrder = 2,
			OnClick = function() doPurchase("Robux") end,
		})
	end

	local rootClass = "Frame"
	local extraProps = {}

	if props.GroupTransparency ~= nil then
		rootClass = "CanvasGroup"
		extraProps.GroupTransparency = props.GroupTransparency
	end

	local rootPosition = props.Position or UDim2.new(0.229, 0, 0.529, 0)
	if props.OffsetY then
		local basePos = rootPosition
		rootPosition = props.OffsetY:map(function(v)
			return basePos + UDim2.new(0, 0, v, 0)
		end)
	end

	local frameProps = {
		Name = "SelectOrBuy",
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = rootPosition,
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = props.Size or UDim2.new(0.328, 0, 0.302, 0),
	}

	for k, v in pairs(extraProps) do
		frameProps[k] = v
	end

	return React.createElement(rootClass, frameProps, children)
end

local function Selection(props)
	local offset, offsetSpring = useSpring(0.5, cardSpring2)
	local iconScale, iconScaleSpring = useSpring(0.85, cardSpring)
	local btnTransparency, btnTransSpring = useSpring(1, fadeSpring)
	local btnOffset, btnOffsetSpring = useSpring(0.06, bounceSpring)
	local groupTrans, sprngT = useSpring(0, closeSpring2)

	React.useEffect(function()
		if props.visible then
			offsetSpring:configure(cardSpring)
			offsetSpring:setGoal(0.1)

			iconScaleSpring:setGoal(1)

			task.delay(0.08, function()
				btnTransSpring:setGoal(0)
				btnOffsetSpring:setGoal(0)
			end)
			
			sprngT:setGoal(0)
		else
			offsetSpring:configure(closeSpring2)
			offsetSpring:setGoal(.5)
			
			sprngT:setGoal(1)

			iconScaleSpring:setGoal(0.85)
			btnTransSpring:setGoal(1)
			btnOffsetSpring:setGoal(0.06)		
		end
	end, { props.visible, props.item and props.item.Name })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, 1 + v, 0)
	end)

	local item = props.item
	local instance = item and item.Instance

	local iconId = ""
	if instance then
		iconId = instance:WaitForChild("IconId").Value
	end

	local cardChildren = {
	 	React.createElement("UIGradient", {
			Name = "UIGradient",
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(0.0314, 0.0353, 0.0431)),
				ColorSequenceKeypoint.new(1, Color3.new(0.149, 0.149, 0.149))
			}),
			Rotation = 90,
		}),
		
		React.createElement("UICorner", {
			Name = "UICorner",
			TopLeftRadius = UDim.new(0.2, 0),
			BottomLeftRadius = UDim.new(0.1, 0),
			TopRightRadius = UDim.new(0.2, 0),
			BottomRightRadius = UDim.new(0.1, 0),
		})
	}

	if item then
		cardChildren.Title = React.createElement("TextLabel", {
			Name = "Title",
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			TextColor3 = Color3.new(1, 1, 1),
			Text = item.Name,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			TextScaled = true,
			TextWrapped = true,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.new(0.229, 0, 0.129, 0),
			BorderColor3 = Color3.new(),
			TextSize = 14,
			Size = UDim2.new(0.771, 0, 0.141, 0),
		})
		
		cardChildren.Stroke = React.createElement("Frame", {
			Name = "Stroke",
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(0.98, 0, 0.9, 0),
		}, {
			React.createElement("UICorner", {
				Name = "UICorner",
				TopLeftRadius = UDim.new(0.2, 0),
				BottomLeftRadius = UDim.new(0.1, 0),
				TopRightRadius = UDim.new(0.2, 0),
				BottomRightRadius = UDim.new(0.1, 0),
			}),

			React.createElement("UIStroke", {
				Name = "UIStroke",
				Thickness = 0.01,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Color = Color3.new(1, 1, 1),
				BorderStrokePosition = Enum.BorderStrokePosition.Inner,
			}, {
				React.createElement("UIGradient", {
					Name = "UIGradient",
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.858, 1),
						NumberSequenceKeypoint.new(1, 1)
					}),
				}),
			}),
		})

		cardChildren.Item = React.createElement("Frame", {
			Name = "Item",
			ClipsDescendants = true,
			BorderColor3 = Color3.new(),
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.025, 0, 0.5, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BorderSizePixel = 0,
			Size = UDim2.new(0.2, 0, 0.2, 0),
		}, {
			React.createElement("Frame", {
				Name = "Card",
				BorderColor3 = Color3.new(),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
				BackgroundTransparency = 0.25,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BorderSizePixel = 0,
				Size = UDim2.new(0.9, 0, 0.9, 0),
			}, {
				React.createElement("UICorner", {
					Name = "Corner",
					CornerRadius = UDim.new(0.15, 0),
				}),

				React.createElement("Frame", {
					Name = "Outline",
					AnchorPoint = Vector2.new(0.5, 0.5),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					ZIndex = 30,
					BorderSizePixel = 0,
					Size = UDim2.new(0.9, 0, 0.9, 0),
				}, {
					React.createElement("UIStroke", {
						Name = "Stroke",
						Thickness = 0.02,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.new(1, 1, 1),
						StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					}),

					React.createElement("UICorner", {
						Name = "Corner",
						CornerRadius = UDim.new(0.1, 0),
					}),
				}),

				React.createElement("ImageLabel", {
					Name = "Icon",
					ScaleType = Enum.ScaleType.Crop,
					BackgroundColor3 = Color3.new(1, 1, 1),
					SizeConstraint = Enum.SizeConstraint.RelativeXX,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = iconId,
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Size = UDim2.new(0.9, 0, 0.9, 0),
				}),

				React.createElement("UIStroke", {
					Name = "UIStroke",
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Transparency = 0.9,
					Thickness = 0.02,
				}),

				React.createElement("UIShadow", {
					Name = "UIShadow",
					Transparency = 0.5,
					BlurRadius = UDim.new(0, 5),
				}),

				React.createElement("UIScale", {
					Name = "UIScale",
					Scale = iconScale,
				}),
			}),
		})

		cardChildren.SelectOrBuy = React.createElement(Selector, {
			Instance = instance,
			Locked = item.Locked,
			GroupTransparency = btnTransparency,
			OffsetY = btnOffset,
			OnPurchased = props.OnPurchased,
			OnSelected = props.OnSelected,
		})
	end

	return React.createElement("CanvasGroup", {
		Name = "Selection",
		ClipsDescendants = true,
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		GroupTransparency = groupTrans,
		Position = UDim2.new(0.5, 0, 1, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderColor3 = Color3.new(),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0.3, 0),
	}, {
		React.createElement("Frame", {
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.3,
			Position = position,
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 1, 0),
		}, cardChildren),
	})
end

local function InventoryItem(props)
	local offset, offsetSpring = useSpring(1, cardSpring)
	local strokeTransparency, strokeSpring = useSpring(1, btnSpring)

	React.useEffect(function()
		offsetSpring:setGoal(0)
	end, {})

	React.useEffect(function()
		strokeSpring:setGoal(props.Selected and 0 or 1)
	end, { props.Selected })

	local position = offset:map(function(v)
		return UDim2.new(0.5, 0, 0.5 + v * 0.4, 0)
	end)

	local transparency = offset:map(function(v)
		return v
	end)

	local instance = props.Instance
	local iconValue = instance and instance:FindFirstChild("IconId")
	local iconId = iconValue and iconValue.Value or ""

	local function onClick()
		if props.OnClick then
			props.OnClick(props.Name)
		end
	end

	return React.createElement("Frame", {
		Name = "Item",
		ClipsDescendants = true,
		BorderColor3 = Color3.new(),
		BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
		BackgroundTransparency = 1,
		SizeConstraint = Enum.SizeConstraint.RelativeXX,
		ZIndex = 100,
		BorderSizePixel = 0,
		Size = UDim2.new(0.13, 0, 0.13, 0),
	}, {
		React.createElement("Frame", {
			Name = "Card",
			BorderColor3 = Color3.new(),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.new(0.0314, 0.0353, 0.0431),
			BackgroundTransparency = transparency:map(function(t)
				return 0.25 + t * 0.75
			end),
			Position = position,
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
			BorderSizePixel = 0,
			Size = UDim2.new(0.9, 0, 0.9, 0),
		}, {
			React.createElement("Frame", {
				Name = "Outline",
				AnchorPoint = Vector2.new(0.5, 0.5),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ZIndex = 30,
				BorderSizePixel = 0,
				Size = UDim2.new(0.9, 0, 0.9, 0),
			}, {
				React.createElement("UICorner", {
					Name = "Corner",
					CornerRadius = UDim.new(0.1, 0),
				}),

				React.createElement("UIStroke", {
					Name = "Stroke",
					Thickness = 0.02,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.new(1, 1, 1),
					Transparency = strokeTransparency,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
				}),
			}),

			React.createElement("ImageLabel", {
				Name = "Icon",
				ScaleType = Enum.ScaleType.Crop,
				BackgroundColor3 = Color3.new(1, 1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Image = iconId,
				ImageTransparency = transparency,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(0.9, 0, 0.9, 0),
			}),

			React.createElement("UIStroke", {
				Name = "UIStroke",
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				Transparency = 0.9,
				Thickness = 0.02,
			}),

			React.createElement("UICorner", {
				Name = "Corner",
				CornerRadius = UDim.new(0.15, 0),
			}),

			React.createElement("TextButton", {
				Name = "Hitbox",
				FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
				Modal = true,
				BorderColor3 = Color3.new(1, 1, 1),
				Text = "",
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextTransparency = 1,
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				TextColor3 = Color3.new(),
				TextSize = 14,
				Size = UDim2.new(1, 0, 1, 0),
				[React.Event.MouseButton1Click] = onClick,
			}),

			Owned = not props.Locked and React.createElement("TextLabel", {
				Name = "Owned",
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				TextColor3 = Color3.new(1, 1, 1),
				BorderColor3 = Color3.new(),
				Text = props.Name,
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				TextTransparency = transparency,
				Position = UDim2.new(0.5, 0, -0.025, 0),
				TextWrapped = true,
				ZIndex = 31,
				TextScaled = true,
				Size = UDim2.new(1, 0, 0.15, 0),
			}, {
				React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.1,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				}),
			}) or nil,

			React.createElement("UIShadow", {
				Name = "UIShadow",
				Transparency = 0.5,
				BlurRadius = UDim.new(0, 5),
			}),
		}),
	})
end

local function Header(props)
	local titleTransparency, titleSpring = useSpring(1, fadeSpring)
	local exitTransparency, exitSpring = useSpring(1, fadeSpring)
	local exitScale, exitScaleSpring = useSpring(1, scaleSpring)

	React.useEffect(function()
		if props.visible then
			task.delay(0.05, function()
				titleSpring:setGoal(0)
			end)
			task.delay(0.15, function()
				exitSpring:setGoal(0)
			end)
		else
			titleSpring:setGoal(1)
			exitSpring:setGoal(1)
		end
	end, { props.visible })

	local function onExitEnter()
		exitScaleSpring:setGoal(1.15)
	end

	local function onExitLeave()
		exitScaleSpring:setGoal(1)
	end

	local function onExitDown()
		exitScaleSpring:setGoal(0.9)
	end

	local function onExitUp()
		exitScaleSpring:setGoal(1)
	end

	local function onExitClick()
		if props.onExit then
			props.onExit()
		end
	end

	return React.createElement("Frame", {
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
			Size = UDim2.new(0.025, 0, 0.025, 0),
			LayoutOrder = 1,
		}, {
			React.createElement("Frame", {
				Name = "Card",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 0, 0),
				BackgroundTransparency = exitTransparency,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 1, 0),
			}, {
				React.createElement("UIScale", {
					Name = "UIScale",
					Scale = exitScale,
				}),

				React.createElement("ImageLabel", {
					Name = "ImageLabel",
					ScaleType = Enum.ScaleType.Fit,
					BackgroundColor3 = Color3.new(1, 1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Image = "rbxassetid://104491962001080",
					ImageTransparency = exitTransparency,
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					BorderColor3 = Color3.new(),
					BorderSizePixel = 0,
					Size = UDim2.new(0.55, 0, 0.55, 0),
				}),

				React.createElement("UIStroke", {
					Name = "UIStroke",
					Thickness = 0.065,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.new(0.741, 0.0667, 0.0784),
					Transparency = exitTransparency,
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					BorderStrokePosition = Enum.BorderStrokePosition.Inner,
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
					[React.Event.MouseEnter] = onExitEnter,
					[React.Event.MouseLeave] = onExitLeave,
					[React.Event.MouseButton1Down] = onExitDown,
					[React.Event.MouseButton1Up] = onExitUp,
					[React.Event.MouseButton1Click] = onExitClick,
				}),

				React.createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(0.3, 0),
				}),
			}),
		}),

		React.createElement("UIListLayout", {
			Name = "UIListLayout",
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.01, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),

		React.createElement("TextLabel", {
			Name = "Title",
			FontFace = Font.new(
				"rbxasset://fonts/families/Montserrat.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			TextColor3 = Color3.new(1, 1, 1),
			TextTransparency = titleTransparency,
			Text = "Inventory",
			BackgroundColor3 = Color3.new(1, 1, 1),
			AnchorPoint = Vector2.new(0.5, 1),
			TextSize = 32,
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 1, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			TextWrapped = true,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(1, 0, 0.4, 0),
		}, {
			UIStroke = React.createElement("UIStroke", {
				Name = "UIStroke",
				Thickness = 0.1,
				Transparency = 0.85,
				StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
				LineJoinMode = Enum.LineJoinMode.Bevel,
			}),
		}),
	})
end

local function createInventory(props)
	local itemsChildren = {
		React.createElement("UIListLayout", {
			Name = "UIListLayout",
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0.01, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			Wraps = true,
		}),

		React.createElement("UIPadding", {
			Name = "UIPadding",
			PaddingTop = UDim.new(0.01, 0),
			PaddingBottom = UDim.new(0.01, 0),
			PaddingLeft = UDim.new(0.025, 0),
			PaddingRight = UDim.new(0.025, 0),
		}),
	}

	local itemStates = props.itemStates or {}

	for name, state in pairs(itemStates) do
		if state.visible then
			itemsChildren[name] = React.createElement(InventoryItem, {
				Name = name,
				Instance = state.instance,
				Locked = state.locked,
				Class = state.class,
				Selected = props.selectedItem == name,
				OnClick = props.onItemClick,
			})
		end
	end

	local selectedState = props.selectedItem and itemStates[props.selectedItem]
	local selectionItem = selectedState and {
		Name = props.selectedItem,
		Instance = selectedState.instance,
		Locked = selectedState.locked,
		Class = selectedState.class,
	}

	return React.createElement("Frame", {
		Name = "Inventory",
		Visible = true,
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BorderColor3 = Color3.new(),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
	}, {
		React.createElement(Header, {
			visible = props.opened,
			onExit = props.onExit,
		}),

		React.createElement("Frame", {
			Name = "Container",
			AnchorPoint = Vector2.new(0.5, 0.7),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.7, 0),
			BorderColor3 = Color3.new(),
			BorderSizePixel = 0,
			Size = UDim2.new(0.85, 0, 0.85, 0),
		}, {
			React.createElement("Frame", {
				Name = "Inventory",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 0.23,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BorderColor3 = Color3.new(),
				BorderSizePixel = 0,
				Size = UDim2.new(0.7, 0, 1, 0),
			}, {
				React.createElement(Selection, {
					visible = props.selectedItem ~= nil,
					item = selectionItem,
					OnPurchased = props.onPurchased,
					OnSelected = props.onSelected,
				}),

				React.createElement("ScrollingFrame", {
					Name = "ScrollingFrame",
					ScrollBarImageColor3 = Color3.new(),
					Active = true,
					BorderColor3 = Color3.new(),
					ScrollBarThickness = 0,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.new(1, 1, 1),
				}, itemsChildren),

				React.createElement("UIGradient", {
					Name = "UIGradient",
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.new(0.0314, 0.0353, 0.0431)),
						ColorSequenceKeypoint.new(1, Color3.new(0.153, 0.173, 0.212))
					}),
					Rotation = -90,
				}),

				React.createElement("UICorner", {
					Name = "UICorner",
					CornerRadius = UDim.new(0.03, 0),
				}),

				React.createElement("UIShadow", {
					Name = "UIShadow",
					Transparency = 0.8,
					BlurRadius = UDim.new(0, 20),
				}),

				React.createElement("UIStroke", {
					Name = "UIStroke",
					StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize,
					Transparency = 0.9,
					Thickness = 0.005,
				}),
			}),
		}),

		React.createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectRatio = 1.75,
			AspectType = Enum.AspectType.ScaleWithParentSize,
		}),
	})
end

local function mountRoot()
	if self.inv.root then
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "Inventory"
	folder.Parent = Assets:WaitForChild("ReactRoots")

	self.inv.root = ReactRoblox.createRoot(folder)
	self.inv.folder = folder
end

local stagger = 0.22
local closeStagger = 0.02

local gui
local selectedItem = nil

local function render()
	self.inv.root:render(ReactRoblox.createPortal(
		React.createElement(createInventory, {
			opened = self.inv.opened,
			itemStates = self.itemStates,
			selectedItem = selectedItem,
			onExit = function()
				if self.onExit then
					self.onExit()
				end
			end,
			onItemClick = function(itemName)
				if selectedItem == itemName then
					selectedItem = nil
				else
					selectedItem = itemName
				end
				render()
			end,
			onPurchased = function(itemName)
				if self.itemStates and self.itemStates[itemName] then
					self.itemStates[itemName].locked = false
				end
				render()
			end,
			onSelected = function(itemName, result) end,
		}),
		gui
		))
end

function self.open()
	mountRoot()

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	gui = playerGui:FindFirstChild("ReactInventory")

	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name = "ReactDeploy"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true
		gui.Parent = playerGui
		gui.DisplayOrder = 1000
		gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	end

	selectedItem = nil
	self.inv.opened = true
	render()

	self.itemStates = {}

	getItems():andThen(function(items)
		task.spawn(function()
			for _, item in ipairs(items) do
				task.wait(stagger)

				self.itemStates[item.Name] = {
					visible = true,
					locked = item.Locked,
					instance = item.Instance,
					class = item.Class,
				}

				render()
			end
		end)
	end):catch(function(err)
		warn("cant load inventory...", err)
	end)
end

function self.delete()
	if not self.inv.root then
		return
	end

	self.inv.opened = false
	selectedItem = nil
	render()

	task.spawn(function()
		if self.itemStates then
			for i, v in pairs(self.itemStates) do
				task.wait(closeStagger)
				v.visible = false
				render()
			end
		end

		task.wait(1 / closeSpring.frequency)

		self.inv.root:unmount()
		self.inv.root = nil

		if self.inv.folder then
			self.inv.folder:Destroy()
			self.inv.folder = nil
		end

		if gui then
			gui:Destroy()
			gui = nil
		end
	end)
end

return self