--[[
    Jinx Auto Script for LegendsEN SDK
    
    This script provides automatic gameplay for Jinx champion
    Features:
    - Q weapon switching for optimal range/damage
    - W (Zap!) skillshot with prediction
    - E (Flame Chompers!) trap placement
    - R (Super Mega Death Rocket!) global ultimate for kills
    - Combo, Harass, LaneClear, LastHit modes
    - Smart menu configuration
]]

-- Check if we're playing Jinx
if Game.localPlayer.charName ~= "Jinx" then
    return
end

-- Script Information
local scriptVersion = "1.0.0"
local scriptName = "Jinx AutoPlay"

-- Menu variables
local menu = nil
local comboMenu = nil
local harassMenu = nil
local laneClearMenu = nil
local drawMenu = nil
local miscMenu = nil

-- Spell definitions
local Q = SDKSpell.Create(SpellSlot.Q, 700, DamageType.Physical)
local W = SDKSpell.Create(SpellSlot.W, 1500, DamageType.Physical)
local E = SDKSpell.Create(SpellSlot.E, 925, DamageType.Magical)
local R = SDKSpell.Create(SpellSlot.R, 25000, DamageType.Physical)

-- Set skillshot parameters for W (Zap!)
-- Range: 1500, Width: 120, Speed: 3300, Delay: 0.6s
W:SetSkillshot(0.6, 120, 3300, SkillshotType.SkillshotLine, true, bit.bor(CollisionFlag.CollidesWithHeroes, CollisionFlag.CollidesWithMinions), HitChance.High, true)

-- Set skillshot parameters for E (Flame Chompers!)
-- Range: 925, Width: 225 (AoE), Delay: 0.75s (arm time)
E:SetSkillshot(0.75, 225, math.huge, SkillshotType.SkillshotCircle, false, CollisionFlag.CollidesWithNothing, HitChance.High, false)

-- Set skillshot parameters for R (Super Mega Death Rocket!)
-- Global range, Width: 140, Speed: varies (starts 1700, accelerates)
R:SetSkillshot(0.6, 140, 1700, SkillshotType.SkillshotLine, false, CollisionFlag.CollidesWithHeroes, HitChance.High, true)

-- Initialize menu
local function InitializeMenu()
    menu = Menu.CreateMenu("JinxAutoPlay", "Jinx AutoPlay v" .. scriptVersion, 0)
    
    -- Combo Menu
    comboMenu = menu:AddMenu("combo", "Combo Settings")
    comboMenu:AddCheckBox("useQ", "Use Q (Switcheroo!)", true)
    comboMenu:AddSlider("qRange", "Min Range for Rocket (Q)", 550, 500, 700, 10)
    comboMenu:AddCheckBox("useW", "Use W (Zap!)", true)
    comboMenu:AddList("wHitchance", "W Hitchance", {"Low", "Medium", "High", "VeryHigh"}, 3)
    comboMenu:AddCheckBox("useE", "Use E (Chompers)", true)
    comboMenu:AddCheckBox("eOnCC", "E only on CC", false)
    comboMenu:AddCheckBox("useR", "Use R (Ultimate)", true)
    comboMenu:AddSlider("rMinRange", "R Min Range", 1000, 500, 3000, 100)
    comboMenu:AddSlider("rMaxRange", "R Max Range", 4000, 2000, 8000, 100)
    comboMenu:AddCheckBox("rKillable", "R Only if Killable", true)
    
    -- Harass Menu
    harassMenu = menu:AddMenu("harass", "Harass Settings")
    harassMenu:AddCheckBox("useW", "Use W (Zap!)", true)
    harassMenu:AddSlider("wMana", "Min Mana % for W", 40, 0, 100, 5)
    harassMenu:AddCheckBox("useQ", "Use Q for Range", true)
    harassMenu:AddSlider("qMana", "Min Mana % for Q", 30, 0, 100, 5)
    
    -- LaneClear Menu
    laneClearMenu = menu:AddMenu("laneclear", "LaneClear Settings")
    laneClearMenu:AddCheckBox("useQ", "Use Q Rockets", true)
    laneClearMenu:AddSlider("qMana", "Min Mana % for Q", 40, 0, 100, 5)
    laneClearMenu:AddSlider("qMinions", "Min Minions for Q", 3, 2, 6, 1)
    
    -- Drawing Menu
    drawMenu = menu:AddMenu("draw", "Drawing Settings")
    drawMenu:AddCheckBox("drawW", "Draw W Range", true)
    drawMenu:AddColorPicker("colorW", "W Color", 0xFF00FF00, false, false)
    drawMenu:AddCheckBox("drawE", "Draw E Range", true)
    drawMenu:AddColorPicker("colorE", "E Color", 0xFFFF0000, false, false)
    drawMenu:AddCheckBox("drawR", "Draw R Range", false)
    drawMenu:AddColorPicker("colorR", "R Color", 0xFFFF00FF, false, false)
    drawMenu:AddCheckBox("drawDamage", "Draw Damage on Healthbar", true)
    
    -- Misc Menu
    miscMenu = menu:AddMenu("misc", "Misc Settings")
    miscMenu:AddCheckBox("autoQ", "Auto Q Switch", true)
    miscMenu:AddInfo("info1", "Auto switch to rockets for range")
    miscMenu:AddInfo("info2", "Auto switch to minigun for AS")
    miscMenu:AddCheckBox("eGapclose", "E on Enemy Dash", true)
    miscMenu:AddCheckBox("rKS", "R Killsteal", true)
