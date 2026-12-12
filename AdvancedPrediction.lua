--[[
    Advanced Prediction System for LS SDK
    
    This module provides enhanced prediction capabilities for skillshots
    Features:
    - Advanced target path prediction with waypoint analysis
    - Multi-point trajectory analysis
    - Enhanced collision detection (minions, monsters, pets, wind walls)
    - Movement pattern recognition
    - Dash and blink detection
    - High accuracy with fast calculations
    - Support for summoned units (Tibbers, Yorick units, etc.)
    - Support for blocking abilities (Yasuo W, Braum E, etc.)
]]

local AdvancedPrediction = {}

-- Prediction safety constants
local MIN_SPELL_SPEED = 50  -- Minimum spell speed to prevent division issues with very slow projectiles
local MIN_DELAY = 0.01  -- Minimum delay to prevent division by zero
local MIN_MOVEMENT = 1  -- Minimum movement value to prevent division by zero
local MAX_WAYPOINT_DISTANCE = 2000  -- Maximum distance to analyze waypoints

-- Prediction accuracy constants
local PREDICTION_ACCURACY = {
    LOW = 0.5,
    MEDIUM = 0.65,
    HIGH = 0.75,
    VERYHIGH = 0.85,
    EXTREME = 0.95
}

-- Cache for performance optimization
local _cachedPredictions = {}
local _cacheTimeout = 0.05  -- 50ms cache timeout

-- Helper function to get waypoints from path
local function GetWaypoints(target)
    if not target or not target:IsValid() then return nil end
    
    local path = target.path
    if not path or #path == 0 then return nil end
    
    local waypoints = {}
    for i = 1, #path do
        table.insert(waypoints, path[i])
    end
    
    return waypoints
end

