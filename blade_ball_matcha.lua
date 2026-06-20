--// Blade Ball — Clean Visuals + Parry (Matcha Edition)
--// Converted to Wabi Sabi UI & Matcha LuaVM API

local sqrt     = math.sqrt
local min, max = math.min, math.max
local abs      = math.abs
local huge     = math.huge
local format   = string.format

-------------------------------------------------
-- MENU SETUP (Wabi Sabi UI Library)
-------------------------------------------------
loadstring(game:HttpGet("https://scripts.wabisabi.mom/wabi-sabi-ui-lib.lua"))()
local Library = WabiSabi

local Window = Library:CreateWindow({
    Title = "Blade Ball",
    SubTitle = "Matcha Edition",
    Size = Vector2.new(580, 460),
    Resize = true,
})

local CombatTab = Window:AddTab({ Title = "Combat", Icon = "swords" })
local VisualsTab = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local ColorsTab = Window:AddTab({ Title = "Colors", Icon = "palette" })
local ConfigsTab = Window:AddTab({ Title = "Configs", Icon = "settings" })

-- Combat Tab elements
CombatTab:AddParagraph({ Title = "Combat Controls", Content = "Configure parry settings and override controls." })
local autoParry = CombatTab:AddToggle({ Id = "auto_parry", Title = "Auto Parry", Default = true })

-- Parry Keybind Override
local parryOverride = CombatTab:AddKeybind({ 
    Id = "parry_override", 
    Title = "Manual Parry Override", 
    Default = "V", 
    Mode = "Hold",
    Callback = function(state)
        if state then
            mouse1click()
            mouse1click()
        end
    end
})

local clashInterval = CombatTab:AddSlider({ Id = "clash_interval", Title = "Clash Click Delay (ms)", Min = 10, Max = 150, Default = 50 })
local pingOffset = CombatTab:AddSlider({ Id = "ping_offset", Title = "Ping Bias Offset (ms)", Min = -100, Max = 100, Default = 0 })

-- Advanced Parry Intelligence
CombatTab:AddParagraph({ Title = "Parry Intelligence", Content = "Protect against tricks and sudden changes." })
local antiFeint = CombatTab:AddToggle({ Id = "anti_feint", Title = "Enable Anti-Feint Logic", Default = true })
local curveReset = CombatTab:AddToggle({ Id = "curve_reset", Title = "Curve Detection Reset", Default = true })

-- Auto-Ability Trigger settings
CombatTab:AddParagraph({ Title = "Auto Ability Trigger", Content = "Automatically trigger abilities when a fast ball is close." })
local autoAbility = CombatTab:AddToggle({ Id = "auto_ability", Title = "Enable Auto Ability", Default = false })
local abilitySpeed = CombatTab:AddSlider({ Id = "ability_speed", Title = "Ability Speed Threshold", Min = 50, Max = 300, Default = 120 })
local abilityKey = CombatTab:AddDropdown({ Id = "ability_key", Title = "Ability Activation Key", Values = { "Q", "F", "Shift", "E" }, Default = "Q" })

-- Visuals Tab
VisualsTab:AddParagraph({ Title = "Trail Settings", Content = "Configure rendering settings for trails." })
local trailBall = VisualsTab:AddToggle({ Id = "trail_ball", Title = "Ball Trail", Default = true })
local trailPlayer = VisualsTab:AddToggle({ Id = "trail_player", Title = "Player Trail", Default = true })
local trailRainbow = VisualsTab:AddToggle({ Id = "trail_rainbow", Title = "Rainbow Trails", Default = true })

VisualsTab:AddParagraph({ Title = "HUD Settings", Content = "Offset settings relative to the cursor." })
local hudShow = VisualsTab:AddToggle({ Id = "hud_show", Title = "Show HUD", Default = true })
local hudFont = VisualsTab:AddDropdown({ Id = "hud_font", Title = "HUD Font Style", Values = { "UI", "System", "SystemBold", "Minecraft", "Monospace", "Pixel", "Fortnite" }, Default = "UI" })
local hudFontSize = VisualsTab:AddSlider({ Id = "hud_font_size", Title = "HUD Size", Min = 10, Max = 18, Default = 13 })
local hudOffsetX = VisualsTab:AddSlider({ Id = "hud_offset_x", Title = "HUD X Offset", Min = -50, Max = 50, Default = 20 })
local hudOffsetY = VisualsTab:AddSlider({ Id = "hud_offset_y", Title = "HUD Y Offset", Min = -60, Max = 60, Default = -25 })

