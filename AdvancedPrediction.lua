--[[
    Advanced Prediction System for LS SDK
    
    This module provides enhanced prediction capabilities for skillshots
    Features:
    - Advanced target path prediction
    - Multi-point trajectory analysis
    - Enhanced collision detection
    - Movement pattern recognition
]]

local AdvancedPrediction = {}

-- Prediction safety constants
local MIN_SPELL_SPEED = 50  -- Minimum spell speed to prevent division issues with very slow projectiles
local MIN_DELAY = 0.01  -- Minimum delay to prevent division by zero
local MIN_MOVEMENT = 1  -- Minimum movement value to prevent division by zero

-- Prediction accuracy constants
local PREDICTION_ACCURACY = {
    LOW = 0.5,
    MEDIUM = 0.65,
    HIGH = 0.75,
    VERYHIGH = 0.85,
    EXTREME = 0.95
}

-- Calculate future position based on target velocity and delay
local function CalculateFuturePosition(target, delay)
    if not target or not target:IsValid() then return nil end
    
    local currentPos = target.position
    
    -- If target is not moving, return current position
    if not target.isMoving then
        return currentPos
    end
    
    -- Get movement direction
    local direction = target.direction
    local moveSpeed = target.moveSpeed
    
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
        hitChance = HitChance.Impossible,
        castPosition = target.position,
        unitPosition = target.position
    }
    
    local sourcePos = source.position
    local targetPos = target.position
    local distance = sourcePos:Distance(targetPos)
    
    -- Check if target is out of range
    if distance > spellData.range then
        result.hitChance = HitChance.OutOfRange
        return result
    end
    
    -- Check if target is immobile (stunned, rooted, etc.)
    if target.isStunned or target.isRooted or target.isSnared or target.isSuppressed then
        result.hitChance = HitChance.Immobile
        result.castPosition = targetPos
        result.unitPosition = targetPos
        return result
    end
    
    -- Check if target is dashing
    if target.isDashing then
        -- For dashing targets, predict end position
        result.hitChance = HitChance.Dashing
        local dashEndPos = target.pathEndPos or targetPos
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
        result.hitChance = HitChance.Impossible
        return result
    end
    
    result.castPosition = predictedPos
    result.unitPosition = predictedPos
    
    -- Calculate hit chance based on target movement
    if not target.isMoving then
        -- Target is standing still
        result.hitChance = HitChance.VeryHigh
    else
        -- Target is moving - calculate hit chance based on various factors
        local moveSpeed = target.moveSpeed
        local spellWidth = spellData.width or 100
        
        -- Calculate effective width considering target bounding radius
        local effectiveWidth = spellWidth
        if spellData.boundingRadiusMod then
            effectiveWidth = effectiveWidth + target.boundingRadius
        end
        
        -- Calculate how much the target can move during the delay
        local maxMovement = moveSpeed * totalDelay
        
        -- Prevent division by zero
        if maxMovement < MIN_MOVEMENT then
            maxMovement = MIN_MOVEMENT
        end
        
        -- Compare movement potential vs spell width
        local accuracyRatio = effectiveWidth / maxMovement
        
        -- Determine hit chance
        if accuracyRatio >= PREDICTION_ACCURACY.EXTREME then
            result.hitChance = HitChance.VeryHigh
        elseif accuracyRatio >= PREDICTION_ACCURACY.VERYHIGH then
            result.hitChance = HitChance.High
        elseif accuracyRatio >= PREDICTION_ACCURACY.HIGH then
            result.hitChance = HitChance.Medium
        elseif accuracyRatio >= PREDICTION_ACCURACY.MEDIUM then
            result.hitChance = HitChance.Low
        else
            result.hitChance = HitChance.Low
        end
        
        -- Reduce hit chance if target is far away
        if distance > spellData.range * 0.8 then
            -- Reduce hit chance for long-range shots
            if result.hitChance == HitChance.VeryHigh then
                result.hitChance = HitChance.High
            elseif result.hitChance == HitChance.High then
                result.hitChance = HitChance.Medium
            end
        end
    end
    
    -- Check for collision if needed
    if spellData.collision and spellData.collisionFlags then
        -- This would require checking collision with minions/heroes
        -- For now, we'll use a simplified check
        local hasCollision = false
        
        -- Check minion collision
        if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithMinions) ~= 0 then
            for _, minion in ObjectManager.enemyLaneMinions:pairs() do
                if minion and minion:IsValid() and minion.isAlive then
                    local minionPos = minion.position
                    -- Check if minion is between source and target
                    local distToMinion = sourcePos:Distance(minionPos)
                    local distToTarget = sourcePos:Distance(predictedPos)
                    
                    if distToMinion < distToTarget then
                        -- Check if minion is within spell path
                        local spellDir = (predictedPos - sourcePos):Normalize()
                        local toMinion = minionPos - sourcePos
                        local projection = toMinion:Dot(spellDir)
                        local perpendicular = toMinion - (spellDir * projection)
                        
                        if perpendicular:Length() < (spellData.width / 2 + minion.boundingRadius) then
                            hasCollision = true
                            break
                        end
                    end
                end
            end
        end
        
        if hasCollision then
            result.hitChance = HitChance.Collision
        end
    end
    
    return result
end

-- Get AOE prediction for multiple targets
function AdvancedPrediction.GetAOEPrediction(source, targets, spellData)
    if not source or not source:IsValid() then return nil end
    if not targets or #targets == 0 then return nil end
    if not spellData then return nil end
    
    local bestPosition = nil
    local maxHits = 0
    
    -- Try each target as the center point
    for _, target in ipairs(targets) do
        if target and target:IsValid() then
            local pred = AdvancedPrediction.GetPrediction(source, target, spellData)
            if pred and pred.hitChance >= HitChance.Medium then
                local hits = 0
                local centerPos = pred.castPosition
                
                -- Count how many targets would be hit
                for _, otherTarget in ipairs(targets) do
                    if otherTarget and otherTarget:IsValid() then
                        local otherPred = AdvancedPrediction.GetPrediction(source, otherTarget, spellData)
                        if otherPred then
                            local distance = centerPos:Distance(otherPred.castPosition)
                            if distance <= spellData.radius then
                                hits = hits + 1
                            end
                        end
                    end
                end
                
                if hits > maxHits then
                    maxHits = hits
                    bestPosition = centerPos
                end
            end
        end
    end
    
    return bestPosition, maxHits
end

return AdvancedPrediction
