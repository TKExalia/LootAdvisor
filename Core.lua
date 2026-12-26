local _, LA = ...
LA.VERSION = "0.1.7"
LA.AUCTION_FACTOR = 0.95
LA.SALVAGER_BONUS = 0.5
LA.Order = {"vendor", "auction", "disenchant", "salvager"}
LA.Methods = {
    vendor = {label="Vendor", letter="V", color={1, .77, .31}, icon="Interface\\Icons\\INV_Misc_Coin_02"},
    auction = {label="Auction", letter="A", color={.36, .75, 1}, icon="Interface\\Icons\\INV_Misc_Note_01"},
    disenchant = {label="Disenchant", letter="D", color={.80, .62, 1}, icon="Interface\\Icons\\INV_Enchant_Disenchant"},
    salvager = {label="Arcane Salvager", letter="S", color={.38, 1, .65}, icon="Interface\\Icons\\INV_Enchant_Disenchant"},
}
local defaults = {
    enabled=true, auction=true, disenchant=true, salvager=true, protectPawn=true,
    equipmentOnly=true, ignoreContainers=true, ignoreTrinkets=false, ignoreRelics=false, ignoreProfessionTools=true,
    ignoreCommon=false, ignorePoor=false,
    letterMarkers=false, distinctSalvagerIcon=false,
    altDE=true, requireComplete=true, iconTooltip=false, size=42, minGain=0,
}
function LA.Settings()
    if type(LootAdvisorDB) ~= "table" then LootAdvisorDB = {} end
    local db = LootAdvisorDB
    if type(db.ignoredItems)~="table" then db.ignoredItems={} end
    for k,v in pairs(defaults) do
        if type(db[k]) ~= type(v) then db[k]=v end
    end
    if not LA.Finite(db.minGain) then db.minGain=0 end
    if not LA.Finite(db.size) or db.size < 25 or db.size > 48 then db.size=42 end
    return db
end
-- Choose visuals without changing the valuation method. The default shared
-- disenchant icon intentionally represents both ordinary and Salvager DE.
function LA.MarkerVisual(method,settings)
    local data=LA.Methods[method]
    if not data then return nil end
    if settings.letterMarkers then return "letter",data.letter,data.color end
    local icon=data.icon
    if method=="salvager" and settings.distinctSalvagerIcon and LA.SalvagerIcon then
        icon=LA.SalvagerIcon() or icon
    end
    return "icon",icon
end
function LA.Plain(value)
    if type(issecretvalue) == "function" and issecretvalue(value) then return nil end
    return value
end
function LA.Finite(n)
    return type(n)=="number" and n>=0 and n<math.huge
end
function LA.Round(n) return math.floor(n+0.5) end
function LA.Safe(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok then return LA.Plain(value) end
end
local dustOrEssence = {
    [10940]=true, [11083]=true, [11137]=true, [11176]=true, [16204]=true,
    [10938]=true, [10939]=true, [10998]=true, [11082]=true, [11134]=true,
    [11135]=true, [11174]=true, [11175]=true, [16202]=true, [16203]=true,
}
-- Community model: increase expected quantity, not the outcome probability.
-- Use full precision until rounding the total, and never count unknown prices as zero.
function LA.ExpectedDE(outcomes, price)
    if type(outcomes)~="table" or #outcomes==0 then return nil,nil,"No disenchant data" end
    local normal, boosted, probability=0,0,0
    for _,o in ipairs(outcomes) do
        if type(o)~="table" then return nil,nil,"Invalid disenchant data" end
        local id,p,lo,hi=LA.Plain(o.itemId),LA.Plain(o.probability),LA.Plain(o.minQuantity),LA.Plain(o.maxQuantity)
        if not LA.Finite(id) or id<1 or id%1~=0 or not LA.Finite(p) or p>100
            or not LA.Finite(lo) or lo<1 or not LA.Finite(hi) or hi<lo then
            return nil,nil,"Invalid disenchant data"
        end
        if p>0 then
            local quote=price(id)
            if not LA.Finite(quote) or quote<=0 then return nil,nil,"Missing material price ("..id..")" end
            local weighted=p/100*quote*LA.AUCTION_FACTOR
            local base=weighted*(lo+hi)/2
            normal=normal+base
            boosted=boosted+base+(dustOrEssence[id] and weighted*LA.SALVAGER_BONUS or 0)
            probability=probability+p
        end
    end
    -- Buddy supplies mutually exclusive outcome probabilities in percent.
    if math.abs(probability-100)>0.25 then return nil,nil,"Incomplete outcome probabilities" end
    return LA.Round(normal),LA.Round(boosted)
end
-- Explicit IDs rather than translated names. Include the Forever quest
-- and alternate tools that are easily mistaken for expendable weapons.
local professionTools={
    [2901]=true,   -- Mining Pick
    [7005]=true,   -- Skinning Knife
    [12709]=true,  -- Pip's Skinner (Finkle's in Classic)
    [269716]=true, -- Keen Skinning Knife
    [287069]=true, -- Yeti Skinner
    [19901]=true,  -- Zulian Slicer (Classic/client record; future protection)
    [259229]=true, -- Vindael's Spectral Pickaxe
    [260811]=true, -- Gnomish Army Knife (client record; if available)
    [5956]=true,   -- Blacksmith Hammer
    [6219]=true,   -- Arclight Spanner
    [10498]=true,  -- Gyromatic Micro-Adjustor
    [6218]=true, [6339]=true, [11130]=true, [11145]=true, [16207]=true, -- Runed rods
}
function LA.IsProfessionTool(item)
    if item.id and professionTools[item.id] then return true end
    -- Weapon subclass 20 is a fishing pole, including rare/special poles.
    return (item.classID==2 and item.subID==20)
        or item.equipLoc=="INVTYPE_PROFESSION_TOOL"
        or item.equipLoc=="INVTYPE_PROFESSION_GEAR"
