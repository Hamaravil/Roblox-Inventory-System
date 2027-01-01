--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("InventorySystem"):WaitForChild("ItemConfig"))

local InventoryService = {}
local inventories: {[Player]: {[string]: number}} = {}
local changedEvent = Instance.new("BindableEvent")
InventoryService.Changed = changedEvent.Event

local function snapshot(player: Player): {[string]: number}
    local copy = {}
    for itemId, amount in pairs(inventories[player] or {}) do
        copy[itemId] = amount
    end
    return copy
end

local function countSlots(inventory: {[string]: number}): number
    local count = 0
    for _, amount in pairs(inventory) do
        if amount > 0 then count += 1 end
    end
    return count
end

function InventoryService.Init(player: Player)
    inventories[player] = inventories[player] or {}
end

function InventoryService.Get(player: Player): {[string]: number}
    return snapshot(player)
end

function InventoryService.Add(player: Player, itemId: string, amount: number): (boolean, string?)
    InventoryService.Init(player)
    local definition = Config.Items[itemId]
    if not definition then return false, "Unknown item ID" end
    if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount % 1 ~= 0 or amount > 1000 then
        return false, "Amount must be a whole number between 1 and 1000"
    end

    local inventory = inventories[player]
    local current = inventory[itemId] or 0
    if current == 0 and countSlots(inventory) >= Config.MaxSlots then
        return false, "Inventory is full"
    end
    if current + amount > definition.MaxStack then
        return false, "Stack limit exceeded"
    end

    inventory[itemId] = current + amount
    changedEvent:Fire(player, snapshot(player))
    return true
end

function InventoryService.Remove(player: Player, itemId: string, amount: number): (boolean, string?)
    local inventory = inventories[player]
    local current = inventory and inventory[itemId]
    if not current then return false, "Item not found" end
    if type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount % 1 ~= 0 or amount > current then
        return false, "Invalid amount"
    end

    local remaining = current - amount
    if remaining == 0 then
        inventory[itemId] = nil
    else
        inventory[itemId] = remaining
    end
    changedEvent:Fire(player, snapshot(player))
    return true
end

function InventoryService.Use(player: Player, itemId: string): (boolean, string?)
    local definition = Config.Items[itemId]
    if not definition or definition.Consumable ~= true then
        return false, "This item cannot be used"
    end
    local inventory = inventories[player]
    if not inventory or (inventory[itemId] or 0) < 1 then
        return false, "You do not own this item"
    end

    if itemId == "SmallHealthPotion" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return false, "Character is not alive"
        end
        if humanoid.Health >= humanoid.MaxHealth then
            return false, "Health is already full"
        end
        humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + (definition.HealAmount or 0))
    else
        return false, "No server effect is configured for this item"
    end

    return InventoryService.Remove(player, itemId, 1)
end

function InventoryService.RemovePlayer(player: Player)
    inventories[player] = nil
end

return InventoryService
