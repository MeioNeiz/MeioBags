-- Options panel (Esc > Options > AddOns > MeioBags), slash commands and the public API
local _, ns = ...

local category
local settings = {}

local function Register(key, name, kind)
  local setting = Settings.RegisterAddOnSetting(category, "MEIOBAGS_" .. key:upper(), key,
    ns.db, kind or Settings.VarType.Boolean, name, ns.DEFAULTS[key])
  settings[key] = setting
  return setting
end

local function Checkbox(key, name, tip) Settings.CreateCheckbox(category, Register(key, name), tip) end

local function Slider(key, name, min, max, step, format, tip, changed)
  local setting = Register(key, name, Settings.VarType.Number)
  local options = Settings.CreateSliderOptions(min, max, step)
  if MinimalSliderWithSteppersMixin then
    options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, format)
  end
  Settings.CreateSlider(category, setting, options, tip)
  if setting.SetValueChangedCallback then setting:SetValueChangedCallback(changed) end
end

local function Header(layout, title, tip)
  if CreateSettingsListSectionHeaderInitializer then
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(title, tip))
  end
end

local function RegisterSettings()
  if not (Settings and Settings.RegisterVerticalLayoutCategory) then return end
  local layout
  category, layout = Settings.RegisterVerticalLayoutCategory("MeioBags")
  Header(layout, "Delete key", "One item per press, only when you press the key ("
    .. ns.KEY_PATH .. "), click the button below or type /meiobags delete. Junk: grey items, "
    .. "plus /meiobags junk <item> and quest leftovers, minus /meiobags keep <item>. Never in "
    .. "combat, never other quest items, never a stack that sells for more than " .. GetMoneyString(ns.MAX_VALUE, true)
    .. ". Junk goes first from a bag your loot can use (not the reagent bag, soul bag or "
    .. "quiver, unless the loot goes there); with the loot window open, it then loots. "
    .. "Baganator marks the same junk when its junk plugin is MeioBags.")
  if ns.HasMeioShards() then
    Checkbox("shards", "Shards first", "A press first deletes the Soul Shards MeioShards "
      .. "counts as extra (above its cap, or loose with a full soul bag). Only once none are "
      .. "left does it delete junk. /meiobags shards on||off does the same.")
  end
  Checkbox("quest", "Quest leftovers", "Quest items left over when you hand a quest in "
    .. "(extra Gnoll Paws) count as junk, unless a quest still in your log wants them. They "
    .. "sell for nothing, so the key deletes them first. Abandoned quests never count. "
    .. "/meiobags quest on||off does the same.")
  if ns.HasQuestDB() then
    Checkbox("questdone", "Done quests", "Also quest items every quest of which you have "
      .. "handed in, by Questie's database, so leftovers from before MeioBags too. Repeatable "
      .. "quests keep their items. Off by default. /meiobags questdone on||off does the same.")
  end
  if ns.HasMeioUses() then
    Checkbox("unused", "Unused materials", "Trade goods MeioUses says no recipe or quest "
      .. "uses (it says \"Safe to sell\" on them) count as junk: sold at vendors, and the key "
      .. "may delete them. Off by default. /meiobags unused on||off does the same.")
  end
  if ns.PriceSource() then
    Checkbox("ahvalue", "Auction value", "Junk an auction sale nets more for (after the 5% "
      .. "cut) than a vendor pays is valued at that: the key deletes it later, never over "
      .. GetMoneyString(ns.MAX_VALUE, true) .. ", and vendors don't get it. Never bound items or "
      .. "Self-Found characters. "
      .. "Prices from " .. ns.PriceSource() .. ". Off by default. /meiobags ahvalue on||off "
      .. "does the same.")
    if settings.ahvalue.SetValueChangedCallback then
      settings.ahvalue:SetValueChangedCallback(function() ns.RefreshBags() end)
    end
  end
  if CreateSettingsButtonInitializer then
    layout:AddInitializer(CreateSettingsButtonInitializer("Cheapest junk", "Delete now",
      function() ns.DeleteJunk() end, "Deletes the junk stack that sells for least (same as "
      .. "/meiobags delete)." .. (ns.HasMeioShards() and " Soul Shards are left alone." or ""),
      true))
  end
  Header(layout, "Vendors", "Opening a vendor sells all your junk (the same junk as the "
    .. "key, at any value" .. (ns.PriceSource() and ", but not what Auction value keeps" or "")
    .. "). Hold Shift while opening to skip it.")
  Checkbox("sell", "Sell junk", "Sells your junk when you open a vendor. Turns FlareUI's Sell "
    .. "Junk off, which sells only grey items, kept ones too. /meiobags sell on||off does the "
    .. "same.")
  Header(layout, "Riding", "Gear you only want on while mounted.")
  Checkbox("ride", "Riding gear", "Mounting puts on Carrot on a Stick and the items you add "
    .. "with /meiobags ride <item> (riding gloves, a biome trinket) from your bags; getting off "
    .. "puts back what you wore. Never in combat: it waits until combat ends. Off by default. "
    .. "/meiobags ride on||off does the same.")
  if settings.ride.SetValueChangedCallback then
    settings.ride:SetValueChangedCallback(function() ns.RideUpdate() end)
  end
  Header(layout, "Containers", "Clams, sacks and unlocked lockboxes.")
  Checkbox("open", "Open containers", "Bag items that hold loot are opened one at a time, on "
    .. "your next click in the world or key press. Never in combat, while looting, at a "
    .. "vendor, bank, mailbox, trade window or auction house, or with no free bag slot. "
    .. "/meiobags open on||off does the same.")
  Header(layout, "Bag window (new)", "MeioBags' own bag window: every bag in one window, "
    .. "soul bag, quiver, ammo pouch and reagent bag in their own rows with their free slots, "
    .. "junk marked with a coin and the next delete with a red X, search and the game's sort. "
    .. "Baganator is left as it is. Its own key: " .. ns.KEY_PATH .. ", or /meiobags bags. "
    .. "At a banker, a bank window in the same style (/meiobags bank).")
  local bagkey = Register("bagkey", "Open on bag key")
  Settings.CreateCheckbox(category, bagkey, "The keys you use for your bags (B) open this "
    .. "window instead of the game's bags, and it opens at vendors, mailboxes, trades and the "
    .. "auction house too. Off while Baganator is loaded: it keeps the bag key. "
    .. "/meiobags bagkey on||off does the same.")
  if bagkey.SetValueChangedCallback then bagkey:SetValueChangedCallback(ns.BindBagKey) end
  local cats = Register("categoryview", "Categories")
  Settings.CreateCheckbox(category, cats, "Items in the bag and bank windows grouped: new, "
    .. "quest leftovers, junk, gear sets, then by type (equipment, consumables, trade goods "
    .. "and so on), one empty slot to drop on. Your own categories from a search go first: "
    .. "/meiobags category. Soul bag, quiver and reagent bag keep their rows. "
    .. "/meiobags categories on||off does the same.")
  if cats.SetValueChangedCallback then cats:SetValueChangedCallback(ns.WindowSettingsChanged) end
  local group = Register("group", "Combine stacks")
  Settings.CreateCheckbox(category, group, "In the category view, identical items show as one "
    .. "button with the total count; clicks use the first stack. /meiobags group <item> picks "
    .. "the items that group, the rest stay apart. /meiobags group on||off does the same.")
  if group.SetValueChangedCallback then group:SetValueChangedCallback(ns.CategoriesChanged) end
  local pack = Register("pack", "Side by side")
  Settings.CreateCheckbox(category, pack, "In the category view, small sections share a row "
    .. "instead of one row each, so the window stays short. /meiobags pack on||off does the "
    .. "same.")
  if pack.SetValueChangedCallback then pack:SetValueChangedCallback(ns.CategoriesChanged) end
  Slider("columns", "Columns", 6, 24, 1, function(v) return ("%d"):format(v) end,
    "How many slots side by side. /meiobags columns <6-24> does the same.",
    ns.WindowSettingsChanged)
  Slider("scale", "Size", 0.6, 1.5, 0.05, function(v) return ("%d%%"):format(v * 100 + 0.5) end,
    "How big the bag window is. /meiobags scale <60-150> does the same.",
    ns.WindowSettingsChanged)
  Checkbox("bankopen", "Open at the bank", "Visiting a banker opens MeioBags' bank window "
    .. "beside the game's bank, and the bag window with it. Right-click moves items between "
    .. "them. Off while Baganator is loaded: it opens its own bank. /meiobags bankopen on||off "
    .. "does the same.")
  local byBag = Register("bankbybag", "Bank by bag")
  Settings.CreateCheckbox(category, byBag, "Every bank bag in its own row. Off: normal bank "
    .. "bags in one grid, soul bags and quivers in their own rows. /meiobags bankbybag on||off "
    .. "does the same.")
  if byBag.SetValueChangedCallback then byBag:SetValueChangedCallback(ns.BankViewChanged) end
  Header(layout, "Corner marks", "Small marks on items in the bag and bank windows, each "
    .. "off until you turn it on. /meiobags mark <level||set||boe||upgrade> on||off.")
  local marks = {
    { "marklevel", "Item level", "Gear shows its item level bottom left." },
    { "markset", "Gear set", "Items in one of your equipment sets say Set top right." },
    { "markboe", "Bind on equip", "Gear that binds when worn and isn't bound yet says BoE top "
      .. "right." },
    { "markupgrade", "Upgrades", "A green arrow top left on gear Forever Leveling BiS rates "
      .. "better than what you wear, for your spec." },
  }
  for _, m in ipairs(marks) do
    if m[1] ~= "markupgrade" or ns.HasUpgradeSource() then
      local setting = Register(m[1], m[2])
      Settings.CreateCheckbox(category, setting, m[3])
      if setting.SetValueChangedCallback then setting:SetValueChangedCallback(ns.RepaintGrids) end
    end
  end
  Header(layout, "Alts", "Each character's bags, bank and gear are saved as they play (the "
    .. "bank each time they visit a banker). The bag window's character button shows an "
    .. "alt's bags and bank; /meiobags bank shows your saved bank anywhere.")
  Checkbox("alttips", "Tooltip counts","Item tooltips list how many each of your "
    .. "characters on this realm has, when anyone other than your bags holds some. Shift: "
    .. "bags, bank and worn for each, and the total. Off while Baganator is loaded. "
    .. "/meiobags alttips on||off does the same.")
  if CreateSettingsButtonInitializer then
    layout:AddInitializer(CreateSettingsButtonInitializer("Bag window", "Open",
      function() ns.ShowWindow() end, "Opens the bag window (same as /meiobags bags).", true))
    layout:AddInitializer(CreateSettingsButtonInitializer("Position", "Reset",
      function() ns.ResetWindow() end, "Puts the bag and bank windows back where they first "
      .. "opened (same as /meiobags reset).", true))
  end
  Settings.RegisterAddOnCategory(category)
