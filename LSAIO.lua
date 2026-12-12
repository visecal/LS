--[[
    LS AIO (All-In-One) Champion Script
    
    This script provides automatic gameplay for multiple champions
    Supported Champions:
    - Jinx: ADC with range management and skillshots
    - Ezreal: ADC with skillshots and poke
    
    Features:
    - Multi-champion support with automatic detection
    - Advanced prediction system for skillshots
    - Customizable prediction modes (Standard LS / Advanced)
    - Smart menu configuration per champion
    - Load notification system
]]

-- Script Information
local scriptVersion = "2.0.0"
local scriptName = "LS AIO Script"

-- Supported champions
local SUPPORTED_CHAMPIONS = {
    "Jinx",
    "Ezreal"
}

-- Prediction safety constants
-- These values prevent division by zero and unrealistic calculations
-- MIN_SPELL_SPEED: 50 units/sec - Below this, projectiles are unrealistically slow (slower than walking speed ~300)
--                  This prevents division by very small speeds which would create massive travel times
-- MIN_DELAY: 0.01 seconds - Prevents instant-cast spells from having zero delay in calculations
--            Ensures all predictions have a minimum time window for accuracy calculations
-- MIN_MOVEMENT: 1 unit - Prevents stationary targets from having zero movement in ratio calculations
--               Ensures we don't divide by zero when calculating accuracy ratios
local MIN_SPELL_SPEED = 50
local MIN_DELAY = 0.01
local MIN_MOVEMENT = 1

-- Global variables
local currentChampion = nil
local championModule = nil
local menu = nil
local loadNotificationTime = 0
local loadNotificationDuration = 2.0 -- Display for 2 seconds

--[[
    ===================================
    ADVANCED PREDICTION SYSTEM
    ===================================
]]
local AdvancedPrediction = {}

-- Prediction accuracy constants
local PREDICTION_ACCURACY = {
    LOW = 0.5,
    MEDIUM = 0.65,
    HIGH = 0.75,
    VERYHIGH = 0.85,
    EXTREME = 0.95
}

-- Helper function to get prediction mode safely
local function GetPredictionMode()
    -- Check if menu is properly initialized
    if not menu or not menu["prediction"] or not menu["prediction"]["mode"] then
        return "standard"  -- Default to standard if menu not ready
    end
    return menu["prediction"]["mode"].index == 1 and "standard" or "advanced"
end

-- Calculate future position based on target velocity and delay
local function CalculateFuturePosition(target, delay)
    if not target or not target:IsValid() then return nil end
    
    local currentPos = target.position
    
    -- If target is not moving, return current position
    if not target.isMoving then
        return currentPos
    end
    
    -- Get movement direction
    local direction = target:GetDirection()
    local moveSpeed = target.charIntermediate and target.charIntermediate.moveSpeed or 325
    if not direction or not direction:IsValid() then return currentPos end
    
    -- Calculate predicted position
    local offset = direction * (moveSpeed * delay)
    local predictedPos = currentPos + offset
    
    return predictedPos
end

