unpack=unpack or table.unpack
local LA={}
assert(loadfile("Core.lua"))("LootAdvisor",LA)
local timers,frames={},{}
local function noop() end
local Frame={}
Frame.__index=Frame
function Frame:SetScript(name,fn) self.scripts[name]=fn end
function Frame:HookScript(name,fn) self.scripts[name]=fn end
function Frame:Show() self.visible=true end
function Frame:Hide() self.visible=false end
function Frame:IsShown()return self.visible end
function Frame:IsVisible()return self.visible end
function Frame:GetWidth()return 36 end
function Frame:GetHeight()return 36 end
function Frame:GetFrameLevel()return 2 end
function Frame:GetID()return self.id end
function Frame:GetParent()return self.parent end
function Frame:GetName()return self.name end
function Frame:GetFont()return "font" end
function Frame:SetText(s)self.text=s end
function Frame:SetTexture(s)self.texture=s end
function Frame:SetPoint(...) self.point={...} end
function Frame:SetTextColor(...)self.color={...}end
for _,name in ipairs({"EnableMouse","SetFrameLevel","SetTexCoord","SetSize","SetFont","SetAllPoints","SetColorTexture","RegisterEvent"})do Frame[name]=noop end
local function new(parent)
    local f=setmetatable({parent=parent,scripts={},visible=true},Frame)
    return f
end
function Frame:CreateTexture(_,layer)
    local texture=new(self)
    if layer=="ARTWORK" then self.markerTexture=texture end
    return texture
end
function Frame:CreateFontString()self.label=new(self);return self.label end
function CreateFrame(_,_,parent)
    local f=new(parent);frames[#frames+1]=f;return f
end
C_Timer={After=function(_,fn)timers[#timers+1]=fn end}
local function flush(limit)
    local loops=0
    while #timers>0 do
        loops=loops+1
        assert(loops<(limit or 100),"timer loop")
        table.remove(timers,1)()
    end
end
function hooksecurefunc()end
local fighting=false
function InCombatLockdown()return fighting end
function IsLoggedIn()return true end
SlashCmdList={}
NUM_BAG_SLOTS=4
ContainerFrame1=new();ContainerFrame1.id=0;ContainerFrame1.name="ContainerFrame1";ContainerFrame1.size=4
local first,second,reagent,bank=new(ContainerFrame1),new(ContainerFrame1),new(ContainerFrame1),new(ContainerFrame1)
first.id=1;second.id=2;reagent.id=1;bank.id=3
Enum={BagIndex={ReagentBag=5}}
function reagent:GetBagID()return 5 end
function bank:GetBagID()return 6 end
ContainerFrame1Item1=first;ContainerFrame1Item2=second;ContainerFrame1Item3=reagent;ContainerFrame1Item4=bank
local inventory={[1]={link="a",bound=false},[2]={link="a",bound=true},[3]={link="b",bound=false}}
function LA.ReadSlot(bag,slot)
    assert(bag==0 or bag==5,"bank slot should not be read")
    local i=bag==5 and {link="reagent",bound=false} or inventory[slot]
    if i then return {link=i.link,bound=i.bound,bag=bag,slot=slot} end
end
local protected=false
local later=false
local calls=0
local hints={}
function LA.Evaluate(slot,settings,hint)
    calls=calls+1
    hints[slot.link]=hint
    if hint=="pending" then return nil,true end
    if hint==true then return {protected=true} end
    if slot.link=="reagent" and LA.Settings().equipmentOnly then return {excluded=true} end
    if later then return nil,true end
    if protected then return {protected=true} end
    return {method=slot.bound and "vendor" or "auction",item={},values={}}
end
local notify
PawnSpecIconsAPI={version=1,RegisterForUpdates=function(callback)notify=callback end}
function LA.AuctionAPI()end
function LA.ClearRequest()end
function LA.Command()end
assert(loadfile("Bags.lua"))("LootAdvisor",LA)
local eventFrame=frames[1]
local function fire(name,arg)eventFrame.scripts.OnEvent(eventFrame,name,arg);flush()end
local function marker(button)
    for _,f in ipairs(frames)do if f.parent==button then return f end end
end
flush()
assert(marker(first).point[1]=="TOPLEFT" and marker(first).point[3]=="TOPLEFT")
assert(marker(first).markerTexture.texture==LA.Methods.auction.icon and marker(first).visible)
assert(marker(second).markerTexture.texture==LA.Methods.vendor.icon and marker(second).visible)
assert(not marker(first).label.visible)
LA.Settings().letterMarkers=true;LA.Invalidate();flush()
assert(marker(first).label.text=="A" and marker(first).label.visible and not marker(first).markerTexture.visible)
assert(marker(second).label.text=="V")
LA.Settings().letterMarkers=false;LA.Invalidate();flush()
assert(marker(first).markerTexture.visible and not marker(first).label.visible)
LA.Settings().letterMarkers=true;LA.Invalidate();flush()
assert(not marker(bank))
assert(not marker(reagent))
assert(calls==12,"distinct binding needs distinct cached valuations across style refreshes")
assert(type(notify)=="function")
protected=true;notify();flush();assert(not marker(first).visible)
protected=false;notify();flush();assert(marker(first).visible)
LA.Settings().equipmentOnly=false;LA.Invalidate();flush()
assert(marker(reagent).visible and not marker(bank))
LA.Settings().equipmentOnly=true;LA.Invalidate();flush()
assert(not marker(reagent).visible)
inventory[1]=nil;fire("BAG_UPDATE_DELAYED")
assert(not marker(first).visible and marker(second).visible)
inventory[1]={link="b",bound=false};fire("BAG_UPDATE_DELAYED")
assert(marker(first).visible and marker(first).label.text=="A")
protected=true;fire("PLAYER_EQUIPMENT_CHANGED")
assert(not marker(first).visible and not marker(second).visible)
protected=false;fire("PLAYER_EQUIPMENT_CHANGED")
assert(marker(first).visible)
fighting=true;fire("PLAYER_REGEN_DISABLED");assert(not marker(first).visible)
fighting=false;fire("PLAYER_REGEN_ENABLED");assert(marker(first).visible)
later=true;fire("PLAYER_EQUIPMENT_CHANGED");assert(not marker(first).visible)
later=false;fire("GET_ITEM_INFO_RECEIVED",1);assert(marker(first).visible)
LA.Settings().enabled=false;LA.Invalidate();flush();assert(not marker(first).visible)
-- The verified stock cache avoids calling Pawn while respecting pending
-- and positive results. Unknown versions retain the normal provider path.
LA.Settings().enabled=true
PawnBags={IsEnabled=function()return true end,RefreshAll=function()end}
C_AddOns={GetAddOnMetadata=function()return "2.14.12" end}
first.UpgradeIcon=new(first);second.UpgradeIcon=new(second)
first.PawnLastCheckedItemLink="old";first.PawnLastCheckedRefresh=1
second.PawnLastCheckedItemLink="a";second.PawnLastCheckedRefresh=2
LA.Invalidate();flush()
assert(hints.b=="pending" and hints.a==true and not marker(first).visible and not marker(second).visible)
first.PawnLastCheckedItemLink="b";first.PawnLastCheckedRefresh=2;first.UpgradeIcon:Hide()
fire("GET_ITEM_INFO_RECEIVED",1)
assert(hints.b==false and marker(first).visible and not marker(second).visible)
C_AddOns.GetAddOnMetadata=function()return "unknown" end
LA.Invalidate();flush()
assert(hints.b==nil and hints.a==nil and marker(first).visible and marker(second).visible)
print("bag lifecycle and native arrow reuse regression passed")
