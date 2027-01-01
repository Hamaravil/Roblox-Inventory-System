# Roblox Inventory System

A server-authoritative starter inventory with item definitions, stack limits, capacity checks, safe client requests, and a simple example UI.

## Features

- Item IDs are validated against a server-side item catalog.
- The client can request a snapshot or use a consumable, but cannot add items.
- Server scripts can add/remove items through `InventoryService`.
- Stack and slot limits are checked on the server.
- Example health potion is consumed and applied by the server.
- A small client UI displays the inventory.

## Install

1. In `ReplicatedStorage`, create a folder named `InventorySystem` and put `ItemConfig.lua` inside as a **ModuleScript**.
2. In `ServerScriptService`, create a folder named `InventorySystem` and put `InventoryService.lua` inside as a **ModuleScript**.
3. Put `InventoryServer.server.lua` directly in `ServerScriptService` as a **Script**.
4. Put `InventoryClient.client.lua` in `StarterPlayer → StarterPlayerScripts` as a **LocalScript**.
5. For a pickup or reward, call the server API from another server Script (example below).

## Add an item from a server script

```lua
local ServerScriptService = game:GetService("ServerScriptService")
local InventoryService = require(ServerScriptService.InventorySystem.InventoryService)

local added, reason = InventoryService.Add(player, "Wood", 3)
if not added then
    warn("Could not add item:", reason)
end
```

## Add your own items

Edit `ItemConfig.lua`. Each item needs a unique string ID, a display name, a maximum stack size, and optional consumable settings. Do not accept item names or quantities from the client as proof that a player owns an item.

## Persistence

This template keeps inventory in memory for the current server session. Connect it to a trusted server-side data system before using it in a live game. Do not save inventory from the LocalScript.