end

-- Get current attack range
local function GetAttackRange()
    local baseRange = Game.localPlayer.charIntermediate.attackRange
    local bonusRange = 0
    
    -- Check if using Fishbones (rocket launcher)
    local qEntry = Game.localPlayer:GetSpellEntry(SpellSlot.Q)
    if qEntry and qEntry:IsValid() and qEntry.isToggled then
        -- Q gives bonus range: 100/125/150/175/200
        local qLevel = qEntry.level
        if qLevel > 0 then
            bonusRange = 75 + (qLevel * 25)
        end
    end
    
    return baseRange + bonusRange
end

-- Check if we should use rockets (Q active)
local function ShouldUseRockets(target)
    if not Q:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local myPos = Game.localPlayer.position
    local targetPos = target.position
    local distance = myPos:Distance(targetPos)
    
    -- Use rockets if target is beyond minigun range
    local minRocketRange = comboMenu["qRange"].value
    return distance > minRocketRange
end

-- Switch to appropriate weapon
local function SwitchWeapon(useRockets)
    if not Q:Ready() then return end
    
    local qEntry = Game.localPlayer:GetSpellEntry(SpellSlot.Q)
    if not qEntry or not qEntry:IsValid() then return end
    
    local isUsingRockets = qEntry.isToggled
    
    -- Only switch if we need to
    if useRockets and not isUsingRockets then
        Q:Cast()
    elseif not useRockets and isUsingRockets then
        Q:Cast()
    end
end

-- Calculate W damage
local function GetWDamage(target)
    if not target or not target:IsValid() then return 0 end
    
    local wLevel = W:Level()
    if wLevel == 0 then return 0 end
    
    -- W damage: 10/60/110/160/210 (+140% AD)
    local baseDamage = {10, 60, 110, 160, 210}
    local damage = baseDamage[wLevel] + (Game.localPlayer.totalAttackDamage * 1.4)
    
    return DamageLib.CalculatePhysicalDamage(Game.localPlayer, target, damage)
end

-- Calculate R damage
local function GetRDamage(target)
    if not target or not target:IsValid() then return 0 end
    
    local rLevel = R:Level()
    if rLevel == 0 then return 0 end
    
    -- R damage varies with distance and missing HP
    -- Simplified calculation: base damage + bonus from missing HP
    local distance = Game.localPlayer.position:Distance(target.position)
    local baseDamage = {250, 350, 450}
    local damage = baseDamage[rLevel]
    
    -- Add bonus damage based on missing HP (up to 25% of missing HP)
    local missingHP = target.totalMaxHealth - target.totalHealth
    damage = damage + (missingHP * 0.25)
    
    return DamageLib.CalculatePhysicalDamage(Game.localPlayer, target, damage)
end

-- Get total combo damage
local function GetComboDamage(target)
    if not target or not target:IsValid() then return 0 end
    
    local totalDamage = 0
    
    -- Add W damage
    if W:Ready() then
        totalDamage = totalDamage + GetWDamage(target)
    end
    
    -- Add R damage
    if R:Ready() then
        totalDamage = totalDamage + GetRDamage(target)
    end
    
    -- Add some AA damage
    local aaDamage = DamageLib.CalculateAutoAttackDamage(Game.localPlayer, target)
    totalDamage = totalDamage + (aaDamage * 2)
    
    return totalDamage
