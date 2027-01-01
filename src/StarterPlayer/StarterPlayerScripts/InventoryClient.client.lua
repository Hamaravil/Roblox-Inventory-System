--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local itemConfig = require(ReplicatedStorage:WaitForChild("InventorySystem"):WaitForChild("ItemConfig"))
local remotes = ReplicatedStorage:WaitForChild("InventoryRemotes")
local request = remotes:WaitForChild("Request") :: RemoteFunction
local updated = remotes:WaitForChild("Updated") :: RemoteEvent

local gui = Instance.new("ScreenGui")
gui.Name = "InventoryGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.fromOffset(280, 300)
panel.Position = UDim2.new(1, -300, 0.5, -150)
panel.BackgroundColor3 = Color3.fromRGB(28, 31, 40)
panel.BorderSizePixel = 0
panel.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 38)
title.BackgroundTransparency = 1
title.Text = "Inventory"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 22
title.Font = Enum.Font.GothamBold
title.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Name = "Items"
list.Position = UDim2.fromOffset(10, 45)
list.Size = UDim2.new(1, -20, 1, -55)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.CanvasSize = UDim2.fromOffset(0, 0)
list.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local function render(inventory)
    for _, child in list:GetChildren() do
        if child:IsA("Frame") then child:Destroy() end
    end
    local rowCount = 0
    for itemId, amount in pairs(inventory or {}) do
        rowCount += 1
        local definition = itemConfig.Items[itemId]
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -6, 0, 38)
        row.BackgroundColor3 = Color3.fromRGB(44, 49, 61)
        row.BorderSizePixel = 0
        row.Parent = list

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -82, 1, 0)
        label.Position = UDim2.fromOffset(8, 0)
        label.BackgroundTransparency = 1
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextColor3 = Color3.new(1, 1, 1)
        label.TextSize = 14
        label.Font = Enum.Font.Gotham
        label.Text = string.format("%s  x%d", definition and definition.DisplayName or itemId, amount)
        label.Parent = row

        if definition and definition.Consumable then
            local useButton = Instance.new("TextButton")
            useButton.Size = UDim2.fromOffset(62, 28)
            useButton.Position = UDim2.new(1, -68, 0.5, -14)
            useButton.Text = "Use"
            useButton.TextSize = 13
            useButton.Font = Enum.Font.GothamBold
            useButton.Parent = row
            useButton.Activated:Connect(function()
                request:InvokeServer("Use", itemId)
            end)
        end
    end
    list.CanvasSize = UDim2.fromOffset(0, rowCount * 44)
end

local ok, data = request:InvokeServer("Get")
if ok then render(data) end
updated.OnClientEvent:Connect(render)
