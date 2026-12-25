local _, LA = ...
local overlays=setmetatable({}, {__mode="k"})
local hooked=setmetatable({}, {__mode="k"})
local cache,attempts={},{}
local running,queued,retries,serial=false,false,0,0
local subscribed,pawnHooked=false,false
local MAX_RETRIES,PER_PASS=55,12
local scan,schedule
local function combat() return InCombatLockdown and InCombatLockdown() end
local function clear(button)
    local o=overlays[button]
    if o then o.frame:Hide(); o.key=nil; o.result=nil end
end
local function clearAll()
    for button in pairs(overlays) do clear(button) end
end
local function render(button,key,result,slot)
    if not result or not result.method then clear(button); return end
    local o=overlays[button]
    if not o then
        local frame=CreateFrame("Frame",nil,button)
        frame:EnableMouse(false)
        frame:SetFrameLevel(button:GetFrameLevel()+6)
        frame:SetPoint("TOPLEFT",button,"TOPLEFT",1,-1)
        local bg=frame:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints(); bg:SetColorTexture(.025,.025,.035,.94)
        local icon=frame:CreateTexture(nil,"ARTWORK")
        icon:SetPoint("TOPLEFT",frame,"TOPLEFT",1,-1)
        icon:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",-1,1)
        icon:SetTexCoord(.08,.92,.08,.92)
        icon:Hide()
        local text=frame:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
        text:SetPoint("CENTER")
        o={frame=frame,text=text,icon=icon}
        overlays[button]=o
    end
    local settings=LA.Settings()
    local size=math.max(8,math.floor(math.min(button:GetWidth(),button:GetHeight())*settings.size/100))
    local style,visual,color=LA.MarkerVisual(result.method,settings)
    if o.size~=size then
        o.frame:SetSize(size,size)
        local font=o.text:GetFont()
        if font then o.text:SetFont(font,math.max(8,math.floor(size*.78)),"OUTLINE") end
        o.size=size
    end
    if o.style~=style or o.visual~=visual then
        if style=="letter" then
            o.icon:Hide()
            o.text:SetText(visual)
            o.text:SetTextColor(unpack(color))
            o.text:Show()
        else
            o.text:Hide()
            o.icon:SetTexture(visual)
            o.icon:Show()
        end
        o.style,o.visual=style,visual
    end
    o.key,o.result,o.slot=key,result,slot
    if not o.frame:IsShown() then o.frame:Show() end
end
local function eachFrame(fn)
    if ContainerFrameCombinedBags then fn(ContainerFrameCombinedBags) end
    for i=1,(NUM_TOTAL_BAG_FRAMES or NUM_CONTAINER_FRAMES or 13) do
        local f=_G["ContainerFrame"..i]
        if f then fn(f) end
    end
end
local function eachButton(frame,fn)
    if not frame:IsVisible() then return end
    if type(frame.EnumerateValidItems)=="function" then
        for _,button in frame:EnumerateValidItems() do if button then fn(button) end end
    elseif frame.GetName and frame:GetName() and type(frame.size)=="number" then
        for i=1,frame.size do
            local button=_G[frame:GetName().."Item"..i]
            if button then fn(button) end
        end
    end
end
local function bagSlot(button)
    if button.isExtended or not button:IsVisible() or not button.GetID then return end
    local parent=button:GetParent()
    local bag=button.GetBagID and LA.Safe(button.GetBagID,button)
        or parent and parent.GetID and LA.Safe(parent.GetID,parent)
    local slot=LA.Safe(button.GetID,button)
    -- The Forever reagent bag is a separate carried container, not part of
    -- NUM_BAG_SLOTS. Prefer its enum; reject bank and other containers.
    local reagentBag=Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag
        or REAGENTBAG_CONTAINER or 5
    if not LA.Finite(bag) or bag%1~=0 or (bag>(NUM_BAG_SLOTS or 4) and bag~=reagentBag)
        or not LA.Finite(slot) or slot<1 or slot%1~=0 then return end
    return bag,slot
end
local function request()
    retries=0
    schedule(0)
end
local function hookFrame(frame)
    if hooked[frame] then return end
    hooked[frame]=true
    frame:HookScript("OnShow",request)
    frame:HookScript("OnHide",request)
    if type(frame.UpdateItems)=="function" then hooksecurefunc(frame,"UpdateItems",request) end