end
function LA.ParseItemID(value)
    if type(value)~="string" then return nil end
    local id=tonumber(value:match("^%s*(%d+)%s*$") or value:match("item:(%d+)"))
    if LA.Finite(id) and id>=1 and id<=2147483647 and id%1==0 then return id end
end
-- Item class catches regular/profession bags and quivers (including ammo pouches).
-- Equip location also covers clients reporting a reagent-bag slot separately.
function LA.IsContainer(item)
    local slot=item.equipLoc
    return item.classID==1 or item.classID==11 or slot=="INVTYPE_BAG"
        or slot=="INVTYPE_QUIVER" or slot=="INVTYPE_REAGENTBAG" or slot=="INVTYPE_REAGENT_BAG"
end
-- Equipped-slot filtering is independent of category exclusions and DE eligibility.
function LA.InScope(item, settings)
    local slot=item.equipLoc
    if item.id and settings.ignoredItems and settings.ignoredItems[item.id] then return false end
    if settings.ignoreProfessionTools and LA.IsProfessionTool(item) then return false end
    if settings.ignoreContainers and LA.IsContainer(item) then return false end
    if settings.ignoreCommon and item.quality==1 then return false end
    if settings.ignorePoor and item.quality==0 then return false end
    if settings.equipmentOnly and (type(slot)~="string" or slot=="" or slot=="INVTYPE_NON_EQUIP_IGNORE") then return false end
    if settings.ignoreTrinkets and slot=="INVTYPE_TRINKET" then return false end
    if settings.ignoreRelics and slot=="INVTYPE_RELIC" then return false end
    if (settings.ignoreTrinkets or settings.ignoreRelics) and type(slot)~="string" then return false end
    return true
end
function LA.IsEquipment(item)
    return (item.classID==2 or item.classID==4) and
        (item.quality==2 or item.quality==3 or item.quality==4)
end
-- Actual slot binding matters: a previously equipped BoE is not auctionable.
function LA.Transferable(item)
    return item.bound==false and (item.bindType==0 or item.bindType==2 or item.bindType==3)
end
function LA.Choose(item, values, settings, pawn)
    if not settings.enabled or (settings.protectPawn and pawn~=false) then return nil end
    if not LA.InScope(item,settings) or item.bound==nil or item.bindType==nil then return nil end
    local allowed = {
        vendor=true,
        auction=settings.auction and LA.Transferable(item) and item.quality~=0,
        disenchant=settings.disenchant and item.canDE,
        salvager=settings.salvager and item.canDE,
    }
    local best
    for _,method in ipairs(LA.Order) do
        if allowed[method] then
            local value=values[method]
            if not LA.Finite(value) then
                if settings.requireComplete then return nil end
            elseif value>0 and (not best or value>values[best]) then
                best=method
            end
        end
    end
    -- A threshold is an absolute copper premium over the guaranteed vendor price.
    if best and best~="vendor" and LA.Finite(values.vendor) and values.vendor>0
        and values[best]-values.vendor<settings.minGain then
        return "vendor"
    end
    return best
end
