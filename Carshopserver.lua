-- Script -> put in ServerScriptService
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local STARTING_CASH = 50000 -- change for your game


-- Finds cars anywhere in ReplicatedStorage: a top-level Model with a VehicleSeat
local function isCar(obj)
	return obj:IsA("Model") and not obj.Parent:IsA("Model")
		and obj:FindFirstChildWhichIsA("VehicleSeat", true) ~= nil
end

-- Reads an existing price: attribute or value named Price or Cost
local function getPrice(car)
	for _, name in { "Price", "Cost" } do
		local value = car:GetAttribute(name)
		if value == nil then
			local child = car:FindFirstChild(name, true)
			if child and child:IsA("ValueBase") then value = child.Value end
		end
		if tonumber(value) then return tonumber(value) end
	end
	return nil
end

local buyRemote = Instance.new("RemoteFunction")
buyRemote.Name = "BuyCar"
buyRemote.Parent = ReplicatedStorage

local function getOrCreate(parent, className, name)
	local obj = parent:FindFirstChild(name)
	if not obj then
		obj = Instance.new(className)
		obj.Name = name
		obj.Parent = parent
	end
	return obj
end

local function setup(player)
	local stats = getOrCreate(player, "Folder", "leaderstats")
	if not stats:FindFirstChild("Cash") then
		local cash = Instance.new("IntValue")
		cash.Name = "Cash"
		cash.Value = STARTING_CASH
		cash.Parent = stats
	end
	getOrCreate(player, "Folder", "OwnedCars")
end

Players.PlayerAdded:Connect(setup)
for _, player in Players:GetPlayers() do
	setup(player)
end

-- The server looks up the price itself, so the client can't fake it
buyRemote.OnServerInvoke = function(player, car)
	if typeof(car) ~= "Instance" or not car:IsDescendantOf(ReplicatedStorage) or not isCar(car) then
		return false, "Invalid car"
	end

	local carName = car.Name
	local price = getPrice(car)
	if not price or price < 0 or price % 1 ~= 0 then return false, "Not for sale" end

	local stats = player:FindFirstChild("leaderstats")
	local cash = stats and stats:FindFirstChild("Cash")
	local owned = player:FindFirstChild("OwnedCars")
	if not (cash and owned) then return false, "Still loading" end

	if owned:FindFirstChild(carName) then return false, "Already owned" end
	if cash.Value < price then return false, "Not enough cash" end

	cash.Value -= price
	local record = Instance.new("BoolValue")
	record.Name = carName
	record.Value = true
	record.Parent = owned

	return true, "Purchased"
end