end

-- Check if target is killable with R
local function IsKillableWithR(target)
    if not target or not target:IsValid() then return false end
    if not R:Ready() then return false end
    
    local rDamage = GetRDamage(target)
    local targetHP = target.totalHealth
    
    -- Add some buffer for safety
    return rDamage > (targetHP * 1.1)
end

-- Cast W
local function CastW(target)
    if not W:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local pred = W:GetPrediction(target)
    if pred and pred.hitChance >= HitChance.High then
        return W:Cast(pred.castPosition)
    end
    
    return false
end

-- Cast E on target
local function CastE(target)
    if not E:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    -- Cast E slightly in front of target's path
    local pred = E:GetPrediction(target)
    if pred and pred.hitChance >= HitChance.High then
        return E:Cast(pred.castPosition)
    end
    
    return false
end

-- Cast R
local function CastR(target)
    if not R:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local distance = Game.localPlayer.position:Distance(target.position)
    local minRange = comboMenu["rMinRange"].value
    local maxRange = comboMenu["rMaxRange"].value
    
    -- Check range
    if distance < minRange or distance > maxRange then
        return false
    end
    
    -- Check if killable
    if comboMenu["rKillable"].value and not IsKillableWithR(target) then
        return false
    end
    
    local pred = R:GetPrediction(target)
    if pred and pred.hitChance >= HitChance.High then
        return R:Cast(pred.castPosition)
    end
    
    return false
end

-- Combo Logic
local function DoCombo()
    local target = TargetSelector.GetTarget(W.range, DamageType.Physical, Game.localPlayer.position, false)
    if not target or not target:IsValid() then return end
    
    -- Use R if enabled and conditions met
    if comboMenu["useR"].value then
        CastR(target)
    end
    
    -- Use W
    if comboMenu["useW"].value then
        CastW(target)
    end
    
    -- Use E
    if comboMenu["useE"].value then
        local useE = true
        
        -- Check if we should only use E on CC'd targets
        if comboMenu["eOnCC"].value then
            -- Check if target has CC
            useE = false
            local buffs = target.buffManager
            if buffs then
                -- Check for CC buffs (stun, root, snare, etc.)
                -- This is simplified - you may need to check specific buff types
                useE = target.isStunned or target.isRooted or target.isSnared
            end
        end
        
        if useE then
            CastE(target)
        end
    end
    
    -- Use Q for optimal range
    if comboMenu["useQ"].value and Q:Ready() then
        local useRockets = ShouldUseRockets(target)
        SwitchWeapon(useRockets)
    end
end

-- Harass Logic
local function DoHarass()
    if not Champions.CanHarass() then return end
    
    local target = TargetSelector.GetTarget(W.range, DamageType.Physical, Game.localPlayer.position, false)
    if not target or not target:IsValid() then return end
    
    -- Check mana
    local manaPercent = (Game.localPlayer.mp / Game.localPlayer.maxMp) * 100
    
    -- Use W
    if harassMenu["useW"].value and manaPercent >= harassMenu["wMana"].value then
        CastW(target)
    end
    
    -- Use Q for extended range harass
    if harassMenu["useQ"].value and Q:Ready() and manaPercent >= harassMenu["qMana"].value then
        local useRockets = ShouldUseRockets(target)
        SwitchWeapon(useRockets)
    end
end

-- LaneClear Logic
local function DoLaneClear()
    if not Champions.CanSpellFarm() then return end
    
    local manaPercent = (Game.localPlayer.mp / Game.localPlayer.maxMp) * 100
    
    -- Use Q rockets for waveclear
    if laneClearMenu["useQ"].value and Q:Ready() and manaPercent >= laneClearMenu["qMana"].value then
        -- Count nearby minions
        local minionsNearby = 0
        local myPos = Game.localPlayer.position
        
        for _, minion in ObjectManager.enemyLaneMinions:pairs() do
            if minion and minion:IsValid() and minion.isAlive then
                local distance = myPos:Distance(minion.position)
                if distance < GetAttackRange() + 200 then
                    minionsNearby = minionsNearby + 1
                end
            end
        end
        
        -- Switch to rockets if enough minions
        if minionsNearby >= laneClearMenu["qMinions"].value then
            SwitchWeapon(true)
        else
            SwitchWeapon(false)
        end
    end
