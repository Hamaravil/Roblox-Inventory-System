--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local InventoryService = require(ServerScriptService:WaitForChild("InventorySystem"):WaitForChild("InventoryService"))
local folder = ReplicatedStorage:FindFirstChild("InventoryRemotes") or Instance.new("Folder")
folder.Name = "InventoryRemotes"
folder.Parent = ReplicatedStorage

local request = folder:FindFirstChild("Request") or Instance.new("RemoteFunction")
request.Name = "Request"
request.Parent = folder
local updated = folder:FindFirstChild("Updated") or Instance.new("RemoteEvent")
updated.Name = "Updated"
updated.Parent = folder

local lastRequest: {[Player]: number} = {}
local REQUEST_COOLDOWN = 0.2

InventoryService.Changed:Connect(function(player, data)
    if player.Parent == Players then
        updated:FireClient(player, data)
    end
end)

Players.PlayerAdded:Connect(InventoryService.Init)
Players.PlayerRemoving:Connect(function(player)
    InventoryService.RemovePlayer(player)
    lastRequest[player] = nil
end)
for _, player in Players:GetPlayers() do InventoryService.Init(player) end

request.OnServerInvoke = function(player: Player, action: any, itemId: any)
    local now = os.clock()
    if lastRequest[player] and now - lastRequest[player] < REQUEST_COOLDOWN then
        return false, "Please slow down"
    end
    lastRequest[player] = now

    if action == "Get" then
        return true, InventoryService.Get(player)
    elseif action == "Use" and type(itemId) == "string" and #itemId <= 50 then
        local ok, reason = InventoryService.Use(player, itemId)
        return ok, reason or InventoryService.Get(player)
    end
    return false, "Unsupported request"
end