-- Advanced prediction with multiple waypoints analysis
function AdvancedPrediction.GetPrediction(source, target, spellData)
    if not source or not source:IsValid() then return nil end
    if not target or not target:IsValid() then return nil end
    if not spellData then return nil end
    
    local result = {
        hitchance = HitChance.Impossible,
        hitChance = HitChance.Impossible,
        castPosition = target.position,
        unitPosition = target.position
    }
    
    local sourcePos = source.position
    local targetPos = target.position
    local distance = sourcePos:Distance(targetPos)
    
    -- Check if target is out of range
    if distance > spellData.range then
        result.hitchance = HitChance.OutOfRange
        result.hitChance = result.hitchance
        return result
    end
    
    -- Check if target is immobile (stunned, rooted, etc.)
    if target.isStunned or target.isRooted or target.isImmovable or target.isSupressed then
        result.hitchance = HitChance.Immobile
        result.hitChance = result.hitchance
        result.castPosition = targetPos
        result.unitPosition = targetPos
        return result
    end
    
    -- Check if target is dashing
    if target.isDashing then
        result.hitchance = HitChance.Dashing
        result.hitChance = result.hitchance
        local dashEndPos = target:GetWayPoint() or targetPos
        result.castPosition = dashEndPos
        result.unitPosition = dashEndPos
        return result
    end
    
    -- Calculate travel time
    local travelTime = 0
    if spellData.speed and spellData.speed > MIN_SPELL_SPEED and spellData.speed < math.huge then
        travelTime = distance / spellData.speed
    end
    
    -- Total delay = cast delay + travel time
    local totalDelay = (spellData.delay or 0) + travelTime
    
    -- Ensure minimum delay to avoid division by zero
    if totalDelay < MIN_DELAY then
        totalDelay = MIN_DELAY
    end
    
    -- Predict future position
    local predictedPos = CalculateFuturePosition(target, totalDelay)
    if not predictedPos then
        result.hitchance = HitChance.Impossible
        result.hitChance = result.hitchance
        return result
    end
    
    result.castPosition = predictedPos
    result.unitPosition = predictedPos
    
    -- Calculate hit chance based on target movement
    if not target.isMoving then
        result.hitchance = HitChance.VeryHigh
        result.hitChance = result.hitchance
    else
        local moveSpeed = target.charIntermediate and target.charIntermediate.moveSpeed or 325
        local spellWidth = spellData.width or 100
        
        local effectiveWidth = spellWidth
        if spellData.boundingRadiusMod then
            effectiveWidth = effectiveWidth + (target.hitboxRadius or 65)
        end
        
        local maxMovement = moveSpeed * totalDelay
        
        -- Prevent division by zero
        if maxMovement < MIN_MOVEMENT then
            maxMovement = MIN_MOVEMENT
        end
        
        local accuracyRatio = effectiveWidth / maxMovement
        
        if accuracyRatio >= PREDICTION_ACCURACY.EXTREME then
            result.hitchance = HitChance.VeryHigh
        elseif accuracyRatio >= PREDICTION_ACCURACY.VERYHIGH then
            result.hitchance = HitChance.High
        elseif accuracyRatio >= PREDICTION_ACCURACY.HIGH then
            result.hitchance = HitChance.Medium
        elseif accuracyRatio >= PREDICTION_ACCURACY.MEDIUM then
            result.hitchance = HitChance.Low
        else
            result.hitchance = HitChance.Low
        end
        result.hitChance = result.hitchance
        
        -- Reduce hit chance if target is far away
        if distance > spellData.range * 0.8 then
            if result.hitchance == HitChance.VeryHigh then
                result.hitchance = HitChance.High
            elseif result.hitchance == HitChance.High then
                result.hitchance = HitChance.Medium
            end
            result.hitChance = result.hitchance
        end
    end
    
    -- Check for collision if needed
    if spellData.collision and spellData.collisionFlags then
        local hasCollision = false
        
        if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithMinions) ~= 0 then
            for _, minion in ObjectManager.enemyLaneMinions:pairs() do
                if minion and minion:IsValid() and minion.isAlive then
                    local minionPos = minion.position
                    local distToMinion = sourcePos:Distance(minionPos)
                    local distToTarget = sourcePos:Distance(predictedPos)
                    
                    if distToMinion < distToTarget then
                        local spellDir = (predictedPos - sourcePos):Normalize()
                        local toMinion = minionPos - sourcePos
                        local projection = toMinion:Dot(spellDir)
                        local perpendicular = toMinion - (spellDir * projection)
                        
                        if perpendicular:Length() < (spellData.width / 2 + (minion.hitboxRadius or 65)) then
                            hasCollision = true
                            break
                        end
                    end
                end
            end
        end
        
        if hasCollision then
            result.hitchance = HitChance.Collision
            result.hitChance = result.hitchance
        end
    end
    
    return result
end

-- Check if current champion is supported
local function IsChampionSupported()
    local playerChampion = Game.localPlayer.charName
    for _, champion in ipairs(SUPPORTED_CHAMPIONS) do
        if playerChampion == champion then
            currentChampion = champion
            return true
        end
    end
    return false
end

