-- One key deletes the cheapest junk item (a warlock's extra Soul Shards first, through
-- MeioShards when loaded), junk marked in Baganator, containers opened. Each feature file
-- registers its own events here.
local ADDON, ns = ...

local PREFIX = "|cffb090ffMeioBags:|r "
ns.SLASH = "/meiobags"
ns.GOLD, ns.MUTED, ns.GOOD, ns.BAD = "|cffffd100", "|cff999999", "|cff80ff80", "|cffff8080"
ns.SETTINGS_PATH = "Esc > Options > AddOns > MeioBags"
ns.KEY_PATH = "Esc > Options > Keybindings > AddOns > MeioBags"
ns.DEFAULTS = { shards = true, open = true, sell = true, quest = true, bagkey = false,
  columns = 10, scale = 1, bankopen = false, bankbybag = false, alttips = false,
  categoryview = false, unused = false, group = false, marklevel = false,
  markset = false, markboe = false, markupgrade = false, pack = true, questdone = false,
  ride = false, ahvalue = false }

function ns.Say(msg) print(PREFIX .. msg) end
function ns.Line(msg) print("  " .. msg) end
function ns.Cmd(text) return ns.GOLD .. text .. "|r" end
function ns.OnOff(on) return on and ns.GOOD .. "on|r" or ns.BAD .. "off|r" end
function ns.Plural(n) return n == 1 and "" or "s" end

-- MeioShards (optional) only trims for warlocks
function ns.HasMeioShards()
  return type(_G.MeioShards) == "table" and select(2, UnitClass("player")) == "WARLOCK"
end

function ns.KeyName()
  return ns.HasMeioShards() and "Delete extra Soul Shards, else the cheapest junk item"
    or "Delete the cheapest junk item"
end

function ns.LastBag() return NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4 end

-- The client refuses addon deletes in combat and under these AddOn restrictions (Warlock
-- Tools Forever saw ADDON_ACTION_BLOCKED from a key press in a dungeon). Map, set for a whole
-- dungeon visit, may allow it: Junk.lua tries and remembers a refusal until the next loading
-- screen.
local HARD = { "Combat", "Encounter", "ChallengeMode", "PvPMatch" }

local function Restricted(name)
  local kinds = Enum and Enum.AddOnRestrictionType
  local api = C_RestrictedActions and C_RestrictedActions.IsAddOnRestrictionActive
  if not (api and kinds and kinds[name]) then return false end
  return api(kinds[name]) == true
end

function ns.InCombat()
  if InCombatLockdown() then return true end
  local fighting = UnitAffectingCombat("player")
  if (issecretvalue and issecretvalue(fighting)) or fighting then return true end
  for _, name in ipairs(HARD) do
    if Restricted(name) then return true end
  end
  return false
end

function ns.MapRestricted() return Restricted("Map") end

-- one handler list per event, each in its own pcall so one feature's error can't stop the
-- others. Events this client doesn't have are skipped: RegisterEvent throws on them.
local frame = CreateFrame("Frame")
local handlers = {}
function ns.On(event, fn)
  if not handlers[event] then
    local valid = C_EventUtils and C_EventUtils.IsEventValid
    if valid and not valid(event) then return end
    if not pcall(frame.RegisterEvent, frame, event) then return end
    handlers[event] = {}
  end
  table.insert(handlers[event], fn)
end
frame:SetScript("OnEvent", function(_, event, ...)
  for _, fn in ipairs(handlers[event]) do
    local ok, err = pcall(fn, ...)
    if not ok then geterrorhandler()(err) end
  end
end)

ns.On("ADDON_LOADED", function(name)
  if name ~= ADDON then return end
  MeioBagsDB = MeioBagsDB or {}
  local db = MeioBagsDB
  for k, v in pairs(ns.DEFAULTS) do
    if db[k] == nil then db[k] = v end
  end
  -- itemID -> true: always junk / never junk, whatever the quality
  db.junk = db.junk or {}
  db.keep = db.keep or {}
  -- itemID -> questID handed in that named it (Quest.lua)
  db.leftover = db.leftover or {}
  -- "Name-Realm" -> saved bags, bank and gear (Alts.lua)
  db.chars = db.chars or {}
  -- the player's own categories, in order: { { name, search } } (Categories.lua)
  db.categories = db.categories or {}
  -- itemID -> true: when any are set, only these group (Categories.lua)
  db.groupItems = db.groupItems or {}
  -- itemID -> true: riding items besides the Carrot; slot -> itemID to put back (Ride.lua)
  db.rideItems = db.rideItems or {}
  db.rideBack = db.rideBack or {}
  ns.db = db
end)
