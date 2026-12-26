local LA={}
assert(loadfile("Core.lua"))("LootAdvisor",LA)
assert(loadfile("Providers.lua"))("LootAdvisor",LA)
local db=LA.Settings()
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local bound=false
local equipLoc="INVTYPE_HEAD"
local subID=1
local classID=4
local quality=2
local itemID=8176
local bindType=2
local slotLink="|Hitem:8176::::::::|h[Nightscape Headband]|h"
C_Container={GetContainerItemInfo=function()return {stackCount=1,itemID=itemID,hyperlink=slotLink,isBound=bound}end}
C_Item={GetItemInfo=function()return "Nightscape Headband",slotLink,quality,41,36,"Armor","Leather",1,equipLoc,1,100,classID,subID,bindType end}
Auctionator={API={v1={GetAuctionPriceByItemLink=function(_,link)eq(link,slotLink);return 1000 end,GetAuctionPriceByItemID=function(_,id)eq(id,11137);return 100 end}}}
DisenchantBuddy={API={v1={GetDisenchantResults=function(_,id)eq(id,8176);return {{itemId=11137,probability=100,minQuantity=2,maxQuantity=5}}end}}}
IsSpellKnown=function()return false end
local function value()return LA.Evaluate(LA.ReadSlot(0,1),db) end
eq(value().method,"auction")
eq(value().values.auction,950)
eq(value().values.disenchant,333)
eq(value().values.salvager,380)
db.auction=false;eq(value().method,"salvager")
db.altDE=false;eq(value().method,"vendor")
db.altDE=true;bound=true;eq(value().method,"vendor")
-- BoP remains non-transferable even if a transient slot API reports unbound;
-- a non-enchanter must never get an auction, DE or Salvager icon.
bindType=1;bound=false;db.auction=true
eq(value().method,"vendor");eq(value().values.auction,nil)
eq(value().values.disenchant,nil);eq(value().values.salvager,nil)
IsSpellKnown=function()return true end
eq(value().method,"salvager");eq(value().values.auction,nil)
bindType=2;bound=true
eq(value().method,"salvager")
db.auction=true;eq(value().values.auction,nil)
bound=false
PawnIsReady=function()return true end
PawnShouldItemLinkHaveUpgradeArrow=function(link)eq(link,slotLink);return true end
eq(value().protected,true)
PawnShouldItemLinkHaveUpgradeArrow=function()return nil end
eq(value(),nil)
PawnShouldItemLinkHaveUpgradeArrow=function()return false end
eq(value().method,"auction")
-- Confirmed stock hints bypass the predicate; pending is not a negative.
local nativeCalls=0
PawnShouldItemLinkHaveUpgradeArrow=function()nativeCalls=nativeCalls+1;return false end
local function hinted(hint) return LA.Evaluate(LA.ReadSlot(0,1),db,hint) end
eq(hinted(true).protected,true)
eq(hinted("pending"),nil)
eq(hinted(false).method,"auction")
eq(nativeCalls,0)
-- The companion's independently scored 2H upgrades suppress disposal.
PawnSpecIconsAPI={version=1,GetCrossWeaponUpgrades=function(link)eq(link,slotLink);return {{name="Arms"}} end}
eq(value().protected,true);eq(hinted(false).protected,true)
PawnSpecIconsAPI.GetCrossWeaponUpgrades=function()return nil end
eq(value(),nil)
PawnSpecIconsAPI.GetCrossWeaponUpgrades=function()error("pending score")end
eq(value(),nil)
PawnSpecIconsAPI.GetCrossWeaponUpgrades=function()return {} end
eq(value().method,"auction")
PawnSpecIconsAPI.version=99;eq(value().method,"auction")
PawnSpecIconsAPI=nil
Auctionator.API.v1.GetAuctionPriceByItemLink=function()return nil end
eq(value().method,nil)
db.auction=false;eq(value().method,"salvager")
Auctionator.API.v1.GetAuctionPriceByItemID=function()return nil end
eq(value().method,nil)
eq(value().values.disenchant,nil)
db.disenchant=false;db.salvager=false;eq(value().method,"vendor")
bound=nil;eq(value(),nil)
ItemLocation={CreateFromBagAndSlot=function(_,bag,slot)eq(bag,0);eq(slot,1);return {bag=bag,slot=slot} end}
C_Item.IsBound=function(loc)eq(loc.slot,1);return false end
eq(LA.ReadSlot(0,1).bound,false)
C_Item.IsBound=function()return true end
eq(LA.ReadSlot(0,1).bound,true)
-- Out-of-scope items never reach Pawn or price providers.
db.equipmentOnly=true
equipLoc="";eq(value().excluded,true);eq(value().values,nil)
db.equipmentOnly=false;eq(value().method,"vendor")
equipLoc="INVTYPE_TRINKET";db.ignoreTrinkets=true;eq(value().excluded,true)
equipLoc="INVTYPE_RELIC";eq(value().method,"vendor")
db.ignoreRelics=true;eq(value().excluded,true)
equipLoc="INVTYPE_HEAD";eq(value().method,"vendor")
-- Storage container exclusions do not query pricing or Pawn, even with
-- the equippable-only restriction disabled.
db.equipmentOnly=false
local calls=0
Auctionator.API.v1.GetAuctionPriceByItemLink=function()calls=calls+1;return 1000 end
PawnShouldItemLinkHaveUpgradeArrow=function()calls=calls+1;return false end
DisenchantBuddy.API.v1.GetDisenchantResults=function()calls=calls+1;return nil end
C_Item.IsBound=function()return false end
for _,class in ipairs({1,11}) do
    classID=class;equipLoc=""
    eq(value().excluded,true);eq(value().values,nil)
end
classID=4;equipLoc="INVTYPE_BAG"
eq(value().excluded,true);eq(value().values,nil);eq(calls,0)
db.ignoreContainers=false
eq(value().method,"vendor");assert(calls>0)
db.ignoreContainers=true
-- Opt-in quality exclusion bypasses pricing and Pawn while preserving
-- the other low quality and ordinary green gear.
classID=4;equipLoc="INVTYPE_HEAD"
for _,case in ipairs({{1,"ignoreCommon"},{0,"ignorePoor"}}) do
    quality=case[1];local key=case[2]
    db[key]=true;calls=0
    eq(value().excluded,true);eq(value().values,nil);eq(calls,0)
    db[key]=false
    eq(value().method,"vendor");assert(calls>0)
end
db.ignoreCommon=true;db.ignorePoor=true;quality=2
eq(value().method,"vendor")
db.ignoreCommon=false;db.ignorePoor=false
-- Confirm exclusions are applied before calling pricing or Pawn.
db.equipmentOnly=false;db.ignoreProfessionTools=true
itemID=2901;classID=2;subID=14;equipLoc="INVTYPE_WEAPONMAINHAND"
PawnShouldItemLinkHaveUpgradeArrow=function() error("Excluded item reached Pawn") end
eq(value().excluded,true);eq(value().values,nil)
itemID=7005;eq(value().excluded,true)
itemID=99999;subID=20;eq(value().excluded,true)
subID=15;db.ignoredItems[itemID]=true;eq(value().excluded,true)
C_Item.GetItemIconByID=function(id)eq(id,279985);return 12345 end
eq(LA.SalvagerIcon(),12345)
C_Item.GetItemIconByID=function()return nil end
GetItemIcon=function(id)eq(id,279985);return "legacy texture" end
eq(LA.SalvagerIcon(),"legacy texture")
GetItemIcon=function()return nil end
eq(LA.SalvagerIcon(),nil)
print("provider regression passed")