-- Colors Tab
ColorsTab:AddParagraph({ Title = "HUD & Trail Colors", Content = "Define colors for HUD states and trails." })
local colorIdle = ColorsTab:AddColorpicker({ Id = "color_idle", Title = "IDLE Color", Default = Color3.fromRGB(0, 255, 0) })
local colorTarget = ColorsTab:AddColorpicker({ Id = "color_target", Title = "TARGET Color", Default = Color3.fromRGB(255, 0, 0) })
local colorText = ColorsTab:AddColorpicker({ Id = "color_text", Title = "Text Color", Default = Color3.fromRGB(255, 255, 255) })
local colorBallTrail = ColorsTab:AddColorpicker({ Id = "color_ball_trail", Title = "Ball Trail Color", Default = Color3.fromRGB(255, 76, 204) })
local colorPlayerTrail = ColorsTab:AddColorpicker({ Id = "color_player_trail", Title = "Player Trail Color", Default = Color3.fromRGB(51, 204, 255) })

-- Config manager and Unload panel
Window:BuildInterfaceSection(ConfigsTab)
ConfigsTab:AddParagraph({ Title = "Script Control", Content = "Safely unload the script and clean up visuals." })
ConfigsTab:AddButton({ Title = "Unload Script", Callback = function() Library:Destroy() end })

-------------------------------------------------
-- GET MENU VALUES
-------------------------------------------------
local function GetMenuColor(colorStruct, default)
    return colorStruct.Value or default
end

local function GetMenuBool(toggle)
    return toggle.Value == true
end

local function GetMenuFloat(slider)
    return slider.Value or 0
end

-------------------------------------------------
-- RAINBOW & FADE CALCULATION
-------------------------------------------------
local function GetTrailColorAndOpacity(offset, index, total, baseColor)
    local alpha = 1.0 - (index / total)
    local opacity = max(alpha * alpha * alpha, 0.02)
    
    if not GetMenuBool(trailRainbow) then
        return baseColor, opacity
    end
    
    local t = tick() * 2.2 + offset + index * 0.12
    local r = (math.sin(t) * 0.5 + 0.5) * 0.95 + 0.05
    local g = (math.sin(t + 2.094) * 0.5 + 0.5) * 0.95 + 0.05
    local b = (math.sin(t + 4.188) * 0.5 + 0.5) * 0.95 + 0.05
    return Color3.new(r, g, b), opacity
end

-------------------------------------------------
-- SERVICES & CONSTANTS
-------------------------------------------------
local Players     = game:GetService("Players")
local Workspace   = game:GetService("Workspace")
local RunService  = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-------------------------------------------------
-- TUNING
-------------------------------------------------
local T = {
    BASE_MULT          = 0.52,
    ACCEL_BOOST        = 0.14,
    EXECUTE_RATIO      = 0.38,
    TTI_CAP            = 0.58,
    CLOSE_RANGE        = 32,
    CLOSE_TTI          = 0.130,
    INSTANT_DIST       = 13,
    HITBOX_OFFSET      = 10,
    PING_SAFETY_MULT   = 0.68,
    PING_JITTER_ADD    = 0.004,
    MAX_PING_COMP      = 0.175,
    GHOST_JITTER_MULT  = 1.0,
    APPROACH_REL_SPD   = 5.0,
    DOT_THRESHOLD      = 0.35,
    PLR_VEL_ALPHA      = 0.30,
    CLOSING_ALPHA      = 0.25,
    CLOSING_REQ_HI     = 0.15,
    CLOSING_REQ_LO     = 0.30,
    CLASH_WINDOW       = 0.35,
    CLASH_THRESHOLD    = 2,
    CLASH_ACT_DIST     = 22,
    CLASH_DEACT_DIST   = 32,
    SPD_HIST_SIZE      = 12,
    REINIT_MS          = 120,

    BALL_TRAIL_LENGTH  = 40,
    BALL_TRAIL_REFRESH = 15,
    PLAYER_TRAIL_LENGTH = 35,
    PLAYER_TRAIL_REFRESH = 20,
}