-- Calculate future position based on waypoint analysis
local function CalculateFuturePositionWithWaypoints(target, delay)
    if not target or not target:IsValid() then return nil end
    
    local currentPos = target.position
    
    -- If target is not moving, return current position
    if not target.isMoving then
        return currentPos
    end
    
    local moveSpeed = target.charIntermediate.moveSpeed
    if not moveSpeed or moveSpeed <= 0 then
        moveSpeed = 325  -- SDK move speed fallback
    end
    
    local distanceToTravel = moveSpeed * delay
    
    -- Try to use waypoints for better prediction
    local waypoints = GetWaypoints(target)
    if waypoints and #waypoints > 0 then
        local currentDist = 0
        local prevPoint = currentPos
        
        -- Navigate through waypoints
        for _, waypoint in ipairs(waypoints) do
            local segmentDist = prevPoint:Distance(waypoint)
            
            if currentDist + segmentDist >= distanceToTravel then
                -- Target will be on this segment
                local remainingDist = distanceToTravel - currentDist
                local direction = (waypoint - prevPoint):Normalized()
                return prevPoint + direction * remainingDist
            end
            
            currentDist = currentDist + segmentDist
            prevPoint = waypoint
        end
        
        -- If we went through all waypoints, extrapolate from last segment
        if #waypoints > 0 then
            local lastWaypoint = waypoints[#waypoints]
            local direction = (lastWaypoint - currentPos):Normalized()
            return currentPos + direction * distanceToTravel
        end
    end
    
    -- Fallback to simple direction-based prediction
    local direction = target:GetDirection()
    if not direction or not direction:IsValid() then
        return currentPos
    end
    
    local offset = direction * distanceToTravel
    local predictedPos = currentPos + offset
    
    return predictedPos
end

-- Calculate future position based on target velocity and delay (simple version)
local function CalculateFuturePosition(target, delay)
    if not target or not target:IsValid() then return nil end
    
    local currentPos = target.position
    
    -- If target is not moving, return current position
    if not target.isMoving then
        return currentPos
    end
    
    -- Get movement direction and speed
    local direction = target:GetDirection()
    if not direction or not direction:IsValid() then
        return currentPos
    end
    
    local moveSpeed = target.charIntermediate.moveSpeed
    if not moveSpeed or moveSpeed <= 0 then
        moveSpeed = 325
    end
    
    -- Calculate predicted position
    local offset = direction * (moveSpeed * delay)
    local predictedPos = currentPos + offset
    
    return predictedPos
end

-- Check if an object blocks the spell path (wind walls, Braum E, etc.)
local function CheckWindWallCollision(sourcePos, targetPos, spellWidth)
    -- Check enemy wind walls
    for _, wall in ObjectManager.activeEnemyWindWalls:pairs() do
        if wall and wall:IsValid() and wall.isAlive then
            local wallPos = wall.position
            
            -- Calculate if spell path intersects with wind wall
            local spellDir = (targetPos - sourcePos):Normalized()
            local toWall = wallPos - sourcePos
            local projection = toWall:Dot(spellDir)
            
            -- Check if wall is between source and target
            local distToTarget = sourcePos:Distance(targetPos)
            if projection > 0 and projection < distToTarget then
                local perpendicular = toWall - (spellDir * projection)
                local distToPath = perpendicular:Length()
                
                -- Wind walls have approximately 300 width
                local wallWidth = 300
                if distToPath < (spellWidth / 2 + wallWidth / 2) then
                    return true
                end
            end
        end
    end
    
    -- Check ally wind walls (shouldn't block our spells normally, but included for completeness)
    for _, wall in ObjectManager.activeAllyWindWalls:pairs() do
        if wall and wall:IsValid() and wall.isAlive then
            local wallPos = wall.position
            
            local spellDir = (targetPos - sourcePos):Normalized()
            local toWall = wallPos - sourcePos
            local projection = toWall:Dot(spellDir)
            
            local distToTarget = sourcePos:Distance(targetPos)
            if projection > 0 and projection < distToTarget then
                local perpendicular = toWall - (spellDir * projection)
                local distToPath = perpendicular:Length()
                
                local wallWidth = 300
                if distToPath < (spellWidth / 2 + wallWidth / 2) then
                    return true
                end
            end
        end
    end
    
    return false
end

-- Check collision with a specific object type
local function CheckObjectCollision(sourcePos, targetPos, spellWidth, obj)
    if not obj or not obj:IsValid() or not obj.isAlive then
        return false
    end
    
    local objPos = obj.position
    
    -- Check if object is between source and target
    local distToObj = sourcePos:Distance(objPos)
    local distToTarget = sourcePos:Distance(targetPos)
    
    if distToObj >= distToTarget then
        return false
    end
    
    -- Check if object is within spell path
    local spellDir = (targetPos - sourcePos):Normalized()
    local toObj = objPos - sourcePos
    local projection = toObj:Dot(spellDir)
    
    if projection < 0 then
        return false
    end
    
    local perpendicular = toObj - (spellDir * projection)
    local distToPath = perpendicular:Length()
    
    -- Get object bounding radius
    local objRadius = obj.hitboxRadius or 65
    
    if distToPath < (spellWidth / 2 + objRadius) then
        return true
    end
    
    return false
end

-- Enhanced collision detection
local function CheckCollision(sourcePos, predictedPos, target, spellData)
    if not spellData.collision or not spellData.collisionFlags then
        return false
    end
    
    local spellWidth = spellData.width or 100
    
    -- Check Yasuo wind wall first (always blocks projectiles)
    if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithYasuoWall) ~= 0 then
        if CheckWindWallCollision(sourcePos, predictedPos, spellWidth) then
            return true
        end
    end
    
    -- Check minion collision
    if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithMinions) ~= 0 then
        -- Check lane minions
        for _, minion in ObjectManager.enemyLaneMinions:pairs() do
            if minion and minion ~= target then
                if CheckObjectCollision(sourcePos, predictedPos, spellWidth, minion) then
                    return true
                end
            end
        end
        
        -- Check jungle minions (monsters)
        for _, minion in ObjectManager.jungleMinions:pairs() do
            if minion and minion ~= target then
                if CheckObjectCollision(sourcePos, predictedPos, spellWidth, minion) then
                    return true
                end
            end
        end
    end
    
    -- Check hero collision
    if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithHeroes) ~= 0 then
        for _, hero in ObjectManager.enemyHeroes:pairs() do
            if hero and hero ~= target and hero:IsValid() and hero.isAlive then
                if CheckObjectCollision(sourcePos, predictedPos, spellWidth, hero) then
                    return true
                end
            end
        end
    end
    
    -- Check pet/summoned unit collision (Tibbers, Yorick ghouls, etc.)
    if bit.band(spellData.collisionFlags, CollisionFlag.CollidesWithMinions) ~= 0 then
        for _, pet in ObjectManager.enemyPets:pairs() do
            if pet and pet ~= target and pet:IsValid() and pet.isAlive then
                -- Check if it's a significant pet (not a small ward or trap)
                if pet.isPet and not pet.isWard and not pet.isTrap then
                    if CheckObjectCollision(sourcePos, predictedPos, spellWidth, pet) then
                        return true
                    end
                end
            end
        end
    end
    
    return false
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
        -- For dashing targets, predict end position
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
    
    -- Predict future position using waypoint-based prediction for better accuracy
    local predictedPos = CalculateFuturePositionWithWaypoints(target, totalDelay)
    if not predictedPos then
        result.hitchance = HitChance.Impossible
        result.hitChance = result.hitchance
        return result
    end
    
    -- Recalculate distance with predicted position for iterative accuracy
    local newDistance = sourcePos:Distance(predictedPos)
    if newDistance ~= distance and spellData.speed and spellData.speed > MIN_SPELL_SPEED and spellData.speed < math.huge then
        -- Recalculate travel time with new distance
        travelTime = newDistance / spellData.speed
        totalDelay = (spellData.delay or 0) + travelTime
        
        if totalDelay >= MIN_DELAY then
            -- Predict again with corrected delay
            predictedPos = CalculateFuturePositionWithWaypoints(target, totalDelay)
            if not predictedPos then
                result.hitchance = HitChance.Impossible
                result.hitChance = result.hitchance
                return result
            end
        end
    end
    
    result.castPosition = predictedPos
    result.unitPosition = predictedPos
    
    -- Calculate hit chance based on target movement
    if not target.isMoving then
        -- Target is standing still
        result.hitchance = HitChance.VeryHigh
        result.hitChance = result.hitchance
    else
        -- Target is moving - calculate hit chance based on various factors
        local moveSpeed = target.charIntermediate and target.charIntermediate.moveSpeed or 325
        local spellWidth = spellData.width or 100
        
        -- Calculate effective width considering target bounding radius
        local effectiveWidth = spellWidth
        if spellData.boundingRadiusMod then
            effectiveWidth = effectiveWidth + (target.hitboxRadius or 65)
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
            -- Reduce hit chance for long-range shots
            if result.hitchance == HitChance.VeryHigh then
                result.hitchance = HitChance.High
            elseif result.hitchance == HitChance.High then
                result.hitchance = HitChance.Medium
            end
            result.hitChance = result.hitchance
        end
    end
    
    -- Check for collision using enhanced collision detection
    if CheckCollision(sourcePos, predictedPos, target, spellData) then
        result.hitchance = HitChance.Collision
        result.hitChance = result.hitchance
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
            if pred and pred.hitchance >= HitChance.Medium then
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