-- Display supported champions notification
local function ShowSupportedChampions()
    loadNotificationTime = Game.GetTime()
    
    local championsText = "Supported Champions:\n"
    for _, champion in ipairs(SUPPORTED_CHAMPIONS) do
        championsText = championsText .. "• " .. champion .. "\n"
    end
    
    print("[LS AIO] " .. championsText)
end

--[[
    ===================================
    JINX MODULE
    ===================================
]]
local JinxModule = {}

function JinxModule.Initialize()
    local jinxData = {
        spells = {},
        menu = nil
    }
    
    -- Create spells
    jinxData.spells.Q = SDKSpell.Create(SpellSlot.Q, 700, DamageType.Physical)
    jinxData.spells.W = SDKSpell.Create(SpellSlot.W, 1500, DamageType.Physical)
    jinxData.spells.E = SDKSpell.Create(SpellSlot.E, 925, DamageType.Magical)
    jinxData.spells.R = SDKSpell.Create(SpellSlot.R, 25000, DamageType.Physical)
    
    -- Set skillshot parameters for W
    jinxData.spells.W:SetSkillshot(0.6, 120, 3300, SkillshotType.SkillshotLine, true, 
        bit.bor(CollisionFlag.CollidesWithHeroes, CollisionFlag.CollidesWithMinions), HitChance.High, true)
    
    -- Set skillshot parameters for E
    jinxData.spells.E:SetSkillshot(0.75, 225, math.huge, SkillshotType.SkillshotCircle, false, 
        CollisionFlag.CollidesWithNothing, HitChance.High, false)
    
    -- Set skillshot parameters for R
    jinxData.spells.R:SetSkillshot(0.6, 140, 1700, SkillshotType.SkillshotLine, false, 
        CollisionFlag.CollidesWithHeroes, HitChance.High, true)
    
    -- Create menu
    jinxData.menu = menu:AddMenu("jinx", "Jinx Settings")
    
    local comboMenu = jinxData.menu:AddMenu("combo", "Combo")
    comboMenu:AddCheckBox("useQ", "Use Q", true)
    comboMenu:AddSlider("qRange", "Min Range for Rocket", 550, 500, 700, 10)
    comboMenu:AddCheckBox("useW", "Use W", true)
    comboMenu:AddCheckBox("useE", "Use E", true)
    comboMenu:AddCheckBox("useR", "Use R", true)
    comboMenu:AddSlider("rMinRange", "R Min Range", 1000, 500, 3000, 100)
    comboMenu:AddSlider("rMaxRange", "R Max Range", 4000, 2000, 8000, 100)
    comboMenu:AddCheckBox("rKillable", "R Only if Killable", true)
    
    local harassMenu = jinxData.menu:AddMenu("harass", "Harass")
    harassMenu:AddCheckBox("useW", "Use W", true)
    harassMenu:AddSlider("wMana", "Min Mana % for W", 40, 0, 100, 5)
    
    local drawMenu = jinxData.menu:AddMenu("draw", "Drawing")
    drawMenu:AddCheckBox("drawW", "Draw W Range", true)
    drawMenu:AddCheckBox("drawE", "Draw E Range", true)
    
    return jinxData
end

function JinxModule.GetAttackRange(data)
    local baseRange = Game.localPlayer.charIntermediate.attackRange
    local bonusRange = 0
    
    local qEntry = Game.localPlayer:GetSpellEntry(SpellSlot.Q)
    if qEntry and qEntry:IsValid() and qEntry.isToggled then
        local qLevel = qEntry.level
        if qLevel > 0 then
            bonusRange = 75 + (qLevel * 25)
        end
    end
    
    return baseRange + bonusRange
end

function JinxModule.ShouldUseRockets(data, target)
    if not data.spells.Q:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local distance = Game.localPlayer.position:Distance(target.position)
    local minRocketRange = data.menu["combo"]["qRange"].value
    return distance > minRocketRange
end

function JinxModule.SwitchWeapon(data, useRockets)
    if not data.spells.Q:Ready() then return end
    
    local qEntry = Game.localPlayer:GetSpellEntry(SpellSlot.Q)
    if not qEntry or not qEntry:IsValid() then return end
    
    local isUsingRockets = qEntry.isToggled
    
    if useRockets and not isUsingRockets then
        data.spells.Q:Cast()
    elseif not useRockets and isUsingRockets then
        data.spells.Q:Cast()
    end