-------------------------------------------------
-- MATH HELPERS
-------------------------------------------------
local function clamp(v, lo, hi) return v < lo and lo or (v > hi and hi or v) end
local function safeNum(v, default) default = default or 0 if type(v) ~= "number" or v ~= v or v == huge or v == -huge then return default end return v end

-------------------------------------------------
-- KALMAN PING FILTER
-------------------------------------------------
local kPing   = 0.050
local kVar    = 0.0004
local kJitter = 0.003

local function UpdatePing()
    local ms = GetPingValue()
    if type(ms) ~= "number" or ms <= 0 then return end
    local ow = ms * 0.0005
    local pv = kVar + 1e-5
    local K  = pv / (pv + 0.0002)
    kPing    = kPing + K * (ow - kPing)
    kVar     = (1 - K) * pv
    kJitter  = kJitter + (abs(ow - kPing) - kJitter) * 0.10
end

local function PingComp()
    local directOffset = GetMenuFloat(pingOffset) * 0.001
    return clamp((kPing + directOffset) * T.PING_SAFETY_MULT + T.PING_JITTER_ADD, 0, T.MAX_PING_COMP)
end

local function PingStuds(speed)
    return PingComp() * max(speed, 1)
end

-------------------------------------------------
-- STATE
-------------------------------------------------
local Running = true
local Balls   = nil

local bb = {
    pos          = nil, prevPos = nil,
    vel          = Vector3.zero, speed = 0,
    plrVel       = Vector3.zero, plrSpeed = 0,
    relVel       = Vector3.zero, relSpeed = 0,
    closingRate  = 0,
    ghostPos     = Vector3.zero,
    interceptPos = Vector3.zero,
    rawDist      = huge, ghostDist = huge, ghostDistHit = huge,
    interceptDist = huge, tti = huge, closingSmooth = 0,
    isTargeting  = false, wasTarget = false, committed = false, parried = false,
}

local spdHist = {} local clashTks = {} local accelK = 0 local dSpdDt = 0
local clashOn = false local firstFrame = true
local prevMyPos = Vector3.zero

local lastClashClick = 0
local lastAbilityTrigger = 0
local keyMap = {
    ["Q"] = 0x51,
    ["F"] = 0x46,
    ["Shift"] = 0x10,
    ["E"] = 0x45,
}

-------------------------------------------------
-- AUTO-ABILITY ACTION
-------------------------------------------------
local function TriggerAbility()
    local now = tick()
    if now - lastAbilityTrigger < 2.0 then return end
    lastAbilityTrigger = now
    
    local keyName = abilityKey.Value
    local code = keyMap[keyName] or 0x51
    
    keypress(code)
    task.spawn(function()
        wait(0.05)
        keyrelease(code)
    end)
    
    Library:Notify({ Title = "Ability Triggered", Content = "Auto-activated: " .. keyName, Duration = 2 })
end

-------------------------------------------------
-- PERSISTENT VISUAL OBJECTS (Object Pool Pattern)
-------------------------------------------------
local ballTrailPos = {} local ballTrailTime = 0
local playerTrailPos = {} local playerTrailTime = 0

local ballLines = {}
for i = 1, T.BALL_TRAIL_LENGTH do
    local line = Drawing.new("Line")
    line.Visible = false
    ballLines[i] = line
end

local playerLines = {}
for i = 1, T.PLAYER_TRAIL_LENGTH do
    local line = Drawing.new("Line")
    line.Visible = false
    playerLines[i] = line
end

local hudStateText = Drawing.new("Text")
hudStateText.Visible = false
hudStateText.Center = true
hudStateText.Outline = true

local hudSpeedText = Drawing.new("Text")
hudSpeedText.Visible = false
hudSpeedText.Center = false
hudSpeedText.Outline = true

