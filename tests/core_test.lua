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
eq(db.equipmentOnly,true);eq(db.ignoreTrinkets,false);eq(db.ignoreRelics,false)
item.equipLoc="";eq(LA.Choose(item,v,db,false),nil)
db.equipmentOnly=false;eq(LA.Choose(item,v,db,false),"vendor")
db.equipmentOnly=true
item.equipLoc="INVTYPE_TRINKET";db.ignoreTrinkets=true;eq(LA.Choose(item,v,db,false),nil)
item.equipLoc="INVTYPE_RELIC";eq(LA.Choose(item,v,db,false),"vendor")
db.ignoreRelics=true;eq(LA.Choose(item,v,db,false),nil)
item.equipLoc="INVTYPE_TRINKET";db.ignoreTrinkets=false;eq(LA.Choose(item,v,db,false),"vendor")
item.equipLoc="INVTYPE_BAG";eq(LA.Choose(item,v,db,false),"vendor")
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
print("core regression passed")
