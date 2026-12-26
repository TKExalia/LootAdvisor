local LA={}
assert(loadfile("Core.lua"))("LootAdvisor",LA)
local db=LA.Settings()
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function outcome(id,p,min,max) return {itemId=id,probability=p,minQuantity=min,maxQuantity=max} end
local normal,boosted=LA.ExpectedDE({outcome(11137,75,2,5),outcome(11174,20,1,2),outcome(11177,5,1,1)},function(id)
    return ({[11137]=100,[11174]=200,[11177]=500})[id]
end)
eq(normal,330);eq(boosted,385)
local a,b=LA.ExpectedDE({outcome(14344,99.5,1,1),outcome(20725,.5,1,1)},function()return 100 end)
eq(a,95);eq(b,95)
eq(LA.ExpectedDE({outcome(11137,100,2,5)},function()end),nil)
eq(LA.ExpectedDE({outcome(11137,80,2,5)},function()return 100 end),nil)
eq(LA.ExpectedDE({outcome(11137,100,5,2)},function()return 100 end),nil)
local item={bound=false,bindType=2,quality=2,classID=4,canDE=true,equipLoc="INVTYPE_HEAD"}
local v={vendor=100,auction=500,disenchant=200,salvager=220}
eq(LA.Choose(item,v,db,false),"auction")
db.auction=false;eq(LA.Choose(item,v,db,false),"salvager")
eq(LA.Choose(item,v,db,true),nil)
eq(LA.Choose(item,v,db,nil),nil)
db.protectPawn=false;eq(LA.Choose(item,v,db,true),"salvager")
db.protectPawn=true
v.salvager=200;eq(LA.Choose(item,v,db,false),"disenchant")
v.disenchant=100;v.salvager=100;eq(LA.Choose(item,v,db,false),"vendor")
v.salvager=nil;eq(LA.Choose(item,v,db,false),nil)
db.requireComplete=false;eq(LA.Choose(item,v,db,false),"vendor")
db.requireComplete=true;v.salvager=110;db.minGain=11;eq(LA.Choose(item,v,db,false),"vendor")
db.minGain=0;db.auction=true
item.bound=true;eq(LA.Choose(item,v,db,false),"salvager")
item.canDE=false;eq(LA.Choose(item,v,db,false),"vendor")
item.bound=nil;eq(LA.Choose(item,v,db,false),nil)
item.bound=false;item.bindType=1;eq(LA.Choose(item,v,db,false),"vendor")
-- Scope defaults and independent category filters.
eq(db.equipmentOnly,true);eq(db.ignoreTrinkets,false);eq(db.ignoreRelics,false);eq(db.ignoreContainers,true)
item.equipLoc="";eq(LA.Choose(item,v,db,false),nil)
db.equipmentOnly=false;eq(LA.Choose(item,v,db,false),"vendor")
db.equipmentOnly=true
item.equipLoc="INVTYPE_TRINKET";db.ignoreTrinkets=true;eq(LA.Choose(item,v,db,false),nil)
item.equipLoc="INVTYPE_RELIC";eq(LA.Choose(item,v,db,false),"vendor")
db.ignoreRelics=true;eq(LA.Choose(item,v,db,false),nil)
item.equipLoc="INVTYPE_TRINKET";db.ignoreTrinkets=false;eq(LA.Choose(item,v,db,false),"vendor")
-- Storage bags are excluded by either item class or equip location.
for _,slot in ipairs({"INVTYPE_BAG","INVTYPE_QUIVER","INVTYPE_REAGENTBAG","INVTYPE_REAGENT_BAG"}) do
    item.equipLoc=slot
    eq(LA.Choose(item,v,db,false),nil)
    db.ignoreContainers=false;eq(LA.Choose(item,v,db,false),"vendor")
    db.ignoreContainers=true
end
db.equipmentOnly=false
item.equipLoc=""
for _,class in ipairs({1,11}) do
    item.classID=class
    eq(LA.Choose(item,v,db,false),nil)
    db.ignoreContainers=false;eq(LA.Choose(item,v,db,false),"vendor")
    eq(LA.Settings().ignoreContainers,false)
    db.ignoreContainers=true