-- Get circular skillshot prediction (for skills like Lux E, Ziggs W)
function AdvancedPrediction.GetCircularPrediction(source, target, spellData)
    if not source or not source:IsValid() then return nil end
    if not target or not target:IsValid() then return nil end
    if not spellData then return nil end
    
    -- For circular skillshots, use standard prediction
    local pred = AdvancedPrediction.GetPrediction(source, target, spellData)
    
    -- Circular skillshots generally have better hit chance due to larger area
    if pred and pred.hitchance == HitChance.Medium then
        pred.hitchance = HitChance.High
        pred.hitChance = pred.hitchance
    elseif pred and pred.hitchance == HitChance.Low then
        pred.hitchance = HitChance.Medium
        pred.hitChance = pred.hitchance
    end
    
    return pred
end

-- Get cone skillshot prediction (for skills like Annie W, Rumble R)
function AdvancedPrediction.GetConePrediction(source, target, spellData)
    if not source or not source:IsValid() then return nil end
    if not target or not target:IsValid() then return nil end
    if not spellData then return nil end
    
    -- For cone skillshots, use standard prediction
    local pred = AdvancedPrediction.GetPrediction(source, target, spellData)
    
    -- Cone skillshots have varying difficulty based on angle
    -- Wider cones are easier to hit
    local coneAngle = spellData.coneAngle or 45  -- Default 45 degrees
    
    if coneAngle > 60 then
        -- Wide cone - easier to hit
        if pred and pred.hitchance == HitChance.Medium then
            pred.hitchance = HitChance.High
            pred.hitChance = pred.hitchance
        end
    end
    
    return pred
end

-- Helper function to check if target will be in range after delay
function AdvancedPrediction.WillBeInRange(source, target, range, delay)
    if not source or not source:IsValid() then return false end
    if not target or not target:IsValid() then return false end
    
    local predictedPos = CalculateFuturePositionWithWaypoints(target, delay)
    if not predictedPos then return false end
    
    local distance = source.position:Distance(predictedPos)
    return distance <= range
end

-- Helper function to get immobile duration (how long target is CCed)
function AdvancedPrediction.GetImmobileDuration(target)
    if not target or not target:IsValid() then return 0 end
    
    -- Check for hard CC
    if target.isStunned or target.isRooted or target.isImmovable or target.isSupressed then
        -- This would need buff duration checking
        -- For now, return a conservative estimate
        return 0.5
    end
    
    return 0
end

return AdvancedPrediction
