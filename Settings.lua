local _, LA = ...
local options={
    {"enabled","Show inventory recommendations"},
    {"letterMarkers","Use letters instead of game icons"},
    {"distinctSalvagerIcon","Use a separate Arcane Salvager game icon"},
    {"equipmentOnly","Only show icons on equippable items"},
    {"ignoreTrinkets","Ignore trinkets"},
    {"ignoreRelics","Ignore relics"},
    {"auction","Consider direct Auction House resale"},
    {"disenchant","Consider ordinary disenchanting"},
    {"salvager","Consider future Arcane Salvager disenchanting"},
    {"protectPawn","Hide recommendations on Pawn upgrades"},
    {"altDE","Allow tradeable gear to be disenchanted on another character"},
    {"requireComplete","Hide icons when an enabled eligible price is missing"},
    {"iconTooltip","Show a separate valuation tooltip over the icon"},
}
local settingsFrame
local function msg(s) print("|cff66ccffLootAdvisor:|r "..s) end
local function changed()
    if LA.Invalidate then LA.Invalidate() end
end
local function createSettings()
    if settingsFrame then return settingsFrame end
    local f=CreateFrame("Frame","LootAdvisorSettings",UIParent,"BasicFrameTemplateWithInset")
    f:SetSize(450,150+#options*30)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",f.StartMoving)
    f:SetScript("OnDragStop",f.StopMovingOrSizing)
    local heading=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    heading:SetPoint("TOP",0,-8)
    heading:SetText("LootAdvisor "..LA.VERSION)
    local boxes={}
    for i,option in ipairs(options) do
        local key,label=option[1],option[2]
        local box=CreateFrame("CheckButton",nil,f,"UICheckButtonTemplate")
        box:SetPoint("TOPLEFT",16,-32-(i-1)*30)
        local text=box:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
        text:SetPoint("LEFT",box,"RIGHT",3,0)
        text:SetText(label)
        box:SetScript("OnClick",function(self) LA.Settings()[key]=not not self:GetChecked(); changed() end)
        boxes[key]=box
    end
    local note=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    note:SetPoint("TOPLEFT",23,-32-#options*30)
    note:SetWidth(398)
    note:SetJustifyH("LEFT")
    note:SetText("Letters: V Vendor, A Auction, D Disenchant, S Salvager.\nGame icons share Disenchant by default. Salvager can mean save for later.\nAll AH values deduct 5%; material prices are always used for DE.")
    local help=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    help:SetPoint("TOPLEFT",23,-94-#options*30)
    help:SetText("/la size 25-48   |   /la gain <silver>   |   /la status")
    f:SetScript("OnShow",function()
        local db=LA.Settings()
        for k,box in pairs(boxes) do box:SetChecked(db[k]) end
    end)
    f:Hide()
    settingsFrame=f
    return f
end
function LA.Command(input)
    local command,arg=(input or ""):match("^%s*(%S*)%s*(.-)%s*$")
    command=command:lower()
    local db=LA.Settings()
    if command=="status" then
        msg(LA.VERSION.." | Auctionator "..(LA.AuctionAPI() and "ready" or "unavailable")
            .." | Buddy "..(LA.BuddyAPI() and "ready" or "unavailable")
            .." | Pawn "..(type(PawnIsReady)=="function" and "installed" or "not installed")
            .." | Disenchant "..(LA.KnowsDE() and "known" or "not known")
            .." | Salvager buff "..(LA.SalvagerActive() and "active" or "not detected"))
        msg("Icons "..(db.enabled and "on" or "off").." | AH "..(db.auction and "on" or "off")
            .." | DE "..(db.disenchant and "on" or "off").." | S "..(db.salvager and "on" or "off")
            .." | Pawn protection "..(db.protectPawn and "on" or "off"))
        msg("Equippable only "..(db.equipmentOnly and "on" or "off")
            .." | Ignore trinkets "..(db.ignoreTrinkets and "on" or "off")
            .." | Ignore relics "..(db.ignoreRelics and "on" or "off"))
        msg("Marker style "..(db.letterMarkers and "letters" or "game icons")
            .." | Distinct Salvager icon "..(db.distinctSalvagerIcon and "on" or "off"))
    elseif command=="on" or command=="off" then
        db.enabled=command=="on"; changed()
    elseif command=="size" then
        local n=tonumber(arg)
        if not LA.Finite(n) or n<25 or n>48 then msg("Use /la size 25-48"); return end
        db.size=n; changed()
    elseif command=="gain" then
        local n=tonumber(arg)
        if not LA.Finite(n) or n>1000000 then msg("Use /la gain <minimum profit in silver>"); return end
        db.minGain=LA.Round(n*100); changed()
    elseif command=="refresh" then changed()
    elseif InCombatLockdown and InCombatLockdown() then msg("Settings available outside combat.")
    else
        local f=createSettings()
        if f:IsShown() then f:Hide() else f:Show() end
    end
end
