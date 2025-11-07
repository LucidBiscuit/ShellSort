-- Initialize the saved variables table
ShellSortDB = ShellSortDB or {}
local excludedItems = ShellSortDB.excludedItems or {}
ShellSortDB.excludedItems = excludedItems

local function Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[ShellSort]:|r " .. msg)
end

local function GetItemName(bag, slot)
    local link = GetContainerItemLink(bag, slot)
    if link then
        return GetItemInfo(link)
    end
end

local function AltClickHandler(self, button)
    if button == "LeftButton" and IsAltKeyDown() then
        local bag = self:GetParent():GetID()
        local slot = self:GetID()
        local itemName = GetItemName(bag, slot)
        if itemName then
            if excludedItems[itemName] then
                excludedItems[itemName] = nil
                Print("Included back: " .. itemName)
            else
                excludedItems[itemName] = true
                Print("Excluded: " .. itemName)
            end
        end
        return true
    end
end

local function HookBagButtons()
    for bag = 0, 4 do
        local container = _G["ContainerFrame"..(bag + 1)]
        if container then
            for slot = 1, GetContainerNumSlots(bag) do
                local button = _G["ContainerFrame"..(bag + 1).."Item"..slot]
                if button and not button.ShellSortHooked then
                    button:HookScript("OnClick", AltClickHandler)
                    button.ShellSortHooked = true
                end
            end
        end
    end
end

local function ShellSort_Bags()
    local items = {}
    for bag = 0, 4 do
        for slot = 1, GetContainerNumSlots(bag) do
            local itemName = GetItemName(bag, slot)
            if itemName and not excludedItems[itemName] then
                table.insert(items, {bag = bag, slot = slot, name = itemName})
            end
        end
    end
    table.sort(items, function(a, b) return a.name < b.name end)

    local index = 1
    for bag = 0, 4 do
        for slot = 1, GetContainerNumSlots(bag) do
            local currentName = GetItemName(bag, slot)
            if currentName and not excludedItems[currentName] then
                local newItem = items[index]
                if newItem and newItem.name ~= currentName then
                    PickupContainerItem(newItem.bag, newItem.slot)
                    PickupContainerItem(bag, slot)
                end
                index = index + 1
            end
        end
    end

    Print("Sorting complete.")
end

SLASH_SHELLSORT1 = "/shellsort"
SlashCmdList["SHELLSORT"] = function(msg)
    local cmd = msg:lower()
    if cmd == "run" then
        ShellSort_Bags()
    elseif cmd == "list" then
        Print("Excluded items:")
        for name in pairs(excludedItems) do
            Print(" - " .. name)
        end
    else
        Print("Use Alt+LeftClick an item to toggle exclusion.")
        Print("/shellsort run - Sort your bags")
        Print("/shellsort list - Show excluded items")
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("BAG_UPDATE")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" or event == "BAG_UPDATE" then
        HookBagButtons()
    end
end)