end

function JinxModule.GetWDamage(data, target)
    if not target or not target:IsValid() then return 0 end
    
    local wLevel = data.spells.W:Level()
    if wLevel == 0 then return 0 end
    
    local baseDamage = {10, 60, 110, 160, 210}
    local damage = baseDamage[wLevel] + (Game.localPlayer.totalAttackDamage * 1.4)
    
    return DamageLib.CalculatePhysicalDamage(Game.localPlayer, target, damage)
end

function JinxModule.CastW(data, target, usePrediction)
    if not data.spells.W:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local pred
    if usePrediction == "advanced" then
        local spellData = {
            range = 1500,
            width = 120,
            speed = 3300,
            delay = 0.6,
            collision = true,
            collisionFlags = bit.bor(CollisionFlag.CollidesWithHeroes, CollisionFlag.CollidesWithMinions),
            boundingRadiusMod = true
        }
        pred = AdvancedPrediction.GetPrediction(Game.localPlayer, target, spellData)
    else
        pred = data.spells.W:GetPrediction(target)
    end
    
    if pred and pred.hitchance >= HitChance.High then
        return data.spells.W:Cast(pred.castPosition)
    end
    
    return false
end

function JinxModule.CastE(data, target)
    if not data.spells.E:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local pred = data.spells.E:GetPrediction(target)
    if pred and pred.hitchance >= HitChance.High then
        return data.spells.E:Cast(pred.castPosition)
    end
    
    return false
end

function JinxModule.CastR(data, target)
    if not data.spells.R:Ready() then return false end
    if not target or not target:IsValid() then return false end

    local distance = Game.localPlayer.position:Distance(target.position)
    local minRange = data.menu["combo"]["rMinRange"].value
    local maxRange = data.menu["combo"]["rMaxRange"].value
    if distance < minRange or distance > maxRange then return false end

    local damage = data.spells.R:GetDamage(target, 0)
    if data.menu["combo"]["rKillable"].value and damage <= target.totalHealth then
        return false
    end

    local pred = data.spells.R:GetPrediction(target)
    if pred and pred.hitchance >= HitChance.High then
        return data.spells.R:Cast(pred.castPosition)
    end
    return false
end

function JinxModule.OnTick(data)
    local predMode = GetPredictionMode()
    
    if bit.band(Orbwalker.activeMode, OrbwalkerMode.Combo) ~= 0 then
        local target = TargetSelector.GetTarget(data.spells.W.range, DamageType.Physical, Game.localPlayer.position, false)
        if target and target:IsValid() then
            if data.menu["combo"]["useR"].value then
                JinxModule.CastR(data, target)
            end

            if data.menu["combo"]["useW"].value then
                JinxModule.CastW(data, target, predMode)
            end
            
            if data.menu["combo"]["useE"].value then
                JinxModule.CastE(data, target)
            end
            
            if data.menu["combo"]["useQ"].value and data.spells.Q:Ready() then
                local useRockets = JinxModule.ShouldUseRockets(data, target)
                JinxModule.SwitchWeapon(data, useRockets)
            end
        end
    elseif bit.band(Orbwalker.activeMode, OrbwalkerMode.Harass) ~= 0 then
        local target = TargetSelector.GetTarget(data.spells.W.range, DamageType.Physical, Game.localPlayer.position, false)
        if target and target:IsValid() then
            local manaPercent = (Game.localPlayer.mp / Game.localPlayer.maxMp) * 100
            if data.menu["harass"]["useW"].value and manaPercent >= data.menu["harass"]["wMana"].value then
                JinxModule.CastW(data, target, predMode)
            end
        end
    end
end

function JinxModule.OnDraw(data)
    if not Game.localPlayer or not Game.localPlayer.isAlive then return end
    
    local myPos = Game.localPlayer.position
    
    if data.menu["draw"]["drawW"].value then
        Renderer.DrawCircle3D(myPos, data.spells.W.range, 64, 2, 0xFF00FF00)
    end
    
    if data.menu["draw"]["drawE"].value then
        Renderer.DrawCircle3D(myPos, data.spells.E.range, 64, 2, 0xFFFF0000)
    end
