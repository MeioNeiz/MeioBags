# Meio Bags

Bags full in the middle of a pull? One key deletes your cheapest junk item, and the vendor
buys the rest when you visit.

For WoW Forever. Each part has its own switch.

![Full bags: before, "Inventory is full."; with Meio Bags, one key press deletes the cheapest
grey stack, Ruined Pelt x5, and says so in chat](docs/before-after.png)

## What it does

Works on install; bind a key for the delete (Esc > Options > Keybindings > AddOns >
MeioBags). Press it when your bags are full: it deletes the junk stack that sells for least,
one per press, and says what went. With the loot window open, it then loots.

- Frees a slot your loot can use: never a reagent bag, soul bag or quiver slot that the
  loot can't go in, even when cheaper junk sits there
- Junk is your grey items, plus any you add with `/meiobags junk`, minus any you protect
  with `/meiobags keep`
- Quest leftovers are junk once the quest is handed in (spare Gnoll Paws), never while a
  quest in your log still wants them; a quest item's tooltip says "leftover" or "still
  needed"
- Never deletes other quest items, a stack that sells for more than 1 gold, or anything in
  combat or a boss fight
- Opens clams, sacks and unlocked lockboxes for you, one per click or key press; never in
  combat, while looting, at a vendor, bank, mailbox or auction house, or with full bags
- Opening a vendor sells all your junk; hold Shift while opening to skip it
- Baganator marks the same junk in your bags, unless you picked another junk plugin there,
  and puts a red X on the item the key takes next
- New, opt-in: MeioBags' own bag and bank windows (`/meiobags bags`, `/meiobags bank`) with
  soul bag, quiver and reagent bag in their own rows, search, sort, categories and your
  other characters' bags

![At a vendor: four grey stacks gone from the bags, and in chat "sold 4 junk items for 1
gold 12 silver 97 copper"](docs/vendor.png)

Settings: Esc > Options > AddOns > MeioBags, or `/meiobags`. New extras start off.

- `/meiobags delete`: delete the cheapest junk now; `/meiobags next`: what it takes next
- `/meiobags junk <item>`, `/meiobags keep <item>`: always or never junk (Shift-click the
  item into chat; again to undo)
- `/meiobags list`: your junk and keep lists
- `/meiobags open on|off`: open containers for you
- `/meiobags sell on|off`: sell your junk when you open a vendor
- `/meiobags group on|off`: in the categories view, identical items as one button with the
  total count; `/meiobags group <item>` groups only the items you pick (Soul Shards, say)
- `/meiobags questdone on|off`: with Questie, quest items of quests you have all handed in
  are leftovers too, even from before Meio Bags
- `/meiobags ahvalue on|off`: with Meionomics, TSM or Auctionator, junk worth more at the
  auction house is kept from the vendor, and the key takes it later
- `/meiobags ride on|off`: put Carrot on a Stick on while mounted and your own trinket
  back when you get off (never in combat); `/meiobags ride <item>` adds riding gloves or
  any other item
- `/meiobags pack on|off`: in the categories view, small sections side by side (on) or one
  row each
- `/meiobags mark <level|set|boe|upgrade> on|off`: small marks on gear in MeioBags' windows:
  item level, "Set" for gear set items, "BoE" for unbound bind-on-equip gear, and a green
  arrow on upgrades (needs Forever Leveling BiS)
- `/meiobags rxp`: with RestedXP Guides, turn its Inventory Manager off and move its delete
  key and junk marks to Meio Bags (its vendor auto-sell stops too)
- `/meiobags help`

## Install

Use your addon manager (CurseForge, Wago), or unzip a GitHub release into
`World of Warcraft\_forever_\Interface\AddOns` and restart WoW fully.

## Feedback

Bugs, ideas or just a thumbs up: leave a comment on the CurseForge or Wago page you got it from. [GitHub issues](https://github.com/MeioNeiz/MeioBags/issues) are welcome too.

## More Meio addons

[Meio Trainer Compare](https://www.curseforge.com/wow/addons/trainercompare) | [Meio Next Stop](https://www.curseforge.com/wow/addons/leavebutton) | [Meio Auto Rank](https://www.curseforge.com/wow/addons/meio-autorank) | [Meio Meter Hover](https://www.curseforge.com/wow/addons/meterhover) | [Meio Map](https://addons.wago.io/addons/meiomap) | [Meio Alts](https://addons.wago.io/addons/meioalts) | [Meio DPS](https://addons.wago.io/addons/meiodps) | [Meio Nameplates](https://addons.wago.io/addons/meioplates) | [Meio Hub](https://addons.wago.io/addons/meiohub) | [Meio Pets](https://addons.wago.io/addons/meiopets) | [Meio Stats](https://addons.wago.io/addons/meiostats) | [Meio Fixes](https://addons.wago.io/addons/meiofixes) | [Meio Flight Times](https://addons.wago.io/addons/meioflighttimes) | [Meio Tooltips](https://addons.wago.io/addons/meiotooltipfold) | [Meio Autorun](https://addons.wago.io/addons/meioautorunturn) | [Meio Mail](https://addons.wago.io/addons/meiomail) | [Meio QoL](https://addons.wago.io/addons/meioqol) | [Meio TSM Browse](https://addons.wago.io/addons/tsmbrowse) | [Meio Shards](https://addons.wago.io/addons/meioshards) | [Meionomics](https://www.curseforge.com/wow/addons/meionomics) | [Meio Spike Check](https://addons.wago.io/addons/meiospikecheck) | [Meio BiS Extras](https://addons.wago.io/addons/meiobisextras) | [Meio Buff Thanks](https://addons.wago.io/addons/meiobuffthanks) | [Meio Flare Fixes](https://addons.wago.io/addons/meioflarefixes) | [Meio Flare Questie](https://addons.wago.io/addons/meioflarequestie) | [Meio Deaths](https://addons.wago.io/addons/meiodeaths) | [Meio Ding](https://addons.wago.io/addons/meioding) | [Meio Dungeons](https://addons.wago.io/addons/meiodungeons) | [Meio Errors](https://addons.wago.io/addons/meioerrors) | [Meio Escort](https://addons.wago.io/addons/meioescort) | [Meio Guild Race](https://addons.wago.io/addons/meioguildrace) | [Meio Notes](https://addons.wago.io/addons/meionotes) | [Meio Quests](https://addons.wago.io/addons/meioquests) | [Meio Rares](https://addons.wago.io/addons/meiorares) | [Meio Rolls](https://addons.wago.io/addons/meiorolls)

## Licence

[MIT](LICENSE)
