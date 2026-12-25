local _, LA = ...
local requested={}
local function itemAPI()
    return C_Item and C_Item.GetItemInfo or GetItemInfo
end
function LA.RequestItem(id)
    if not id or requested[id] then return end
    requested[id]=true
    if C_Item then LA.Safe(C_Item.RequestLoadItemDataByID,id) end
end
function LA.ClearRequest(id)
    -- Keep a request deduplicated until metadata is actually readable. The
    -- load notification can arrive before every field becomes available.
end
local function getBound(info, bag, slot)
    local bound=LA.Plain(info.isBound)
    if type(bound)=="boolean" then return bound end
    if ItemLocation and ItemLocation.CreateFromBagAndSlot and C_Item then
        local loc=LA.Safe(ItemLocation.CreateFromBagAndSlot,ItemLocation,bag,slot)
        if loc then
            bound=LA.Safe(C_Item.IsBound,loc)
            if type(bound)=="boolean" then return bound end
        end
    end
end
function LA.ReadSlot(bag,slot)
    if not C_Container or not C_Container.GetContainerItemInfo then return nil end
    local info=LA.Safe(C_Container.GetContainerItemInfo,bag,slot)
    if type(info)~="table" then return nil end
    local count,id,link=LA.Plain(info.stackCount),LA.Plain(info.itemID),LA.Plain(info.hyperlink)
    if not LA.Finite(count) or count<1 then return nil end
    if type(link)~="string" then LA.RequestItem(id); return nil,true end
    id=id or tonumber(link:match("item:(%d+)"))
    if not id then return nil,true end
    return {bag=bag,slot=slot,id=id,link=link,count=count,bound=getBound(info,bag,slot)}
end
function LA.ReadMetadata(slot)
    local fn=itemAPI()
    if type(fn)~="function" then return nil end
    local ok,name,link,quality,level,required,itype,subtype,stack,equip,texture,copper,classID,subID,bindType=pcall(fn,slot.link)
    if not ok then return nil end
    name,quality,copper,classID,subID,bindType,equip=LA.Plain(name),LA.Plain(quality),LA.Plain(copper),LA.Plain(classID),LA.Plain(subID),LA.Plain(bindType),LA.Plain(equip)
    if type(name)~="string" or not LA.Finite(quality) or not LA.Finite(copper)
        or not LA.Finite(classID) or not LA.Finite(subID) or not LA.Finite(bindType) or type(equip)~="string" then
        LA.RequestItem(slot.id); return nil
    end
    if slot.id then requested[slot.id]=nil end
    return {name=name,quality=quality,classID=classID,subID=subID,bindType=bindType,vendor=copper,equipLoc=equip,
        bound=slot.bound,id=slot.id,link=slot.link}
end
function LA.KnowsDE()
    if C_SpellBook and Enum and Enum.SpellBookSpellBank then
        local known=LA.Safe(C_SpellBook.IsSpellKnown,13262,Enum.SpellBookSpellBank.Player)
        if type(known)=="boolean" then return known end
    end
    local known=LA.Safe(IsSpellKnown,13262)
    if type(known)=="boolean" then return known end
    return LA.Safe(IsPlayerSpell,13262)==true
end
function LA.SalvagerIcon()
    -- Resolve the actual Forever item icon through the game client. Fallback
    -- is supplied by MarkerVisual if the item icon is not yet available.
    local icon=C_Item and LA.Safe(C_Item.GetItemIconByID,279985)
    if not icon then icon=LA.Safe(GetItemIcon,279985) end
    if (type(icon)=="number" and icon>0) or (type(icon)=="string" and icon~="") then return icon end
end
function LA.SalvagerActive()
    local aura=C_UnitAuras and LA.Safe(C_UnitAuras.GetPlayerAuraBySpellID,1283701)
    return type(aura)=="table"
end
function LA.AuctionAPI()
    return Auctionator and Auctionator.API and Auctionator.API.v1