end
-- Read-only bridge for the verified Pawn 2.14.12 stock bag implementation.
-- A nil cache stamp or a different hyperlink means Pawn has not finished;
-- the displayed arrow alone can still belong to the previous item.
local function stockPawnAdvisor()
    if PawnIsAThirdPartyBagRegistered or not PawnBags
        or type(PawnBags.IsEnabled) ~= "function" then return false end
    local ok, enabled = pcall(PawnBags.IsEnabled, PawnBags)
    if not ok or not enabled then return false end
    local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
    if type(metadata) ~= "function" then return false end
    local found, version = pcall(metadata, "Pawn", "Version")
    return found and version == "2.14.12"
end

local function nativeArrow(button, link, stock)
    local icon = button.UpgradeIcon
    if not stock or not icon or type(icon.IsShown) ~= "function" then return nil end
    if button.PawnLastCheckedItemLink ~= link or type(button.PawnLastCheckedRefresh) ~= "number" then
        return "pending"
    end
    return not not icon:IsShown()
end

local function slotKey(slot)
    return slot.link.."|"..tostring(slot.bound)
end
scan=function()
    if combat() or not LA.Settings().enabled then clearAll(); return false end
    local visited,slots,waiting,unique,active={},{},{},{},{}
    local pending=false
    local stock=stockPawnAdvisor()
    local function visit(button)
        if visited[button] then return end
        visited[button]=true
        local bag,id=bagSlot(button)
        if bag==nil then clear(button); return end
        local slot,unresolved=LA.ReadSlot(bag,id)
        if not slot or slot.bound==nil then
            clear(button)
            if unresolved or slot then pending=true end
            return
        end
        local key=slotKey(slot)
        active[key]=true
        slots[#slots+1]={button=button,key=key,slot=slot}
        if cache[key]==nil then
            local native=nativeArrow(button,slot.link,stock)
            local row=unique[key]
            if not row then
                row={key=key,slot=slot,native=native}
                unique[key]=row
                waiting[#waiting+1]=row
            elseif type(native)=="boolean" and row.native~=true then
                row.native=native
            end
        end
    end
    eachFrame(function(frame) hookFrame(frame); eachButton(frame,visit) end)
    for key in pairs(cache) do if not active[key] then cache[key]=nil end end
    for key in pairs(attempts) do if not active[key] then attempts[key]=nil end end
    table.sort(waiting,function(a,b)
        local x,y=attempts[a.key] or 0,attempts[b.key] or 0
        if x==y then return a.key<b.key end
        return x<y
    end)
    local settings=LA.Settings()
    for i=1,math.min(#waiting,PER_PASS) do
        local row=waiting[i]
        serial=serial+1; attempts[row.key]=serial
        local result=LA.Evaluate(row.slot,settings,row.native)
        if result then cache[row.key]=result end
    end
    for _,row in ipairs(slots) do
        local result=cache[row.key]
        if result then render(row.button,row.key,result,row.slot)
        else clear(row.button); pending=true end
    end
    for button in pairs(overlays) do if not visited[button] then clear(button) end end
    return pending
end
schedule=function(delay)
    if queued then return end
    queued=true
    C_Timer.After(delay,function()
        queued=false
        if scan() and retries<MAX_RETRIES then retries=retries+1; schedule(.12) end
    end)
end
function LA.Invalidate()
    cache={}
    -- For safety, never retain a disposal marker while Pawn is re-evaluating.
    -- Revalidation runs in a deferred pass, outside native update stacks.
    request()
end

local tooltip,lastTooltip,lastResult
local function hideTooltip()
    if tooltip and tooltip:IsShown() then tooltip:Hide() end
    lastTooltip,lastResult=nil,nil
end
local function goldText(copper)
    if not LA.Finite(copper) then return nil end
    return string.format("|cffffd45a%dg|r |cffcccccc%02ds|r |cffcc8855%02dc|r",
        math.floor(copper/10000),math.floor(copper/100)%100,copper%100)
end
local function tooltipUpdate()
    local db=LA.Settings()
    if combat() or not db.enabled or not db.iconTooltip then hideTooltip(); return end
    local hovered
    for button,o in pairs(overlays) do
        if button:IsVisible() and o.frame:IsVisible() and o.result then
            local over=LA.Safe(MouseIsOver,o.frame)
            if over==nil then over=LA.Safe(o.frame.IsMouseOver,o.frame) end
            if over then
                -- Revalidate the physical slot before using cached data.
                local s=LA.ReadSlot(o.slot.bag,o.slot.slot)
                if s and slotKey(s)==o.key then hovered=o; break end
            end
        end
    end
    if not hovered then hideTooltip(); return end
    if lastTooltip==hovered and lastResult==hovered.result and tooltip and tooltip:IsShown() then return end
    if not tooltip then
        tooltip=CreateFrame("GameTooltip","LootAdvisorValueTooltip",UIParent,"GameTooltipTemplate")
        tooltip:EnableMouse(false)
        tooltip:SetFrameStrata("TOOLTIP")
    end
    tooltip:SetOwner(hovered.frame,"ANCHOR_LEFT")
    tooltip:ClearLines()
    local r=hovered.result
    tooltip:AddLine(r.item.name,1,1,1)
    for _,method in ipairs(LA.Order) do
        local value=r.values[method]
        local label=LA.Methods[method].label
        if method~="vendor" and not db[method] then label=label.." (excluded)" end
        local selected=method==r.method
        tooltip:AddDoubleLine(label,goldText(value) or (r.reasons[method] or "Unavailable"),
            selected and .4 or .75,selected and 1 or .75,selected and .6 or .75,1,1,1)
    end
    tooltip:AddLine("Estimated net per item; AH cut 5%.",.7,.7,.7)
    if r.method=="salvager" then
        tooltip:AddLine(LA.SalvagerActive() and "Salvager buff active" or "Save for an Arcane Salvager",.4,1,.65)
    end
    tooltip:Show()
    lastTooltip,lastResult=hovered,r
end
local companionSubscribed
local function providers()
    local companion=PawnSpecIconsAPI
    if not companionSubscribed and companion and companion.version==1 and type(companion.RegisterForUpdates)=="function" then
        companionSubscribed=pcall(companion.RegisterForUpdates,LA.Invalidate)
    end
    local api=LA.AuctionAPI()
    if not subscribed and api and type(api.RegisterForDBUpdate)=="function" then
        subscribed=pcall(api.RegisterForDBUpdate,"LootAdvisor",LA.Invalidate)
    end
    if not pawnHooked and PawnBags and type(PawnBags.RefreshAll)=="function" then
        hooksecurefunc(PawnBags,"RefreshAll",LA.Invalidate)
        pawnHooked=true
    end
end
local function start()
    if running then return end
    running=true
    LA.Settings()
    eachFrame(hookFrame)
    if type(ContainerFrame_Update)=="function" then hooksecurefunc("ContainerFrame_Update",request) end
    if ContainerFrameMixin and type(ContainerFrameMixin.UpdateItems)=="function" then
        hooksecurefunc(ContainerFrameMixin,"UpdateItems",request)
    end
    providers()
    SLASH_LOOTADVISOR1="/la"
    SLASH_LOOTADVISOR2="/lootadvisor"
    SlashCmdList.LOOTADVISOR=LA.Command
    request()
end
local f=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","BAG_UPDATE_DELAYED",
    "ITEM_DATA_LOAD_RESULT","GET_ITEM_INFO_RECEIVED","PLAYER_EQUIPMENT_CHANGED","PLAYER_LEVEL_UP",
    "PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","SPELLS_CHANGED",
    "SKILL_LINES_CHANGED","AUCTION_HOUSE_CLOSED","ADDON_LOADED"}) do
    -- Some client branches don't register every event; optional ones aren't fatal.
    pcall(f.RegisterEvent,f,event)
end
f:SetScript("OnEvent",function(_,event,arg)
    if event=="PLAYER_LOGIN" then start()
    elseif event=="PLAYER_REGEN_DISABLED" then clearAll(); hideTooltip()
    elseif event=="ADDON_LOADED" then
        if running and (arg=="Pawn" or arg=="PawnSpecIcons" or arg=="Auctionator" or arg=="DisenchantBuddy") then
            providers(); LA.Invalidate()
        end
    elseif event=="BAG_UPDATE_DELAYED" then
        -- Binding changes (including equipping an item), moves and removed
        -- items are resolved from live slots; drop old estimates.
        LA.Invalidate()
    elseif event=="ITEM_DATA_LOAD_RESULT" or event=="GET_ITEM_INFO_RECEIVED" then
        LA.ClearRequest(arg); request()
    elseif running then LA.Invalidate() end
end)
local elapsed=0
f:SetScript("OnUpdate",function(_,dt)
    elapsed=elapsed+dt
    if elapsed>=.10 then elapsed=0; tooltipUpdate() end
end)
if IsLoggedIn and IsLoggedIn() then start() end
