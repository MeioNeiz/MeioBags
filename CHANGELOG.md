# Meio Bags

## 1.10.1

- Riding gear works: it stopped with an error before, so mounting never put Carrot on a Stick
  or your riding items on

## 1.10.0

- New, off until you turn it on: Auction value. Junk that would bring more at the auction house
  (after the 5% cut) than at a vendor is kept from the vendor, and the delete key takes it
  later, or not at all when the stack is worth over 1 gold. Needs Meionomics, TSM or
  Auctionator for prices. Never counts for bound items or Self-Found characters.
  `/meiobags ahvalue on`, or the checkbox in Settings

## 1.9.0

- New, opt-in: riding gear. Mounting puts Carrot on a Stick on, plus any items you add with
  `/meiobags ride <item>` (riding gloves, say); getting off puts your own gear back. Never
  in combat: it waits until the fight ends. `/meiobags ride on`, or Riding gear in settings
- Quest item tooltips say "leftover" when Meio Bags would sell or delete the item, or "still
  needed" while a quest in your log wants it
- Done quests (with Questie) no longer counts an item as a leftover when a quest in your log
  needs it but doesn't list it as an objective, such as a letter to deliver. Deleting it
  would drop that quest

## 1.8.0

- New, opt-in, with Questie: quest items count as leftovers once you have handed in every
  quest that uses them, by Questie's database, so leftovers from before you installed Meio
  Bags too. Repeatable quests and quests still in your log keep their items. `/meiobags
  questdone on`, or Done quests in settings

## 1.7.0

- Categories view: small sections now sit side by side on a row instead of one row each, so
  the bag and bank windows stay short. `/meiobags pack off`, or Side by side in settings,
  goes back to one row per section

## 1.6.0

- New, opt-in: corner marks on gear in MeioBags' bag and bank windows, each on its own:
  item level, "Set" on gear set items, "BoE" on bind-on-equip gear you haven't bound, and a
  green arrow on upgrades for your spec (with Forever Leveling BiS). `/meiobags mark level
  on`, or Corner marks in settings

## 1.5.0

- Saved characters now include their mail (read at the mailbox; items you mail to your alts
  count straight away) and their own auctions (read at the auction house). Tooltip counts
  (`/meiobags alttips on`) add them, Shift shows "mail" and "on the AH"

## 1.4.0

- New, opt-in: in the categories view, identical items can show as one button with the total
  count (`/meiobags group on`, or Combine stacks in settings); `/meiobags group <item>` groups
  only the items you pick, such as Soul Shards, and the rest stay apart. Gear sets and the
  one grid view keep every stack

## 1.3.1

- With MeioShards: a loose Soul Shard your full soul bag has no room for is what the key
  takes next: no red X on junk then, and `/meiobags next` and the bags-full line name the
  shard

## 1.3.0

- Quest leftovers are junk once the quest is handed in (spare Gnoll Paws): the key takes them
  first, never while a quest in your log still wants them. `/meiobags quest off`
- The item the key takes next has a red X in Baganator and says so in its tooltip;
  `/meiobags next`
- Bags full while looting: one chat line names the key and what it deletes
- New, try it: your bags in MeioBags' own window (`/meiobags bags` or its key): soul bag,
  quiver and reagent bag in their own rows with free slots, junk and the next delete marked,
  search, sort. Baganator is left as it is
- New, try it: your bank in the same style (`/meiobags bank` at a banker, or
  `/meiobags bankopen on`): one grid or by bag, account bank tabs, search, sort, right-click
  to move items
- Your other characters' bags and bank in the same windows (character button), your bank
  anywhere; item tooltip counts across characters with `/meiobags alttips on`
- Categories view: items grouped by type, junk and new, plus your own from a search
  (`/meiobags category`)

## 1.2.0

- Your loot fits: the key deletes junk from a bag your loot can use first, never a reagent
  bag, soul bag or quiver slot that normal loot can't go in
- With the loot window open, the key loots after the delete
- Never tries to delete in combat or during a boss; in a dungeon that blocks deletes it says
  so once instead of failing

## 1.1.1

- Works with MeioShards (was ShardKeeper)

## 1.1.0

- Opening a vendor sells all your junk (greys and your junk list, never your keep list or quest
  items); hold Shift while opening to skip it. `/meiobags sell on|off` or Settings
- Turns FlareUI's Sell Junk off while on, since it sells only greys, kept ones too

## 1.0.0

- First release: one key deletes your cheapest junk, one stack per press, never quest items,
  junk worth more than 1 gold or anything in combat
- `/meiobags junk` and `keep` lists, Baganator junk marks, clams and sacks opened for you
- `/meiobags rxp`: hands RestedXP's Inventory Manager over (its delete key and junk marks)
