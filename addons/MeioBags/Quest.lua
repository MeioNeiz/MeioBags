-- Quest leftovers: quest items a quest you just handed in named (extra Gnoll Paws), once no
-- quest still in your log wants them. The log's own objectives say what a quest wants, plus
-- QuestieDB's items for log quests when it's loaded. Abandoning never marks (you may take the
-- quest again); a quest starter or an item a log quest names stays a quest item.
local _, ns = ...

local QUEST_CLASS = Enum and Enum.ItemClass and Enum.ItemClass.Questitem or 12

-- questID -> { names = {}, ids = {} }; kept after a quest leaves the log, as
-- QUEST_LOG_UPDATE can come before QUEST_TURNED_IN. inLog: the quests in the log now.
local seen, inLog = {}, {}

-- "Gnoll Paw: 3/8", "3/8 Gnoll Paw", "Gnoll Paw (Complete)" -> "Gnoll Paw"
local function ObjectiveItem(text)
  if type(text) ~= "string" then return nil end
  text = text:gsub("%s*%(.-%)%s*$", ""):gsub(":%s*%d+%s*/%s*%d+%s*$", "")
    :gsub("^%d+%s*/%s*%d+%s+", "")
  text = strtrim(text)
  return text ~= "" and text or nil
end

local function QuestID(i)
  local info = C_QuestLog.GetInfo(i)
  return info and not info.isHeader and info.questID or nil
end

local logItems

local function Snapshot()
  inLog, logItems = {}, nil
  for i = 1, (C_QuestLog.GetNumQuestLogEntries()) do
    local id = QuestID(i)
    if id and id ~= 0 then
      local want = { names = {}, ids = {} }
      for _, o in ipairs(C_QuestLog.GetQuestObjectives(id) or {}) do
        local name = o.type == "item" and ObjectiveItem(o.text)
        if name then want.names[name] = true end
      end
      local link = GetQuestLogSpecialItemInfo and GetQuestLogSpecialItemInfo(i)
      local special = link and C_Item.GetItemInfoInstant(link)
      if special then want.ids[special] = true end
      seen[id], inLog[id] = want, true
    end
  end
end

local function Named(want, itemID, name)
  return want.ids[itemID] or (name ~= nil and want.names[name]) or false
end

local function ItemName(itemID, link)
  return link and link:match("|h%[(.-)%]|h") or C_Item.GetItemNameByID(itemID)
end

local LogItems

-- an item no name is known for counts as wanted: never junk on a guess
function ns.QuestWants(itemID, link)
  if LogItems()[itemID] then return true end
  local name = ItemName(itemID, link)
  if not name then return true end
  for id in pairs(inLog) do
    if Named(seen[id], itemID, name) then return true end
  end
  return false
end

local function Starter(bag, slot)
  local q = bag and C_Container.GetContainerItemQuestInfo
    and C_Container.GetContainerItemQuestInfo(bag, slot)
  return q ~= nil and q.questID ~= nil
end

------------------------------------------------------------------------------ QuestieDB
-- Done quests (opt-in, `questdone`, needs QuestieDB): a quest item every quest of which you
-- have handed in, so also leftovers from before MeioBags was installed. Repeatable quests
-- never read as done, and a quest you can't take (class, faction) never completes: both keep
-- the item. An item QuestieDB names no quest for is left alone.
local CONTRACT = 4

-- kind: "Item" or "Quest"
local function QDB(kind)
  local lib = rawget(_G, "LibQuestieDB")
  if type(lib) ~= "table" or type(lib.RequireContract) ~= "function" then return nil end
  local ok, fits = pcall(lib.RequireContract, CONTRACT)
  local entity = ok and fits and lib[kind]
  return type(entity) == "table" and type(entity.Get) == "function" and entity or nil
end

function ns.HasQuestDB() return QDB("Item") ~= nil end

local function Field(entity, id, key)
  local ok, v = pcall(entity.Get, id, key)
  if not ok then return nil end
  if type(v) == "number" then return { v } end
  return type(v) == "table" and v or nil
end

-- Items QuestieDB says the log's quests need, which their log objectives may not name: the
-- item the quest giver handed you (a letter to deliver), items needed for it, objective items
-- and items a spell objective is cast with. Destroying such an item abandons the quest on
-- Forever, and an item's relatedQuests can miss the quest that gave it.
LogItems = function()
  if logItems then return logItems end
  logItems = {}
  local quest = QDB("Quest")
  if not quest then return logItems end
  local function Add(v)
    if type(v) == "number" and v > 0 then logItems[v] = true end
  end
  local function Each(list, at)
    for _, o in ipairs(type(list) == "table" and list or {}) do
      if type(o) == "table" then Add(o[at]) end
    end
  end
  for id in pairs(inLog) do
    for _, v in ipairs(Field(quest, id, "sourceItemId") or {}) do Add(v) end
    for _, v in ipairs(Field(quest, id, "requiredSourceItems") or {}) do Add(v) end
    local objectives = Field(quest, id, "objectives") or {}
    Each(objectives[3], 1)
    Each(objectives[6], 3)
  end
  return logItems