end

ns.On("PLAYER_LOGIN", function()
  local ok, err = pcall(RegisterSettings)
  if not ok then geterrorhandler()(err) end
end)

------------------------------------------------------------------------------ slash
local MARKS = { level = "marklevel", set = "markset", boe = "markboe",
  upgrade = "markupgrade" }
local MARK_ORDER = { "level", "set", "boe", "upgrade" }

local function MarksNow()
  local on = {}
  for _, k in ipairs(MARK_ORDER) do
    if ns.db[MARKS[k]] then on[#on + 1] = k end
  end
  return #on > 0 and table.concat(on, ", ") or ns.BAD .. "none|r"
end

local function Help()
  ns.Say(ns.KeyName() .. " with one key; containers opened for you")
  ns.Line(ns.Cmd(ns.SLASH .. " delete") .. " - delete the cheapest junk item now, from a bag "
    .. "your loot can use, then loot (not in combat, not worth over "
    .. GetMoneyString(ns.MAX_VALUE, true) .. "; key: " .. ns.KEY_PATH .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " next") .. " - what the key deletes next (also a red X on it in "
    .. "Baganator, and a line in its tooltip)")
  ns.Line(ns.Cmd(ns.SLASH .. " junk <item>") .. " - always junk, whatever the quality; "
    .. "Shift-click the item into chat, or its item ID (again to undo)")
  ns.Line(ns.Cmd(ns.SLASH .. " keep <item>") .. " - never junk, even if grey or a quest "
    .. "leftover (again to undo)")
  ns.Line(ns.Cmd(ns.SLASH .. " list") .. " - the junk and keep lists")
  ns.Line(ns.Cmd(ns.SLASH .. " quest on||off") .. " - quest items left over from a quest you "
    .. "handed in are junk, unless a log quest wants them (now " .. ns.OnOff(ns.db.quest) .. ")")
  if ns.HasQuestDB() then
    ns.Line(ns.Cmd(ns.SLASH .. " questdone on||off") .. " - also quest items of quests you "
      .. "have all done, by Questie's database (now " .. ns.OnOff(ns.db.questdone) .. ")")
  end
  if ns.HasMeioUses() then
    ns.Line(ns.Cmd(ns.SLASH .. " unused on||off") .. " - trade goods MeioUses says nothing "
      .. "uses are junk (now " .. ns.OnOff(ns.db.unused) .. ")")
  end
  if ns.PriceSource() then
    ns.Line(ns.Cmd(ns.SLASH .. " ahvalue on||off") .. " - value junk at what an auction sale "
      .. "nets when that beats the vendor (now " .. ns.OnOff(ns.db.ahvalue) .. ")")
  end
  if ns.HasMeioShards() then
    ns.Line(ns.Cmd(ns.SLASH .. " shards on||off") .. " - the key deletes extra Soul Shards "
      .. "first (now " .. ns.OnOff(ns.db.shards) .. ")")
  end
  ns.Line(ns.Cmd(ns.SLASH .. " sell on||off") .. " - sell your junk when you open a vendor, "
    .. "Shift to skip (now " .. ns.OnOff(ns.db.sell) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " open on||off") .. " - open containers on your next click or "
    .. "key press (now " .. ns.OnOff(ns.db.open) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " ride on||off") .. " - Carrot on a Stick and your riding items "
    .. "on while mounted, your gear back after (now " .. ns.OnOff(ns.db.ride) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " ride <item>") .. " - also put this item on while mounted "
    .. "(again to undo); " .. ns.Cmd(ns.SLASH .. " ride") .. " lists them")
  ns.Line(ns.Cmd(ns.SLASH .. " bags") .. " - open or close MeioBags' own bag window (new; "
    .. "key: " .. ns.KEY_PATH .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " bagkey on||off") .. " - your bag key (B) opens that window "
    .. "instead of the game's bags, and it opens at vendors and mailboxes; not while Baganator "
    .. "is loaded (now " .. ns.OnOff(ns.db.bagkey)
    .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " categories on||off") .. " - group items in the bag and bank "
    .. "windows: new, junk, equipment, consumables and so on (now "
    .. ns.OnOff(ns.db.categoryview) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " category <name> = <search>") .. " - your own category, ahead "
    .. "of the others: " .. ns.Cmd(ns.SLASH .. " category Cloth = cloth & !gear"))
  ns.Line(ns.Cmd(ns.SLASH .. " category") .. " - list the categories in order; "
    .. ns.Cmd(ns.SLASH .. " category remove <name>") .. " drops one of yours")
  ns.Line(ns.Cmd(ns.SLASH .. " group on||off") .. " - in the category view, identical items "
    .. "as one button with the total count (now " .. ns.OnOff(ns.db.group) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " group <item>") .. " - only the items you pick group "
    .. "(Shift-click it into chat); again to take it off")
  ns.Line(ns.Cmd(ns.SLASH .. " pack on||off") .. " - in the category view, small sections "
    .. "side by side (now " .. ns.OnOff(ns.db.pack) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " mark <level||set||boe||upgrade> on||off") .. " - corner marks "
    .. "on items: item level, gear set, bind on equip, upgrade arrow (now " .. MarksNow() .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " bank") .. " - open or close MeioBags' bank window: live at a "
    .. "banker, the saved copy anywhere else (new)")
  ns.Line(ns.Cmd(ns.SLASH .. " bankopen on||off") .. " - a banker opens that window with the "
    .. "bag window, not while Baganator is loaded (now " .. ns.OnOff(ns.db.bankopen) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " bankbybag on||off") .. " - every bank bag in its own row (now "
    .. ns.OnOff(ns.db.bankbybag) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " alts [name]") .. " - your saved characters, or show one's bags "
    .. "and bank in the windows")
  ns.Line(ns.Cmd(ns.SLASH .. " alttips on||off") .. " - item tooltips count your other "
    .. "characters' items, not while Baganator is loaded (now " .. ns.OnOff(ns.db.alttips) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " forget <name>") .. " - drop a deleted or renamed character's "
    .. "saved bags")
  ns.Line(ns.Cmd(ns.SLASH .. " columns <6-24>") .. " - slots side by side in the windows (now "
    .. ns.db.columns .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " scale <60-150>") .. " - window size in percent (now "
    .. math.floor(ns.db.scale * 100 + 0.5) .. ")")
  ns.Line(ns.Cmd(ns.SLASH .. " reset") .. " - put the bag and bank windows back")
  if ns.HasRXP() then
    ns.Line(ns.Cmd(ns.SLASH .. " rxp") .. " - turn RestedXP's Inventory Manager off and move "
      .. "its delete key and junk marks here (its vendor auto-sell stops too)")
  end
  ns.Line("Settings: " .. ns.SETTINGS_PATH .. " (" .. ns.Cmd(ns.SLASH .. " settings") .. ")")