end

-- Killsteal with R
local function DoKillsteal()
    if not miscMenu["rKS"].value then return end
    if not R:Ready() then return end
    
    -- Check all enemy heroes
    for _, enemy in ObjectManager.enemyHeroes:pairs() do
        if enemy and enemy:IsValid() and enemy.isAlive and enemy.isVisible then
            local distance = Game.localPlayer.position:Distance(enemy.position)
            
            -- Check if in reasonable range
            if distance > 1000 and distance < 8000 then
                if IsKillableWithR(enemy) then
                    CastR(enemy)
                    return
                end
            end
        end
    end
end

-- Auto E on enemy dash/gapclose
local function AutoEGapclose()
    if not miscMenu["eGapclose"].value then return end
    if not E:Ready() then return end
    
    -- This would require detecting dashes
    -- Simplified version: cast E on very close enemies moving toward us
    local myPos = Game.localPlayer.position
    
    for _, enemy in ObjectManager.enemyHeroes:pairs() do
        if enemy and enemy:IsValid() and enemy.isAlive then
            local distance = myPos:Distance(enemy.position)
            
            -- If enemy is very close and moving toward us
            if distance < 300 and enemy.isMoving then
                -- Cast E at our feet
                E:Cast(myPos)
                return
            end
        end
    end
end

-- Main OnTick callback
local function OnTick()
    -- Auto Killsteal with R
    DoKillsteal()
    
    -- Auto E on gapclose
    AutoEGapclose()
    
    -- Check orbwalker mode
    if bit.band(Orbwalker.activeMode, OrbwalkerMode.Combo) ~= 0 then
        DoCombo()
    elseif bit.band(Orbwalker.activeMode, OrbwalkerMode.Harass) ~= 0 then
        DoHarass()
    elseif bit.band(Orbwalker.activeMode, OrbwalkerMode.LaneClear) ~= 0 then
        DoLaneClear()
    end
end

-- Draw ranges
local function OnDraw()
    if not Game.localPlayer or not Game.localPlayer.isAlive then return end
    
    local myPos = Game.localPlayer.position
    
    -- Draw W range
    if drawMenu["drawW"].value then
        local color = drawMenu["colorW"].color
        Renderer.DrawCircle3D(myPos, W.range, color)
    end
    
    -- Draw E range
    if drawMenu["drawE"].value then
        local color = drawMenu["colorE"].color
        Renderer.DrawCircle3D(myPos, E.range, color)
    end
    
    -- Draw R range (usually too large, optional)
    if drawMenu["drawR"].value then
        local color = drawMenu["colorR"].color
        Renderer.DrawCircle3D(myPos, 3000, color)
    end
    
    -- Draw damage on enemy healthbars
    if drawMenu["drawDamage"].value then
        for _, enemy in ObjectManager.enemyHeroes:pairs() do
            if enemy and enemy:IsValid() and enemy.isAlive and enemy.isVisible then
                local damage = GetComboDamage(enemy)
                local hpAfterCombo = enemy.totalHealth - damage
                
                -- Draw damage indicator on healthbar (this requires renderer functions)
                -- Simplified: just draw text above enemy
                local screenPos = Renderer.WorldToScreen(enemy.position)
                if screenPos then
                    local damageText = string.format("Combo: %.0f", damage)
                    local color = hpAfterCombo <= 0 and 0xFF00FF00 or 0xFFFFFF00
                    Renderer.DrawText(screenPos.x, screenPos.y - 30, damageText, color)
                end
            end
        end
    end
end

-- Initialize the script
local function Initialize()
    -- Initialize menu
    InitializeMenu()
    
    -- Bind callbacks
    Callback.Bind(CallbackType.OnTick, OnTick)
    Callback.Bind(CallbackType.OnDraw, OnDraw)
    
    -- Print load message
    print("[Jinx AutoPlay] Loaded successfully! Version " .. scriptVersion)
end

-- Cleanup on unload
local function OnUnload()
    -- Clean up spells
    if Q then Q:Delete() end
    if W then W:Delete() end
    if E then E:Delete() end
    if R then R:Delete() end
    
    print("[Jinx AutoPlay] Unloaded successfully!")
    
    return CallbackResult.Dispose
end

-- Register unload callback
Callback.Bind(CallbackType.OnUnload, OnUnload)

-- Start the script
Initialize()