end

local doneCache = {}

local function AllDone(itemID)
  local cached = doneCache[itemID]
  if cached ~= nil then return cached end
  local item, done = QDB("Item"), false
  local isDone = C_QuestLog.IsQuestFlaggedCompleted
  if item and isDone then
    local quests = {}
    for _, key in ipairs({ "relatedQuests", "startQuest" }) do
      for _, q in ipairs(Field(item, itemID, key) or {}) do
        if type(q) == "number" and q > 0 then quests[#quests + 1] = q end
      end
    end
    done = #quests > 0
    for _, q in ipairs(quests) do
      if inLog[q] or not isDone(q) then
        done = false
        break
      end
    end
  end
  doneCache[itemID] = done
  return done
end

-- -> true for a quest item to treat as junk; bag and slot when known
function ns.IsLeftover(itemID, bag, slot)
  local db = ns.db
  if not db.quest then return false end
  if not db.leftover[itemID] then
    if not db.questdone then return false end
    if select(6, C_Item.GetItemInfoInstant(itemID)) ~= QUEST_CLASS then return false end
    if not AllDone(itemID) then return false end
  end
  if Starter(bag, slot) then return false end
  local info = bag and C_Container.GetContainerItemInfo(bag, slot)
  return not ns.QuestWants(itemID, info and info.hyperlink)
end

local function EachBagItem(fn)
  for bag = 0, ns.LastBag() do
    for slot = 1, C_Container.GetContainerNumSlots(bag) do
      local info = C_Container.GetContainerItemInfo(bag, slot)
      if info and info.itemID then fn(info, bag, slot) end
    end
  end
end

local function TurnedIn(questID)
  wipe(doneCache)
  local want = questID and seen[questID]
  inLog[questID], logItems = nil, nil
  if not want then return end
  local marked = false
  EachBagItem(function(info, bag, slot)
    local id = info.itemID
    local class = select(6, C_Item.GetItemInfoInstant(id))
    if class ~= QUEST_CLASS or Starter(bag, slot) then return end
    if Named(want, id, ItemName(id, info.hyperlink)) then
      ns.db.leftover[id] = questID
      marked = true
    end
  end)
  if marked then ns.RefreshBags() end
end

-- marks for items no longer in the bags go, once the bags have loaded
local pruned = false
local function Prune()
  if pruned then return end
  local have, any = {}, false
  EachBagItem(function(info)
    have[info.itemID] = true
    any = true
  end)
  if not any then return end
  pruned = true
  for id in pairs(ns.db.leftover) do
    if not have[id] then ns.db.leftover[id] = nil end
  end
end

------------------------------------------------------------------------------ tooltip
-- Quest items say whether we'd treat them as leftovers. "Still needed" only without
-- MeioQuests, whose own lines name the quest that wants it.
local issecret = issecretvalue or function() return false end

local function OwnerSlot(tooltip)
  local owner = tooltip:GetOwner()
  if not (owner and owner.GetBagID and owner.GetID) then return nil end
  local ok, bag = pcall(owner.GetBagID, owner)
  if not ok or type(bag) ~= "number" then return nil end
  return bag, owner:GetID()
end

local function MeioQuestsLoaded()
  return C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("MeioQuests") or false
end

local function TooltipLink(tooltip)
  local _, link = tooltip:GetItem()
  return type(link) == "string" and not issecret(link) and link or nil
end

local function OnItem(tooltip, data)
  local db = ns.db
  if not (db and db.quest) or tooltip:IsForbidden() then return end
  if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
  local id = data and data.id
  if id == nil or issecret(id) or type(id) ~= "number" or db.keep[id] then return end
  local bag, slot = OwnerSlot(tooltip)
  local value, color
  if ns.IsLeftover(id, bag, slot) then
    value, color = "leftover, no quest needs it", { 1, 0.5, 0.5 }
  elseif select(6, C_Item.GetItemInfoInstant(id)) == QUEST_CLASS and not MeioQuestsLoaded()
    and not Starter(bag, slot) and ns.QuestWants(id, TooltipLink(tooltip)) then
    value, color = "still needed", { 0.5, 1, 0.5 }
  end
  if not value then return end
  local L = NORMAL_FONT_COLOR
  tooltip:AddDoubleLine("Quest item", value, L.r, L.g, L.b, color[1], color[2], color[3])
  tooltip:Show()
end

ns.On("PLAYER_LOGIN", function()
  local item = Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and item then
    TooltipDataProcessor.AddTooltipPostCall(item, OnItem)
  end
end)

-- a quest picked up again wants its items again: Baganator's junk marks follow
ns.On("QUEST_LOG_UPDATE", function()
  Snapshot()
  wipe(doneCache)
  if next(ns.db.leftover) or ns.db.questdone then ns.RefreshBags() end
end)
ns.On("QUEST_TURNED_IN", TurnedIn)
ns.On("BAG_UPDATE_DELAYED", Prune)