end
function LA.BuddyAPI()
    return DisenchantBuddy and DisenchantBuddy.API and DisenchantBuddy.API.v1
end
local function validQuote(quote)
    return LA.Finite(quote) and quote>0 and quote or nil
end
function LA.AuctionQuote(link)
    local api=LA.AuctionAPI()
    -- Link-based lookup preserves suffixes; do not fall back to a generic
    -- item-ID quote for equipment.
    return api and validQuote(LA.Safe(api.GetAuctionPriceByItemLink,"LootAdvisor",link))
end
function LA.MaterialQuote(id)
    local api=LA.AuctionAPI()
    if not api then return nil end
    if type(api.GetAuctionPriceByItemID)=="function" then
        return validQuote(LA.Safe(api.GetAuctionPriceByItemID,"LootAdvisor",id))
    end
    return validQuote(LA.Safe(api.GetAuctionPriceByItemLink,"LootAdvisor","item:"..id))
end
function LA.PawnUpgrade(link, isGear, nativeEligible)
    if not isGear then return false end
    local loaded=(C_AddOns and LA.Safe(C_AddOns.IsAddOnLoaded,"Pawn")) or
        type(PawnIsReady)=="function"
    if not loaded then return false end
    -- Fail closed until Pawn has evaluated the exact link. Never score items
    -- independently or mutate Pawn/PawnSpecIcons saved variables.
    if LA.Safe(PawnIsReady)~=true then return nil end
    if nativeEligible=="pending" then return nil end
    local arrow=nativeEligible
    if type(arrow)~="boolean" then
        if type(PawnShouldItemLinkHaveUpgradeArrow)~="function" then return nil end
        arrow=LA.Safe(PawnShouldItemLinkHaveUpgradeArrow,link,true)
    end
    if type(arrow)~="boolean" then return nil end
    if arrow then return true end
    -- The optional companion can identify an additional 2H upgrade that
    -- Pawn's native advisor suppresses. Unknown scores must not invite disposal.
    local api=PawnSpecIconsAPI
    if api and api.version==1 and type(api.GetCrossWeaponUpgrades)=="function" then
        local upgrades=LA.Safe(api.GetCrossWeaponUpgrades,link)
        if type(upgrades)~="table" then return nil end
        return #upgrades>0
    end
    return false
end
function LA.Evaluate(slot, settings, nativeEligible)
    local item=LA.ReadMetadata(slot)
    if not item or item.bound==nil then return nil,true end
    if not LA.InScope(item,settings) then return {item=item,excluded=true} end
    local gear=LA.IsEquipment(item)
    local pawn=false
    if settings.protectPawn then pawn=LA.PawnUpgrade(item.link,item.classID==2 or item.classID==4,nativeEligible) end
    if pawn==nil then return nil,true end
    if pawn then return {item=item,protected=true} end
    item.canDE=gear and (LA.KnowsDE() or (settings.altDE and LA.Transferable(item)))
    local values,reasons={vendor=item.vendor},{}
    if LA.Transferable(item) and item.quality~=0 then
        local quote=LA.AuctionQuote(item.link)
        values.auction=quote and LA.Round(quote*LA.AUCTION_FACTOR)
        reasons.auction=not quote and "No Auctionator quote" or nil
    else reasons.auction="Not auctionable" end
    if item.canDE then
        local buddy=LA.BuddyAPI()
        local outcomes=buddy and LA.Safe(buddy.GetDisenchantResults,"LootAdvisor",item.id)
        values.disenchant,values.salvager,reasons.disenchant=LA.ExpectedDE(outcomes,LA.MaterialQuote)
        reasons.salvager=reasons.disenchant
    else
        reasons.disenchant=gear and "Needs an eligible enchanter" or "Not disenchantable gear"
        reasons.salvager=reasons.disenchant
    end
    return {item=item,values=values,reasons=reasons,
        method=LA.Choose(item,values,settings,pawn)}
end