end

local function OpenSettings()
  if category then Settings.OpenToCategory(category:GetID()) else Help() end
end

local function Name(id)
  return select(2, C_Item.GetItemInfo(id)) or ("item " .. id)
end

local function List()
  for _, list in ipairs({ "junk", "keep" }) do
    local names = {}
    for id in pairs(ns.db[list]) do names[#names + 1] = Name(id) end
    table.sort(names)
    ns.Say((list == "junk" and "always junk" or "never junk") .. ": "
      .. (#names > 0 and table.concat(names, " ") or ns.MUTED .. "none|r"))
  end
end

-- no name: the list; a name: that character's bags (and bank) in the windows
local function ShowAlts(name)
  local chars = ns.Characters()
  if name == "" then
    ns.Say(("%d character%s saved on this realm"):format(#chars, ns.Plural(#chars)))
    for _, c in ipairs(chars) do
      ns.Line(("%s %s- bags %s, bank %s|r"):format(ns.ClassName(c.name, c.class), ns.MUTED,
        c.me and "live" or ns.Ago(c.at), ns.Ago(c.bankAt)))
    end
    return
  end
  for _, c in ipairs(chars) do
    if c.name:lower() == name:lower() then
      ns.ShowCharacter(c.key)
      return
    end
  end
  ns.Say(('no saved character "%s": log in on it once'):format(name))
end

local function ViewOffNote()
  if ns.db.categoryview then return "" end
  return ns.MUTED .. " (shown once the view is on: " .. ns.SLASH .. " categories on)|r"
end

-- "" lists; "remove <name>"; "<name> = <search>" adds or changes one
local function CategoryCommand(arg)
  if arg == "" then
    local mine, defaults = {}, {}
    for _, c in ipairs(ns.db.categories) do
      mine[#mine + 1] = c.name .. ns.MUTED .. " (" .. c.search:gsub("|", "||") .. ")|r"
    end
    for _, c in ipairs(ns.CATEGORIES) do defaults[#defaults + 1] = c.name end
    ns.Say("categories in order, an item goes in the first that takes it" .. ViewOffNote())
    ns.Line("yours: " .. (#mine > 0 and table.concat(mine, ", ") or ns.MUTED .. "none|r"))
    ns.Line("then: " .. table.concat(defaults, ", "))
    return
  end
  local gone = arg:match("^[Rr][Ee][Mm][Oo][Vv][Ee]%s+(.+)$")
  if gone then
    local name = ns.RemoveCategory(strtrim(gone))
    ns.Say(name and ("category " .. name .. " removed")
      or ('no category of yours called "' .. gone .. '"'))
    return
  end
  local name, search = arg:match("^(.-)%s*=%s*(.*)$")
  name, search = strtrim(name or ""), strtrim(((search or ""):gsub("||", "|")))
  if name == "" or search == "" then
    ns.Say("category takes a name and a search: "
      .. ns.Cmd(ns.SLASH .. " category Cloth = cloth & !gear"))
    return
  end
  local new = ns.SetCategory(name, search)
  ns.Say(("category %s %s: %s"):format(name, new and "added" or "changed",
    search:gsub("|", "||")) .. ViewOffNote())
end

local function GroupList()
  local names = {}
  for id in pairs(ns.db.groupItems) do names[#names + 1] = Name(id) end
  table.sort(names)
  return names
end

local function GroupNote()
  local notes = {}
  if not ns.db.group then notes[#notes + 1] = "grouping is off: " .. ns.SLASH .. " group on" end
  if not ns.db.categoryview then notes[#notes + 1] = "shown in the category view" end
  if #notes == 0 then return "" end
  return ns.MUTED .. " (" .. table.concat(notes, "; ") .. ")|r"
end

-- "" says what groups; "on" / "off"; an item toggles it on the list
local function GroupCommand(arg)
  if arg == "on" or arg == "off" then
    ns.SetGroup(arg == "on")
    ns.Say("identical items grouped " .. ns.OnOff(arg == "on") .. (arg == "on" and GroupNote()
      or ""))
    return
  end
  if arg == "" then
    local names = GroupList()
    ns.Say("grouping " .. ns.OnOff(ns.db.group) .. ": " .. (#names > 0
      and ("only " .. table.concat(names, ", ")) or "every identical item"))
    ns.Line(ns.Cmd(ns.SLASH .. " group <item>") .. " picks the items that group")
    return
  end
  local id = tonumber(arg) or tonumber(arg:match("item:(%d+)"))
  if not id then
    ns.Say("group takes on, off or an item: Shift-click it into chat, or its item ID")
    return
  end
  local on = ns.ToggleGroupItem(id)
  local names = GroupList()
  local rest = #names > 0 and ("grouping only " .. table.concat(names, ", "))
    or "every identical item groups again"
  ns.Say(Name(id) .. (on and " groups" or " no longer on the list") .. "; " .. rest
    .. GroupNote())
end

local function Set(key, value)
  if settings[key] then settings[key]:SetValue(value) else ns.db[key] = value end
end
ns.SetOption = Set

local function RideCommand(arg)
  local low = arg:lower()
  if low == "on" or low == "off" then
    Set("ride", low == "on")
    ns.Say("riding gear " .. ns.OnOff(low == "on"))
    ns.RideUpdate()
    return
  end
  if arg == "" then
    local names = {}
    for _, id in ipairs(ns.RideItems()) do names[#names + 1] = Name(id) end
    ns.Say("riding gear " .. ns.OnOff(ns.db.ride) .. ": " .. table.concat(names, ", "))
    return
  end
  local id = tonumber(arg) or tonumber(arg:match("item:(%d+)"))
  if not id then
    ns.Say("ride takes an item: Shift-click it into chat, or its item ID")
  elseif ns.RIDE_BUILTIN[id] then
    ns.Say(Name(id) .. " is always riding gear")
  elseif not ns.RideSlots(id) then
    ns.Say(Name(id) .. " isn't gear MeioBags can swap (weapons stay put)")
  else
    ns.db.rideItems[id] = not ns.db.rideItems[id] or nil
    ns.Say(Name(id) .. (ns.db.rideItems[id] and " is now riding gear"
      or " is no longer riding gear"))
    ns.RideUpdate()
  end
end

SLASH_MEIOBAGS1 = ns.SLASH
SlashCmdList.MEIOBAGS = function(msg)
  local word, arg = strtrim(msg or ""):match("^(%S*)%s*(.-)$")
  word = word:lower()
  if word == "" or word == "settings" or word == "options" then
    OpenSettings()
  elseif word == "help" or word == "?" then
    Help()
  elseif word == "delete" then
    ns.DeleteJunk()
  elseif word == "next" then
    ns.SayNext()
  elseif word == "junk" or word == "keep" then
    local id = tonumber(arg) or tonumber(arg:match("item:(%d+)"))
    if not id then
      ns.Say(word .. " takes an item: Shift-click it into chat, or its item ID")
      return
    end
    if word == "junk" and not ns.db.junk[id] and ns.IsQuestItem(id) then
      ns.Say(Name(id) .. " is a quest item: never junk")
      return
    end
    local on = ns.Mark(word, id)
    local what = word == "junk" and "always junk" or "never junk"
    ns.Say(Name(id) .. (on and (" is now " .. what) or (" is no longer " .. what)))
  elseif word == "list" then
    List()
  elseif word == "bags" then
    ns.ToggleWindow()
  elseif word == "reset" then
    ns.ResetWindow()
    ns.Say("bag and bank windows put back")
  elseif word == "bank" then
    ns.ToggleBank()
  elseif word == "bankopen" and (arg == "on" or arg == "off") then
    Set("bankopen", arg == "on")
    local note = ""
    if arg == "on" and ns.BaganatorLoaded() then
      note = ns.MUTED .. " (Baganator is loaded and opens its own bank; " .. ns.SLASH
        .. " bank opens this one)|r"
    end
    ns.Say("bank window at a banker " .. ns.OnOff(arg == "on") .. note)
  elseif word == "bankbybag" and (arg == "on" or arg == "off") then
    ns.SetBankByBag(arg == "on")
    ns.Say("bank by bag " .. ns.OnOff(arg == "on"))
  elseif word == "bagkey" and (arg == "on" or arg == "off") then
    Set("bagkey", arg == "on")
    ns.BindBagKey()
    local note = ""
    if arg == "on" and ns.BaganatorLoaded() then
      note = ns.MUTED .. " (Baganator is loaded and keeps the bag key)|r"
    end
    ns.Say("bag key opens the bag window " .. ns.OnOff(arg == "on") .. note)
  elseif word == "categories" and (arg == "on" or arg == "off") then
    ns.SetCategoryView(arg == "on")
    ns.Say("categories in the bag and bank windows " .. ns.OnOff(arg == "on"))
  elseif word == "category" then
    CategoryCommand(arg)
  elseif word == "mark" or word == "marks" then
    local which, state = arg:lower():match("^(%S+)%s+(%S+)$")
    if not (MARKS[which] and (state == "on" or state == "off")) then
      ns.Say("mark takes level, set, boe or upgrade, then on or off: "
        .. ns.Cmd(ns.SLASH .. " mark level on") .. " (now " .. MarksNow() .. ")")
      return
    end
    Set(MARKS[which], state == "on")
    ns.RepaintGrids()
    local note = ""
    if which == "upgrade" and state == "on" and not ns.HasUpgradeSource() then
      note = ns.MUTED .. " (needs Forever Leveling BiS, which is not loaded)|r"
    end
    local names = { level = "item level", set = "gear set", boe = "bind on equip",
      upgrade = "upgrade arrow" }
    ns.Say(names[which] .. " marks " .. ns.OnOff(state == "on") .. note)
  elseif word == "pack" and (arg == "on" or arg == "off") then
    ns.SetPack(arg == "on")
    ns.Say("category sections side by side " .. ns.OnOff(arg == "on"))
  elseif word == "group" then
    GroupCommand(arg:lower() == "on" and "on" or arg:lower() == "off" and "off" or arg)
  elseif word == "columns" or word == "scale" then
    local n = tonumber(arg)
    local lo, hi = 6, 24
    if word == "scale" then lo, hi = 60, 150 end
    if not n or n < lo or n > hi then
      ns.Say(word .. " takes a number from " .. lo .. " to " .. hi)
      return
    end
    n = math.floor(n + 0.5)
    Set(word, word == "scale" and n / 100 or n)
    ns.WindowSettingsChanged()
    ns.Say(("bag window %s %d%s"):format(word, n, word == "scale" and "%" or ""))
  elseif word == "alts" then
    ShowAlts(arg)
  elseif word == "alttips" and (arg == "on" or arg == "off") then
    Set("alttips", arg == "on")
    local note = ""
    if arg == "on" and ns.BaganatorLoaded() then
      note = ns.MUTED .. " (not while Baganator is loaded)|r"
    end
    ns.Say("counts in item tooltips " .. ns.OnOff(arg == "on") .. note)
  elseif word == "forget" then
    if arg == "" then
      ns.Say("forget takes a character name: " .. ns.Cmd(ns.SLASH .. " forget Name"))
      return
    end
    local gone = ns.Forget(arg)
    ns.Say(#gone > 0 and ("forgot " .. table.concat(gone, ", "))
      or ('no saved character "' .. arg .. '" (yours is kept)'))
  elseif word == "ride" then
    RideCommand(arg)
  elseif word == "rxp" then
    ns.TakeOverRXP()
  elseif (word == "shards" or word == "open" or word == "sell" or word == "quest"
      or word == "unused" or word == "questdone" or word == "ahvalue")
      and (arg == "on" or arg == "off") then
    Set(word, arg == "on")
    local what = { shards = "extra Soul Shards first ", open = "opening containers ",
      sell = "selling junk at vendors ", quest = "quest leftovers as junk ",
      unused = "unused materials as junk ",
      questdone = "items of quests you have done as junk ",
      ahvalue = "junk valued at auction price " }
    ns.Say(what[word] .. ns.OnOff(arg == "on"))
    if word == "sell" then ns.TakeOverFlare() end
    if word == "quest" or word == "shards" or word == "unused" or word == "questdone"
        or word == "ahvalue" then
      ns.RefreshBags()
    end
    if word == "ahvalue" and arg == "on" and not ns.PriceSource() then
      ns.Say(ns.MUTED .. "needs Meionomics, TSM or Auctionator, none is loaded|r")
    end
    if word == "ahvalue" and arg == "on" and ns.SelfFound() then
      ns.Say(ns.MUTED .. "this character is Self-Found: vendor prices still count here|r")
    end
    if word == "questdone" and arg == "on" and not ns.HasQuestDB() then
      ns.Say(ns.MUTED .. "needs QuestieDB, which is not loaded|r")
    end
    if word == "unused" and arg == "on" and not ns.HasMeioUses() then
      ns.Say(ns.MUTED .. "needs MeioUses, which is not loaded|r")
    end
  else
    ns.Say('unknown command "' .. word .. '"')
    Help()
  end
end

function MeioBags_OnAddonCompartmentClick() OpenSettings() end

MeioBags = {
  Key = function() ns.Key() end,
  ToggleWindow = function() ns.ToggleWindow() end,
  DeleteJunk = function() ns.DeleteJunk() end,
  IsJunk = function(itemID) return ns.db ~= nil and ns.IsJunk(itemID) end,
  IsKept = function(itemID) return ns.db ~= nil and ns.db.keep[itemID] == true end,
  -- -> bag, slot of the item the key deletes next, or nil
  Next = function()
    local j = ns.Next()
    if j then return j.bag, j.slot end
  end,
  -- Saved characters (read only; tables are copies, safe to keep or change)
  -- -> this realm's characters, you first: { { key, name, realm, class, level, money, at,
  -- bankAt, mailAt, auctionsAt, me } }; *At: time() of the last bags / bank / mailbox /
  -- auction house read
  Characters = function() return ns.db and ns.Characters() or {} end,
  -- place "bags" | "bank" | "equipped" | "mail" | "auctions" | "account" (account bank tabs;
  -- key ignored) -> { { id, count, link, quality, bound, bag, slot } } or nil when never
  -- saved; bag and slot only for bags, bank and account (slot for equipped)
  Items = function(key, place)
    if not ns.db then return nil end
    local source
    local c = ns.Character(key)
    if place == "account" then
      source = ns.db.account and ns.db.account.bags
    elseif place == "equipped" then
      source = c and c.equipped and { [0] = { items = c.equipped } }
    elseif place == "mail" or place == "auctions" then
      source = c and c[place] and { [0] = c[place] }
    else
      source = c and c[place]
    end
    if not source then return nil end
    local real = place == "bags" or place == "bank" or place == "account"
    local out = {}
    for bag, s in pairs(source) do
      for slot, it in pairs(s.items or {}) do
        out[#out + 1] = { id = it.id, count = it.n, link = it.link, quality = it.q,
          bound = it.b == true, bag = real and bag or nil,
          slot = (real or place == "equipped") and slot or nil }
      end
    end
    return out
  end,
  -- -> { { key, name, class, me, bags, bank, gear, mail, auctions, total } } for characters
  -- holding it (you first), and the account bank's count
  ItemCounts = function(itemID)
    if not ns.db then return {}, 0 end
    local list, account = ns.ItemCounts(itemID)
    local out = {}
    for i, t in ipairs(list) do out[i] = CopyTable(t) end
    return out, account
  end,
  ShowCharacter = function(key) ns.ShowCharacter(key) end,
}
BINDING_HEADER_MEIOBAGS = "MeioBags"
BINDING_NAME_MEIOBAGS_DELETE = ns.KeyName()
BINDING_NAME_MEIOBAGS_WINDOW = "Open or close the bag window"