local hudDistText = Drawing.new("Text")
hudDistText.Visible = false
hudDistText.Center = false
hudDistText.Outline = true

-------------------------------------------------
-- CLEANUP
-------------------------------------------------
local function Cleanup()
    Running = false
    for _, line in ipairs(ballLines) do line:Remove() end
    for _, line in ipairs(playerLines) do line:Remove() end
    hudStateText:Remove()
    hudSpeedText:Remove()
    hudDistText:Remove()
end

-------------------------------------------------
-- INIT
-------------------------------------------------
local function Init()
    Players = game:GetService("Players")
    LocalPlayer = Players.LocalPlayer
    Workspace = game:GetService("Workspace")
    if Workspace then
        Balls = Workspace:FindFirstChild("Balls")
    end
end

task.spawn(function()
    while Running do
        wait(T.REINIT_MS * 0.001)
        if Library.Unloaded then
            Cleanup()
            break
        end
        local ok = Players and LocalPlayer and LocalPlayer.Parent and Workspace
        if not ok then
            bb.parried = false; bb.committed = false; bb.prevPos = nil; spdHist = {}; firstFrame = true; Init()
        else
            if not Balls or not Balls.Parent then
                Balls = Workspace:FindFirstChild("Balls")
            end
        end
    end
end)

-------------------------------------------------
-- BALL HELPERS
-------------------------------------------------
local function GetBallPart(child)
    local cn = child.ClassName
    if cn == "Part" or cn == "MeshPart" then return child end
    if cn == "Model" then
        for _, p in ipairs(child:GetDescendants()) do
            local pcn = p.ClassName
            if pcn == "Part" or pcn == "MeshPart" then return p end
        end
    end
    return nil
end

local function BallTargetsUs(child, character)
    local tv = child:FindFirstChild("Target")
    if tv then
        local ok, obj = pcall(function() return tv.Value end)
        if ok and obj and obj.Parent then
            return obj == character
        end
    end
    local hl = character:FindFirstChild("Highlight")
    return hl ~= nil
end