end
item.classID=15;eq(LA.Choose(item,v,db,false),"vendor")
item.classID=4;db.equipmentOnly=true
item.equipLoc="INVTYPE_HEAD";eq(LA.Choose(item,v,db,false),"vendor")
-- Common and Poor filters are independent and opt-in per character.
eq(db.ignoreCommon,false);eq(db.ignorePoor,false)
for _,equipmentOnly in ipairs({true,false}) do
    db.equipmentOnly=equipmentOnly
    for _,ignoreCommon in ipairs({true,false}) do
        for _,ignorePoor in ipairs({true,false}) do
            db.ignoreCommon=ignoreCommon;db.ignorePoor=ignorePoor
            for quality=0,4 do
                item.quality=quality
                local excluded=(quality==1 and ignoreCommon) or (quality==0 and ignorePoor)
                eq(LA.InScope(item,db),not excluded)
                local method=LA.Choose(item,v,db,false)
                if excluded then eq(method,nil) else eq(method,"vendor") end
            end
        end
    end
end
db.ignoreCommon=true;db.ignorePoor=false
eq(LA.Settings().ignoreCommon,true);eq(LA.Settings().ignorePoor,false)
db.ignoreCommon=false;db.ignorePoor=false;db.equipmentOnly=true;item.quality=2
-- Other scope filters are independent of equippable-only and DE eligibility.
item.equipLoc="INVTYPE_WEAPONMAINHAND";item.classID=2;item.subID=14
for _,id in ipairs({2901,7005,12709,269716,287069,259229,260811,5956,6219,10498,6218}) do
    item.id=id;eq(LA.Choose(item,v,db,false),nil)
end
item.id=999999;item.subID=20;eq(LA.Choose(item,v,db,false),nil)
item.subID=15;eq(LA.Choose(item,v,db,false),"vendor")
db.ignoredItems[item.id]=true;eq(LA.Choose(item,v,db,false),nil)
db.ignoreProfessionTools=false;eq(LA.Choose(item,v,db,false),nil)
db.ignoredItems[item.id]=nil;eq(LA.Choose(item,v,db,false),"vendor")
item.id=2901;eq(LA.Choose(item,v,db,false),"vendor")
eq(LA.ParseItemID(" 2901 "),2901)
eq(LA.ParseItemID("|Hitem:7005:0|h[Skinning Knife]|h"),7005)
eq(LA.ParseItemID("no"),nil);eq(LA.ParseItemID("0"),nil)
db.enabled=false;eq(LA.Choose(item,v,db,false),nil)
-- Shared visual, not shared valuation. Letters always distinguish D/S.
local style,icon=LA.MarkerVisual("vendor",db)
eq(style,"icon");eq(icon,LA.Methods.vendor.icon)
local _,de=LA.MarkerVisual("disenchant",db)
local _,sal=LA.MarkerVisual("salvager",db);eq(de,sal)
db.distinctSalvagerIcon=true
local _,fallback=LA.MarkerVisual("salvager",db);eq(fallback,de)
LA.SalvagerIcon=function()return 12345 end
local _,distinct=LA.MarkerVisual("salvager",db);eq(distinct,12345)
db.letterMarkers=true
local mode,letter=LA.MarkerVisual("salvager",db)
eq(mode,"letter");eq(letter,"S")
local _,d=LA.MarkerVisual("disenchant",db);eq(d,"D")
-- Commands persist per-character ID protection independently of tool filter.
assert(loadfile("Settings.lua"))("LootAdvisor",LA)
local invalidations=0
LA.Invalidate=function()invalidations=invalidations+1 end
local originalPrint=print
print=function()end
LA.Command("ignore |Hitem:12345:0|h[Keep this]|h")
eq(db.ignoredItems[12345],true);eq(invalidations,1)
LA.Command("ignored")
LA.Command("unignore 12345");eq(db.ignoredItems[12345],nil);eq(invalidations,2)
LA.Command("ignore not-an-item");eq(invalidations,2)
print=originalPrint
print("core regression passed")
