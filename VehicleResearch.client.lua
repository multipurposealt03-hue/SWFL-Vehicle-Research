
--[[
    VEHICLE RESEARCH SCANNER
    Roblox Studio LocalScript
    For experiences you own or are authorised to test.

    Features:
    - Scans Workspace for visible Models
    - Search and filtering
    - Model metadata inspection
    - Refresh button
    - Mobile-friendly draggable interface

    Read-only: does not modify game objects.
]]

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Remove previous interface
local previous = playerGui:FindFirstChild("VehicleResearchGui")
if previous then
    previous:Destroy()
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "VehicleResearchGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 420)
main.Position = UDim2.new(0.5, -175, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(24, 28, 36)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius =
    UDim.new(0, 10)

-- Header
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 35)
title.Position = UDim2.fromOffset(10, 5)
title.BackgroundTransparency = 1
title.Text = "VEHICLE RESEARCH"
title.TextColor3 = Color3.fromRGB(240, 245, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

-- Search
local search = Instance.new("TextBox")
search.Size = UDim2.new(1, -105, 0, 34)
search.Position = UDim2.fromOffset(10, 45)
search.PlaceholderText = "Search models..."
search.Text = ""
search.ClearTextOnFocus = false
search.BackgroundColor3 = Color3.fromRGB(40, 46, 57)
search.TextColor3 = Color3.new(1, 1, 1)
search.Font = Enum.Font.Gotham
search.TextSize = 13
search.Parent = main

Instance.new("UICorner", search).CornerRadius =
    UDim.new(0, 6)

-- Refresh
local refresh = Instance.new("TextButton")
refresh.Size = UDim2.fromOffset(85, 34)
refresh.Position = UDim2.new(1, -95, 0, 45)
refresh.Text = "REFRESH"
refresh.BackgroundColor3 = Color3.fromRGB(45, 105, 175)
refresh.TextColor3 = Color3.new(1, 1, 1)
refresh.Font = Enum.Font.GothamBold
refresh.TextSize = 11
refresh.Parent = main

Instance.new("UICorner", refresh).CornerRadius =
    UDim.new(0, 6)

-- Status
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 22)
status.Position = UDim2.fromOffset(10, 83)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(170, 185, 205)
status.Text = "Initializing..."
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

-- Results
local results = Instance.new("ScrollingFrame")
results.Size = UDim2.new(1, -20, 0, 190)
results.Position = UDim2.fromOffset(10, 110)
results.BackgroundColor3 = Color3.fromRGB(17, 20, 27)
results.BorderSizePixel = 0
results.ScrollBarThickness = 5
results.AutomaticCanvasSize = Enum.AutomaticSize.Y
results.CanvasSize = UDim2.new()
results.Parent = main

Instance.new("UICorner", results).CornerRadius =
    UDim.new(0, 6)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.Parent = results

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 6)
padding.PaddingLeft = UDim.new(0, 6)
padding.PaddingRight = UDim.new(0, 6)
padding.Parent = results

-- Details
local details = Instance.new("TextLabel")
details.Size = UDim2.new(1, -20, 0, 105)
details.Position = UDim2.fromOffset(10, 310)
details.BackgroundColor3 = Color3.fromRGB(17, 20, 27)
details.TextColor3 = Color3.fromRGB(225, 232, 242)
details.Text = "Select a model to inspect."
details.TextWrapped = true
details.TextXAlignment = Enum.TextXAlignment.Left
details.TextYAlignment = Enum.TextYAlignment.Top
details.Font = Enum.Font.Code
details.TextSize = 11
details.Parent = main

Instance.new("UICorner", details).CornerRadius =
    UDim.new(0, 6)

local detailPadding = Instance.new("UIPadding")
detailPadding.PaddingTop = UDim.new(0, 8)
detailPadding.PaddingLeft = UDim.new(0, 8)
detailPadding.Parent = details

-- Scanner
local models = {}

local function inspect(model)
    if not model or not model.Parent then
        return
    end

    local ok, path = pcall(function()
        return model:GetFullName()
    end)

    if not ok then
        path = "Unavailable"
    end

    details.Text = string.format(
        "NAME: %s\nCLASS: %s\nPATH: %s\nDESCENDANTS: %d\nPRIMARY PART: %s",
        model.Name,
        model.ClassName,
        path,
        #model:GetDescendants(),
        model.PrimaryPart and model.PrimaryPart.Name or "None"
    )
end

local function clearRows()
    for _, item in ipairs(results:GetChildren()) do
        if item:IsA("TextButton") then
            item:Destroy()
        end
    end
end

local function render()
    clearRows()

    local query = string.lower(search.Text)
    local count = 0

    for _, model in ipairs(models) do
        if model.Parent and
            string.find(string.lower(model.Name), query, 1, true) then

            count += 1

            local row = Instance.new("TextButton")
            row.Size = UDim2.new(1, -2, 0, 38)
            row.BackgroundColor3 = Color3.fromRGB(38, 44, 55)
            row.TextColor3 = Color3.new(1, 1, 1)
            row.Font = Enum.Font.Gotham
            row.TextSize = 12
            row.TextXAlignment = Enum.TextXAlignment.Left
            row.TextTruncate = Enum.TextTruncate.AtEnd
            row.Text = "  " .. model.Name
            row.Parent = results

            Instance.new("UICorner", row).CornerRadius =
                UDim.new(0, 5)

            row.Activated:Connect(function()
                inspect(model)
            end)
        end
    end

    status.Text = count .. " visible models found"
end

local function scan()
    table.clear(models)

    for _, object in ipairs(workspace:GetDescendants()) do
        if object:IsA("Model") then
            table.insert(models, object)
        end
    end

    render()
end

search:GetPropertyChangedSignal("Text"):Connect(render)
refresh.Activated:Connect(scan)

-- Draggable interface (mouse and touch)
local dragging = false
local dragStart
local startPosition

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

main.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

main.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = false
    end
end)

scan()
