local LA={}
assert(loadfile("Core.lua"))("LootAdvisor",LA)
assert(loadfile("Providers.lua"))("LootAdvisor",LA)
local db=LA.Settings()
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local bound=false
local slotLink="|Hitem:8176::::::::|h[Nightscape Headband]|h"
C_Container={GetContainerItemInfo=function()return {stackCount=1,itemID=8176,hyperlink=slotLink,isBound=bound}end}
C_Item={GetItemInfo=function()return "Nightscape Headband",slotLink,2,41,36,"Armor","Leather",1,"INVTYPE_HEAD",1,100,4,1,2 end}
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
IsSpellKnown=function()return true end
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
print("provider regression passed")
