-- Riding gear (opt-in, `ride`): mounting puts on Carrot on a Stick and any item you name
-- (/meiobags ride <item>: riding gloves, Forever's biome trinkets); getting off puts back
-- what you wore. The game locks gear in combat, so a change then waits for combat to end.
-- What comes back is saved (db.rideBack[slot] = itemID, 0 = was empty), so a /reload while
-- mounted still restores. After a MeioSpecBars spec swap, its set is what comes back.
local _, ns = ...

ns.RIDE_BUILTIN = { [11122] = true } -- Carrot on a Stick
-- weapons left out: a swap there costs a swing timer and can't be undone in combat
local SLOTS = { INVTYPE_TRINKET = { 14, 13 }, INVTYPE_FINGER = { 12, 11 },
  INVTYPE_HAND = { 10 }, INVTYPE_FEET = { 8 }, INVTYPE_WAIST = { 6 }, INVTYPE_LEGS = { 7 }, INVTYPE_CHEST = { 5 },
  INVTYPE_ROBE = { 5 }, INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 },
  INVTYPE_CLOAK = { 15 }, INVTYPE_WRIST = { 9 } }

function ns.RideSlots(id)
  local loc = C_Item.GetItemInfoInstant and select(4, C_Item.GetItemInfoInstant(id))
  return loc and SLOTS[loc]
end

function ns.IsRideItem(id)
  return id ~= nil and (ns.RIDE_BUILTIN[id] or ns.db.rideItems[id]) == true
end

-- builtins first, then yours, each by ID
function ns.RideItems()
  local list = {}
  for id in pairs(ns.RIDE_BUILTIN) do list[#list + 1] = id end
  table.sort(list)
  local mine = {}
  for id in pairs(ns.db.rideItems) do
    if not ns.RIDE_BUILTIN[id] then mine[#mine + 1] = id end
  end
  table.sort(mine)
  for _, id in ipairs(mine) do list[#list + 1] = id end
  return list
end

local function Worn(slot) return GetInventoryItemID("player", slot) end

local function InBags(id)
  for bag = 0, ns.LastBag() do
    for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
      if C_Container.GetContainerItemID(bag, slot) == id then return true end
    end
  end
  return false
end

local function PutOn()
  local back = ns.db.rideBack
  local taken = {}
  for _, id in ipairs(ns.RideItems()) do
    local slots = ns.RideSlots(id)
    local wearing = false
    for _, slot in ipairs(slots or {}) do
      if Worn(slot) == id then wearing, taken[slot] = true, true end
    end
    if slots and not wearing and InBags(id) then
      for _, slot in ipairs(slots) do
        if not taken[slot] and not ns.IsRideItem(Worn(slot)) then
          if back[slot] == nil then back[slot] = Worn(slot) or 0 end
          taken[slot] = true
          ---@diagnostic disable-next-line: deprecated
          EquipItemByName(id, slot)
          break
        end
      end
    end
  end
end

-- a slot you changed while mounted (no riding item in it any more) is yours: left alone.
-- A slot that was empty keeps the riding item: taking gear off needs a free bag slot.
local function PutBack()
  local back = ns.db.rideBack
  for slot, prev in pairs(back) do
    if ns.IsRideItem(Worn(slot)) and prev ~= 0 and InBags(prev) then
      ---@diagnostic disable-next-line: deprecated
      EquipItemByName(prev, slot)
    end
    back[slot] = nil
  end
end

local pending
function ns.RideUpdate()
  if not ns.db then return end
  if ns.InCombat() or UnitIsDeadOrGhost("player") then
    pending = true
    return
  end
  pending = false
  if ns.db.ride and IsMounted() then
    PutOn()
  elseif next(ns.db.rideBack) then
    PutBack()
  end
end

local mounted
local function Check()
  local now = IsMounted() == true
  if now == mounted then return end
  mounted = now
  if ns.db and (ns.db.ride or next(ns.db.rideBack)) then ns.RideUpdate() end
end

ns.On("PLAYER_MOUNT_DISPLAY_CHANGED", function() C_Timer.After(0.2, Check) end)
-- clients without the mount event: the mount is an aura
ns.On("UNIT_AURA", function(unit) if unit == "player" then Check() end end)
ns.On("PLAYER_REGEN_ENABLED", function() if pending then ns.RideUpdate() end end)
ns.On("PLAYER_ENTERING_WORLD", function()
  C_Timer.After(2, function()
    mounted = nil
    Check()
  end)
end)

-- the spec's set may have replaced a riding item: that slot's new item is what comes back
ns.On("PLAYER_LOGIN", function()
  local bars = rawget(_G, "MeioSpecBars")
  if type(bars) ~= "table" or type(bars.OnSpecChanged) ~= "function" then return end
  bars.OnSpecChanged(function()
    C_Timer.After(1.5, function()
      if not ns.db then return end
      for slot in pairs(ns.db.rideBack) do
        if not ns.IsRideItem(Worn(slot)) then ns.db.rideBack[slot] = nil end
      end
      ns.RideUpdate()
    end)
  end)
end)
