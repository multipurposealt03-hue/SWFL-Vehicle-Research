-- LocalScript -> put in StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local buyRemote = ReplicatedStorage:WaitForChild("BuyCar")
local cash = player:WaitForChild("leaderstats"):WaitForChild("Cash")
local owned = player:WaitForChild("OwnedCars")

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

local function make(className, props, parent)
	local obj = Instance.new(className)
	for key, value in props do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local DARK = Color3.fromRGB(30, 30, 36)
local ROW = Color3.fromRGB(48, 48, 58)
local GREEN = Color3.fromRGB(40, 160, 80)
local GREY = Color3.fromRGB(95, 95, 100)
local WHITE = Color3.new(1, 1, 1)

local function textProps(props)
	props.TextColor3 = WHITE
	props.Font = Enum.Font.GothamBold
	props.TextScaled = true
	return props
end

local gui = make("ScreenGui", { Name = "CarShop", ResetOnSpawn = false }, player:WaitForChild("PlayerGui"))

local toggle = make("TextButton", textProps({
	Text = "Cars", BackgroundColor3 = GREEN,
	Size = UDim2.fromOffset(90, 40), Position = UDim2.new(0, 10, 0.5, -20),
}), gui)

local window = make("Frame", {
	Visible = false, BackgroundColor3 = DARK,
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.6, 0.7),
}, gui)

local header = make("TextLabel", textProps({
	BackgroundTransparency = 1, Size = UDim2.new(1, -50, 0, 36), Position = UDim2.fromOffset(10, 4),
}), window)

local close = make("TextButton", textProps({
	Text = "X", BackgroundColor3 = Color3.fromRGB(180, 60, 60),
	Size = UDim2.fromOffset(36, 36), Position = UDim2.new(1, -40, 0, 4),
}), window)

local list = make("ScrollingFrame", {
	BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.fromOffset(8, 48), Size = UDim2.new(1, -16, 1, -56),
	CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, window)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.Name }, list)

toggle.Activated:Connect(function() window.Visible = not window.Visible end)
close.Activated:Connect(function() window.Visible = false end)

local function updateHeader()
	header.Text = "Car Shop  |  Cash: $" .. cash.Value
end
cash.Changed:Connect(updateHeader)
updateHeader()

local rows = {}

local function addCar(car)
	if rows[car] then return end

	local row = make("Frame", {
		Name = car.Name, BackgroundColor3 = ROW, Size = UDim2.new(1, -12, 0, 50),
	}, list)
	rows[car] = row

	make("TextLabel", textProps({
		Text = car.Name, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.new(0, 8, 0, 12), Size = UDim2.new(0.45, -8, 0, 26),
	}), row)

	local priceLabel = make("TextLabel", textProps({
		BackgroundTransparency = 1,
		Position = UDim2.new(0.45, 0, 0, 12), Size = UDim2.new(0.25, 0, 0, 26),
	}), row)

	local buy = make("TextButton", textProps({
		Position = UDim2.new(0.72, 0, 0, 8), Size = UDim2.new(0.28, -8, 0, 34),
	}), row)

	local function refresh()
		local price = getPrice(car)
		local isOwned = owned:FindFirstChild(car.Name) ~= nil
		priceLabel.Text = type(price) == "number" and ("$" .. price) or "No price"
		buy.Text = isOwned and "Owned" or "Buy"
		buy.BackgroundColor3 = (isOwned or type(price) ~= "number") and GREY or GREEN
	end

	car.AttributeChanged:Connect(refresh)
	owned.ChildAdded:Connect(refresh)
	refresh()

	buy.Activated:Connect(function()
		if buy.Text ~= "Buy" then return end
		buy.Text = "..."
		local ok, message = buyRemote:InvokeServer(car)
		if not ok then
			buy.Text = message
			task.wait(1.5)
		end
		refresh()
	end)
end

local function check(obj)
	-- a seat may load after its model, so check the models above it too
	while obj and obj ~= ReplicatedStorage do
		if isCar(obj) then addCar(obj) end
		obj = obj.Parent
	end
end

ReplicatedStorage.DescendantAdded:Connect(check)
ReplicatedStorage.DescendantRemoving:Connect(function(car)
	if rows[car] then
		rows[car]:Destroy()
		rows[car] = nil
	end
end)
for _, obj in ReplicatedStorage:GetDescendants() do
	check(obj)
end