end

function JinxModule.Cleanup(data)
    if data.spells.Q then data.spells.Q:Delete() end
    if data.spells.W then data.spells.W:Delete() end
    if data.spells.E then data.spells.E:Delete() end
    if data.spells.R then data.spells.R:Delete() end
end

--[[
    ===================================
    EZREAL MODULE
    ===================================
]]
local EzrealModule = {}

function EzrealModule.Initialize()
    local ezrealData = {
        spells = {},
        menu = nil
    }
    
    -- Create spells
    ezrealData.spells.Q = SDKSpell.Create(SpellSlot.Q, 1150, DamageType.Physical)
    ezrealData.spells.W = SDKSpell.Create(SpellSlot.W, 1000, DamageType.Magical)
    ezrealData.spells.E = SDKSpell.Create(SpellSlot.E, 475, DamageType.Magical)
    ezrealData.spells.R = SDKSpell.Create(SpellSlot.R, 25000, DamageType.Magical)
    
    -- Set skillshot parameters for Q (Mystic Shot)
    ezrealData.spells.Q:SetSkillshot(0.25, 60, 2000, SkillshotType.SkillshotLine, true,
        bit.bor(CollisionFlag.CollidesWithHeroes, CollisionFlag.CollidesWithMinions), HitChance.High, true)
    
    -- Set skillshot parameters for W (Essence Flux)
    ezrealData.spells.W:SetSkillshot(0.25, 80, 1550, SkillshotType.SkillshotLine, false,
        CollisionFlag.CollidesWithNothing, HitChance.High, true)
    
    -- E is a blink, not a skillshot
    
    -- Set skillshot parameters for R (Trueshot Barrage)
    ezrealData.spells.R:SetSkillshot(1.0, 160, 2000, SkillshotType.SkillshotLine, false,
        CollisionFlag.CollidesWithNothing, HitChance.Medium, true)
    
    -- Create menu
    ezrealData.menu = menu:AddMenu("ezreal", "Ezreal Settings")
    
    local comboMenu = ezrealData.menu:AddMenu("combo", "Combo")
    comboMenu:AddCheckBox("useQ", "Use Q", true)
    comboMenu:AddCheckBox("useW", "Use W", true)
    comboMenu:AddCheckBox("useE", "Use E (Aggressive)", false)
    comboMenu:AddCheckBox("useR", "Use R", true)
    comboMenu:AddSlider("rMinRange", "R Min Range", 800, 500, 2000, 100)
    
    local harassMenu = ezrealData.menu:AddMenu("harass", "Harass")
    harassMenu:AddCheckBox("useQ", "Use Q", true)
    harassMenu:AddCheckBox("useW", "Use W", true)
    harassMenu:AddSlider("mana", "Min Mana %", 40, 0, 100, 5)
    
    local drawMenu = ezrealData.menu:AddMenu("draw", "Drawing")
    drawMenu:AddCheckBox("drawQ", "Draw Q Range", true)
    drawMenu:AddCheckBox("drawW", "Draw W Range", true)
    
    return ezrealData
end

function EzrealModule.GetQDamage(data, target)
    if not target or not target:IsValid() then return 0 end
    
    local qLevel = data.spells.Q:Level()
    if qLevel == 0 then return 0 end
    
    -- Q damage: 20/45/70/95/120 (+110% AD + 30% AP)
    local baseDamage = {20, 45, 70, 95, 120}
    local damage = baseDamage[qLevel] + (Game.localPlayer.totalAttackDamage * 1.1) + (Game.localPlayer.totalAbilityPower * 0.3)
    
    return DamageLib.CalculatePhysicalDamage(Game.localPlayer, target, damage)
end