-------------------------------------------------
-- SPEED HISTORY
-------------------------------------------------
local function PushSpeed(t)
    local h = spdHist
    h[#h+1] = { t = t, s = bb.speed }
    if #h > T.SPD_HIST_SIZE then table.remove(h, 1) end
end

local function CalcAccel()
    local c = #spdHist
    if c < 3 then dSpdDt = 0; accelK = 0; return end
    local oi = c > 6 and c - 5 or 1
    local old = spdHist[oi]
    local new = spdHist[c]
    local dt = new.t - old.t
    if dt < 0.01 then dSpdDt = 0; accelK = 0; return end
    local ds = new.s - old.s
    dSpdDt = ds / dt
    if dSpdDt <= 200 then accelK = 0 elseif dSpdDt >= 500 then accelK = 1 else accelK = (dSpdDt - 200) * (1/300) end
    if old.s > 0 then
        local rel = ds / old.s
        if rel > 0.30 then accelK = max(accelK, 0.80)
        elseif rel > 0.15 then accelK = max(accelK, 0.50) end
    end
end

-------------------------------------------------
-- PLAYER VELOCITY
-------------------------------------------------
local function UpdatePlayerVelocity(myPos, dt)
    if firstFrame or dt <= 0 then prevMyPos = myPos; firstFrame = false; return end
    local rawPlrVel = (myPos - prevMyPos) / dt
    prevMyPos = myPos
    local a = T.PLR_VEL_ALPHA
    bb.plrVel = rawPlrVel * a + bb.plrVel * (1 - a)
    bb.plrSpeed = bb.plrVel.Magnitude
end

-------------------------------------------------
-- RELATIVE KINEMATICS
-------------------------------------------------
local function UpdateRelativeKinematics(myPos)
    bb.relVel = bb.vel - bb.plrVel
    bb.relSpeed = bb.relVel.Magnitude
    local diff = myPos - bb.pos
    local d = diff.Magnitude
    if d < 0.01 then bb.closingRate = 0; return end
    bb.closingRate = bb.relVel:Dot(diff.Unit)
end

-------------------------------------------------
-- GHOST + INTERCEPT
-------------------------------------------------
local function UpdateGhostAndIntercept(myPos)
    if not bb.pos then return end
    local ep = clamp(kPing + kJitter * T.GHOST_JITTER_MULT, 0, 0.200)
    bb.ghostPos = bb.pos + bb.vel * ep
    bb.ghostDist = (bb.ghostPos - myPos).Magnitude
    bb.ghostDistHit = max(0, bb.ghostDist - T.HITBOX_OFFSET)
    
    if bb.closingRate > 0.1 then
        local distToClose = max(0, bb.rawDist - T.HITBOX_OFFSET)
        bb.tti = distToClose / bb.closingRate
    else
        bb.tti = huge
    end
    
    local d2 = bb.rawDist
    if d2 > 0.01 then
        local diff = myPos - bb.pos
        local plrClosing = bb.plrVel:Dot(diff.Unit)
        bb.interceptDist = max(0, bb.ghostDistHit - plrClosing * PingComp())
    else
        bb.interceptDist = bb.ghostDistHit
    end
end

-------------------------------------------------
-- CLOSING SMOOTH
-------------------------------------------------
local function UpdateClosingSmooth()
    local a = T.CLOSING_ALPHA
    bb.closingSmooth = bb.closingRate * a + bb.closingSmooth * (1 - a)
end

-------------------------------------------------
-- PARRY LIMITS
-------------------------------------------------
local function ParryLimits()
    local effSpd = max(bb.closingRate > 0 and bb.relSpeed or bb.speed, 1)
    local dynMult = T.BASE_MULT + T.ACCEL_BOOST * accelK
    local commitD = max(12, min(effSpd * dynMult, effSpd * T.TTI_CAP))
    local execD = commitD * T.EXECUTE_RATIO
    local extra = PingStuds(effSpd)
    return commitD + extra, execD + extra
end

-------------------------------------------------
-- CLASH
-------------------------------------------------
local function ClashSpam()
    local now = tick()
    clashTks[#clashTks+1] = now
    local cut = now - T.CLASH_WINDOW
    local wi = 1
    for i = 1, #clashTks do if clashTks[i] >= cut then clashTks[wi] = clashTks[i]; wi = wi + 1 end end
    for i = wi, #clashTks do clashTks[i] = nil end
    return #clashTks >= T.CLASH_THRESHOLD
end

-------------------------------------------------
-- PARRY ACTION
-------------------------------------------------
local function Parry()
    if not GetMenuBool(autoParry) then return false end
    mouse1click()
    mouse1click()
    return true
end

-------------------------------------------------
-- APPROACHING CHECK
-------------------------------------------------
local function IsApproaching()
    if bb.closingRate >= T.APPROACH_REL_SPD then return true end
    if bb.speed > 5 then
        local ballDir = bb.vel.Unit
        local toPlayerDir = (prevMyPos - bb.ghostPos)
        if toPlayerDir.Magnitude > 0.1 then
            local d = ballDir:Dot(toPlayerDir.Unit)
            if d > T.DOT_THRESHOLD then return true end
        end
    end
    return false
end

-------------------------------------------------
-- TRAIL UPDATES
-------------------------------------------------
local function UpdateBallTrail(ballPos)
    if not ballPos then return end
    if not GetMenuBool(trailBall) then
        for _, line in ipairs(ballLines) do line.Visible = false end
        return
    end
    local now = tick()
    if now - ballTrailTime >= T.BALL_TRAIL_REFRESH * 0.001 then
        ballTrailTime = now
        table.insert(ballTrailPos, 1, ballPos)
        if #ballTrailPos > T.BALL_TRAIL_LENGTH then table.remove(ballTrailPos) end
    end
end

local function UpdatePlayerTrail(playerPos)
    if not playerPos then return end
    if not GetMenuBool(trailPlayer) then
        for _, line in ipairs(playerLines) do line.Visible = false end
        return
    end
    local now = tick()
    if now - playerTrailTime >= T.PLAYER_TRAIL_REFRESH * 0.001 then
        playerTrailTime = now
        table.insert(playerTrailPos, 1, playerPos)
        if #playerTrailPos > T.PLAYER_TRAIL_LENGTH then table.remove(playerTrailPos) end
    end
end

-------------------------------------------------
-- RENDER TRAILS
-------------------------------------------------
local function RenderBallTrail()
    local total = #ballTrailPos
    if total < 2 or not GetMenuBool(trailBall) then
        for _, line in ipairs(ballLines) do line.Visible = false end
        return
    end
    local baseOffset = tick() * 1.5
    local baseColor = GetMenuColor(colorBallTrail, Color3.fromRGB(255, 76, 204))
    
    for i = 2, total do
        local line = ballLines[i-1]
        if not line then break end
        
        local p1_2d, p1_onScreen = WorldToScreen(ballTrailPos[i-1])
        local p2_2d, p2_onScreen = WorldToScreen(ballTrailPos[i])
        
        if p1_onScreen and p2_onScreen then
            local color, opacity = GetTrailColorAndOpacity(baseOffset, i, total, baseColor)
            line.From = p1_2d
            line.To = p2_2d
            line.Color = color
            line.Transparency = opacity
            line.Thickness = 1.5 + (i / total) * 3.5
            line.Visible = true
        else
            line.Visible = false
        end
    end
    
    for i = total, #ballLines do
        ballLines[i].Visible = false
    end
end

local function RenderPlayerTrail()
    local total = #playerTrailPos
    if total < 2 or not GetMenuBool(trailPlayer) then
        for _, line in ipairs(playerLines) do line.Visible = false end
        return
    end
    local baseOffset = tick() * 1.5 + 3.0
    local baseColor = GetMenuColor(colorPlayerTrail, Color3.fromRGB(51, 204, 255))
    
    for i = 2, total do
        local line = playerLines[i-1]
        if not line then break end
        
        local p1_2d, p1_onScreen = WorldToScreen(playerTrailPos[i-1])
        local p2_2d, p2_onScreen = WorldToScreen(playerTrailPos[i])
        
        if p1_onScreen and p2_onScreen then
            local color, opacity = GetTrailColorAndOpacity(baseOffset, i, total, baseColor)
            line.From = p1_2d
            line.To = p2_2d
            line.Color = color
            line.Transparency = opacity
            line.Thickness = 2.0 + (i / total) * 4.0
            line.Visible = true
        else
            line.Visible = false
        end
    end
    
    for i = total, #playerLines do
        playerLines[i].Visible = false
    end
end

-------------------------------------------------
-- MOUSE HUD
-------------------------------------------------
local function DrawMouseHUD()
    if not GetMenuBool(hudShow) then
        hudStateText.Visible = false
        hudSpeedText.Visible = false
        hudDistText.Visible = false
        return
    end
    
    local mouse = LocalPlayer:GetMouse()
    if not mouse then
        hudStateText.Visible = false
        hudSpeedText.Visible = false
        hudDistText.Visible = false
        return
    end
    
    local x = mouse.X + GetMenuFloat(hudOffsetX)
    local y = mouse.Y + GetMenuFloat(hudOffsetY)
    local sz = GetMenuFloat(hudFontSize)
    local speed = safeNum(bb.speed, 0)
    local dist = safeNum(bb.interceptDist, 0)
    local targeting = bb.isTargeting == true
    
    local stateText, stateColor
    if targeting then
        stateText = "TARGET"
        stateColor = GetMenuColor(colorTarget, Color3.fromRGB(255, 0, 0))
    else
        stateText = "IDLE"
        stateColor = GetMenuColor(colorIdle, Color3.fromRGB(0, 255, 0))
    end
    local textColor = GetMenuColor(colorText, Color3.fromRGB(255, 255, 255))
    
    local selectedFont = Drawing.Fonts and Drawing.Fonts[hudFont.Value or "UI"] or 0
    
    hudStateText.Text = stateText
    hudStateText.Color = stateColor
    hudStateText.Size = sz
    hudStateText.Font = selectedFont
    hudStateText.Position = Vector2.new(x, y)
    hudStateText.Visible = true
    
    hudSpeedText.Text = "SPEED " .. tostring(math.floor(speed))
    hudSpeedText.Color = textColor
    hudSpeedText.Size = sz - 1
    hudSpeedText.Font = selectedFont
    hudSpeedText.Position = Vector2.new(x, y + sz + 2)
    hudSpeedText.Visible = true
    
    hudDistText.Text = "DISTANCE " .. tostring(math.floor(dist))
    hudDistText.Color = textColor
    hudDistText.Size = sz - 1
    hudDistText.Font = selectedFont
    hudDistText.Position = Vector2.new(x, y + (sz + 2) * 2)
    hudDistText.Visible = true
end

-------------------------------------------------
-- RUN SERVICE RENDER STEPPED HOOK
-------------------------------------------------
local connection
connection = RunService.RenderStepped:Connect(function(dt)
    if Library.Unloaded or not Running then
        connection:Disconnect()
        Cleanup()
        return
    end
    
    UpdatePing()
    
    if not LocalPlayer or not LocalPlayer.Parent then Init(); DrawMouseHUD(); return end
    local Char = LocalPlayer.Character
    if not Char or not Char.Parent then DrawMouseHUD(); return end
    local HRP = Char:FindFirstChild("HumanoidRootPart")
    if not HRP or not HRP.Parent then DrawMouseHUD(); return end
    
    local myPos = HRP.Position
    UpdatePlayerTrail(myPos)
    
    if not Balls or not Balls.Parent then
        Balls = Workspace:FindFirstChild("Balls")
        if not Balls then 
            RenderPlayerTrail(); 
            DrawMouseHUD(); 
            return 
        end
    end
    
    local alive = Workspace:FindFirstChild("Alive")
    if alive and alive.Parent and not alive:FindFirstChild(LocalPlayer.Name) then
        clashOn = false; bb.parried = false; bb.committed = false; bb.isTargeting = false
        RenderPlayerTrail(); DrawMouseHUD(); return
    end
    
    UpdatePlayerVelocity(myPos, dt)
    
    -- BALL SELECTION
    local bestPart = nil; local bestPos = nil; local bestDist = huge; local bestIsTarget = false
    for _, child in ipairs(Balls:GetChildren()) do
        if not child or not child.Parent then continue end
        local targeting = BallTargetsUs(child, Char)
        local part = GetBallPart(child)
        if not part or not part.Parent then continue end
        local bp = part.Position
        if not bp then continue end
        local d = (bp - myPos).Magnitude
        if targeting then
            if not bestIsTarget or d < bestDist then
                bestPart = part; bestPos = bp; bestDist = d; bestIsTarget = true
            end
        elseif not bestIsTarget and d < bestDist then
            bestPart = part; bestPos = bp; bestDist = d
        end
    end
    
    if not bestPart then
        clashOn = false; bb.parried = false; bb.committed = false; bb.isTargeting = false; bb.wasTarget = false
        bb.prevPos = nil; bb.speed = 0; bb.rawDist = huge; bb.ghostDist = huge; bb.ghostDistHit = huge
        bb.interceptDist = huge; bb.tti = huge; bb.closingRate = 0; bb.closingSmooth = 0
        RenderPlayerTrail(); DrawMouseHUD(); return
    end
    
    -- UPDATE BALL STATE
    bb.wasTarget = bb.isTargeting; bb.isTargeting = bestIsTarget; bb.pos = bestPos; bb.rawDist = bestDist
    if bb.prevPos and dt > 0 then
        local newVel = (bestPos - bb.prevPos) / dt
        
        -- Curve Ball Directional Reset
        if GetMenuBool(curveReset) and bb.vel.Magnitude > 5 and newVel.Magnitude > 5 then
            local dot = bb.vel.Unit:Dot(newVel.Unit)
            if dot < 0.707 then
                spdHist = {}
                accelK = 0; dSpdDt = 0
            end
        end
        
        bb.vel = newVel
        bb.speed = bb.vel.Magnitude
    end
    bb.prevPos = bestPos
    UpdateBallTrail(bestPos)
    UpdateRelativeKinematics(myPos)
    UpdateGhostAndIntercept(myPos)
    UpdateClosingSmooth()
    PushSpeed(tick())
    CalcAccel()
    local approaching = IsApproaching()
    local effSpeed = max(bb.speed, 1)
    
    -- AUTO ABILITY TRIGGER
    if GetMenuBool(autoAbility) and bb.isTargeting and bb.speed >= GetMenuFloat(abilitySpeed) and approaching then
        local commitDist = ParryLimits()
        if bb.interceptDist <= commitDist + 15 then
            TriggerAbility()
        end
    end
    

    
    -- TARGETING ACQUISITION
    if bb.isTargeting and not bb.wasTarget then
        bb.parried = false; bb.committed = false; spdHist = {}; dSpdDt = 0; accelK = 0; bb.closingSmooth = 0
        local instantThresh = T.INSTANT_DIST + PingStuds(effSpeed)
        if bb.interceptDist <= instantThresh and approaching then
            if Parry() then
                bb.parried = true
                if bb.ghostDist <= T.CLASH_ACT_DIST then ClashSpam() end
                RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return
            end
        end
    end
    if not bb.isTargeting then
        if bb.wasTarget then bb.parried = false; bb.committed = false end
        if clashOn then clashOn = false end
        RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return
    end
    
    -- CLASH
    if clashOn and bb.ghostDist > T.CLASH_DEACT_DIST then clashOn = false end
    if bb.isTargeting and not bb.wasTarget and bb.ghostDist <= T.CLASH_ACT_DIST then
        if ClashSpam() then clashOn = true end
    end
    if clashOn then
        local now = tick()
        local delaySec = GetMenuFloat(clashInterval) * 0.001
        if now - lastClashClick >= delaySec then
            lastClashClick = now
            if Parry() then
                bb.parried = true
            end
        end
        RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return
    end
    if not approaching then
        RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return
    end
    
    -- CLOSE-RANGE PATH
    if bb.ghostDist <= T.CLOSE_RANGE then
        local effClose = max(bb.relSpeed > 0 and bb.relSpeed or bb.speed, 40)
        local threshold = effClose * (T.CLOSE_TTI + PingComp())
        if bb.interceptDist <= threshold and not bb.parried then
            if Parry() then
                bb.parried = true
                if bb.ghostDist <= T.CLASH_ACT_DIST and ClashSpam() then clashOn = true end
            end
        end
        RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return
    end
    if bb.parried then RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD(); return end
    
    -- COMMIT / EXECUTE PATH
    local commitDist, execDist = ParryLimits()
    
    -- Anti-Feint Logic Check
    if GetMenuBool(antiFeint) then
        local averageSpeed = 0
        if #spdHist > 0 then
            local sum = 0
            for _, v in ipairs(spdHist) do sum = sum + v.s end
            averageSpeed = sum / #spdHist
        end
        if averageSpeed > 30 and bb.speed < averageSpeed * 0.40 then
            execDist = execDist * 0.5
        end
    end
    
    if not bb.committed then
        if bb.speed >= 20 and bb.interceptDist <= commitDist then bb.committed = true end
    end
    if bb.committed then
        local closingReq = kPing > 0.120 and T.CLOSING_REQ_HI or T.CLOSING_REQ_LO
        if bb.closingSmooth >= closingReq and bb.interceptDist <= execDist then
            if Parry() then
                bb.parried = true
                if bb.ghostDist <= T.CLASH_ACT_DIST and ClashSpam() then clashOn = true end
            end
        end
    end
    RenderPlayerTrail(); RenderBallTrail(); DrawMouseHUD()
end)

Init()
Library:Notify({ Title = "Blade Ball", Content = "Visuals + Parry loaded successfully!", Duration = 5 })
print("\n═══════════════════════════════════════════════")
print("  BLADE BALL — CLEAN VISUALS + PARRY (MATCHA)")
print("  ✓ IDLE = GREEN, TARGET = RED")
print("  ✓ Rainbow trails")
print("  ✓ Customizable colors")
print("  ✓ No CD detection / auto ability")
print("═══════════════════════════════════════════════")