function EzrealModule.GetWDamage(data, target)
    if not target or not target:IsValid() then return 0 end
    
    local wLevel = data.spells.W:Level()
    if wLevel == 0 then return 0 end
    
    -- W damage: 80/135/190/245/300 (+80% bonus AD + 70% AP)
    local baseDamage = {80, 135, 190, 245, 300}
    local bonusAD = Game.localPlayer.totalAttackDamage - Game.localPlayer.baseAttackDamage
    local damage = baseDamage[wLevel] + (bonusAD * 0.8) + (Game.localPlayer.totalAbilityPower * 0.7)
    
    return DamageLib.CalculateMagicDamage(Game.localPlayer, target, damage)
end

function EzrealModule.CastQ(data, target, usePrediction)
    if not data.spells.Q:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local pred
    if usePrediction == "advanced" then
        local spellData = {
            range = 1150,
            width = 60,
            speed = 2000,
            delay = 0.25,
            collision = true,
            collisionFlags = bit.bor(CollisionFlag.CollidesWithHeroes, CollisionFlag.CollidesWithMinions),
            boundingRadiusMod = true
        }
        pred = AdvancedPrediction.GetPrediction(Game.localPlayer, target, spellData)
    else
        pred = data.spells.Q:GetPrediction(target)
    end
    
    if pred and pred.hitchance >= HitChance.High then
        return data.spells.Q:Cast(pred.castPosition)
    end
    
    return false
end

function EzrealModule.CastW(data, target, usePrediction)
    if not data.spells.W:Ready() then return false end
    if not target or not target:IsValid() then return false end
    
    local pred
    if usePrediction == "advanced" then
        local spellData = {
            range = 1000,
            width = 80,
            speed = 1550,
            delay = 0.25,
            collision = false,
            collisionFlags = CollisionFlag.CollidesWithNothing,
            boundingRadiusMod = true
        }
        pred = AdvancedPrediction.GetPrediction(Game.localPlayer, target, spellData)
    else
        pred = data.spells.W:GetPrediction(target)
    end
    
    if pred and pred.hitchance >= HitChance.High then
        return data.spells.W:Cast(pred.castPosition)
    end
    
    return false
end

function EzrealModule.CastE(data, target)
    if not data.spells.E:Ready() then return false end
    if not target or not target:IsValid() then return false end

    local cursorPos = Game.GetCursorWorldPosition()
    local distance = Game.localPlayer.position:Distance(cursorPos)
    if distance > data.spells.E.range then
        cursorPos = Game.localPlayer.position:Extended(target.position, data.spells.E.range)
    end
    return data.spells.E:Cast(cursorPos)
end

function EzrealModule.CastR(data, target, usePrediction)
    if not data.spells.R:Ready() then return false end
    if not target or not target:IsValid() then return false end

    local distance = Game.localPlayer.position:Distance(target.position)
    local minRange = data.menu["combo"]["rMinRange"].value
    if distance < minRange then return false end

    local pred
    if usePrediction == "advanced" then
        local spellData = {
            range = 25000,
            width = 160,
            speed = 2000,
            delay = 1.0,
            collision = false,
            collisionFlags = CollisionFlag.CollidesWithNothing,
            boundingRadiusMod = true
        }
        pred = AdvancedPrediction.GetPrediction(Game.localPlayer, target, spellData)
    else
        pred = data.spells.R:GetPrediction(target)
    end

    if pred and pred.hitchance >= HitChance.Medium then
        return data.spells.R:Cast(pred.castPosition)
    end
    return false
end

function EzrealModule.OnTick(data)
    local predMode = GetPredictionMode()
    
    if bit.band(Orbwalker.activeMode, OrbwalkerMode.Combo) ~= 0 then
        local target = TargetSelector.GetTarget(data.spells.Q.range, DamageType.Physical, Game.localPlayer.position, false)
        if target and target:IsValid() then
            if data.menu["combo"]["useR"].value then
                EzrealModule.CastR(data, target, predMode)
            end

            if data.menu["combo"]["useQ"].value then
                EzrealModule.CastQ(data, target, predMode)
            end
            
            if data.menu["combo"]["useW"].value then
                EzrealModule.CastW(data, target, predMode)
            end

            if data.menu["combo"]["useE"].value then
                EzrealModule.CastE(data, target)
            end
        end
    elseif bit.band(Orbwalker.activeMode, OrbwalkerMode.Harass) ~= 0 then
        local target = TargetSelector.GetTarget(data.spells.Q.range, DamageType.Physical, Game.localPlayer.position, false)
        if target and target:IsValid() then
            local manaPercent = (Game.localPlayer.mp / Game.localPlayer.maxMp) * 100
            if manaPercent >= data.menu["harass"]["mana"].value then
                if data.menu["harass"]["useQ"].value then
                    EzrealModule.CastQ(data, target, predMode)
                end
                
                if data.menu["harass"]["useW"].value then
                    EzrealModule.CastW(data, target, predMode)
                end
            end
        end
    end
end

function EzrealModule.OnDraw(data)
    if not Game.localPlayer or not Game.localPlayer.isAlive then return end
    
    local myPos = Game.localPlayer.position
    
    if data.menu["draw"]["drawQ"].value then
        Renderer.DrawCircle3D(myPos, data.spells.Q.range, 64, 2, 0xFF00FFFF)
    end
    
    if data.menu["draw"]["drawW"].value then
        Renderer.DrawCircle3D(myPos, data.spells.W.range, 64, 2, 0xFFFFFF00)
    end
end

function EzrealModule.Cleanup(data)
    if data.spells.Q then data.spells.Q:Delete() end
    if data.spells.W then data.spells.W:Delete() end
    if data.spells.E then data.spells.E:Delete() end
    if data.spells.R then data.spells.R:Delete() end
end

--[[
    ===================================
    MAIN SCRIPT LOGIC
    ===================================
]]

-- Initialize menu
local function InitializeMenu()
    menu = Menu.CreateMenu("LSAIO", "LS AIO v" .. scriptVersion, 0)
    
    -- Prediction settings (global)
    local predMenu = menu:AddMenu("prediction", "Prediction Settings")
    predMenu:AddList("mode", "Prediction Mode", {"Standard LS", "Advanced"}, 1)
    predMenu:AddInfo("info1", "Standard: Use built-in LS prediction")
    predMenu:AddInfo("info2", "Advanced: Use enhanced prediction system")
end

-- Main OnTick callback
local function OnTick()
    if championModule and championModule.OnTick then
        if currentChampion == "Jinx" then
            JinxModule.OnTick(championModule)
        elseif currentChampion == "Ezreal" then
            EzrealModule.OnTick(championModule)
        end
    end
end

-- Main OnDraw callback
local function OnDraw()
    -- Draw champion-specific elements
    if championModule then
        if currentChampion == "Jinx" then
            JinxModule.OnDraw(championModule)
        elseif currentChampion == "Ezreal" then
            EzrealModule.OnDraw(championModule)
        end
    end
end

-- Initialize the script
local function Initialize()
    -- Check if champion is supported
    if not IsChampionSupported() then
        print("[LS AIO] Champion not supported: " .. Game.localPlayer.charName)
        ShowSupportedChampions()
        return
    end
    
    -- Initialize menu
    InitializeMenu()
    
    -- Initialize champion module
    if currentChampion == "Jinx" then
        championModule = JinxModule.Initialize()
    elseif currentChampion == "Ezreal" then
        championModule = EzrealModule.Initialize()
    end
    
    -- Bind callbacks
    Callback.Bind(CallbackType.OnTick, OnTick)
    Callback.Bind(CallbackType.OnDraw, OnDraw)
    
    -- Show load notification
    ShowSupportedChampions()
    
    -- Print load message
    print("[LS AIO] Loaded successfully! Version " .. scriptVersion)
    print("[LS AIO] Champion: " .. currentChampion)
    print("[LS AIO] Prediction mode: Check menu to select Standard or Advanced")
end

-- Cleanup on unload
local function OnUnload()
    if championModule then
        if currentChampion == "Jinx" then
            JinxModule.Cleanup(championModule)
        elseif currentChampion == "Ezreal" then
            EzrealModule.Cleanup(championModule)
        end
    end
    
    print("[LS AIO] Unloaded successfully!")
    
    return CallbackResult.Dispose
end

-- Register unload callback
Callback.Bind(CallbackType.OnUnload, OnUnload)

-- Start the script
Initialize()
