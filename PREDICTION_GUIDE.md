# Advanced Prediction System Guide

## Overview

The Advanced Prediction System for LS SDK provides enhanced skillshot prediction with high accuracy and intelligent collision detection. This system is designed to predict target positions for directional skillshots while accounting for various game elements that can block or affect the spell's trajectory.

## Key Features

### 1. **Intelligent Movement Prediction**
- **Waypoint-Based Analysis**: Analyzes target's path waypoints for accurate trajectory prediction
- **Iterative Refinement**: Recalculates prediction with updated travel time for increased accuracy
- **Dash Detection**: Special handling for dashing targets with end position prediction
- **Immobility Detection**: Identifies stunned, rooted, snared, or suppressed targets

### 2. **Comprehensive Collision Detection**

#### Wind Walls (Yasuo W)
- Automatically detects active wind walls from both teams
- Calculates intersection between spell path and wind wall position
- ~300 unit width detection for accurate blocking

#### Minions & Monsters
- **Lane Minions**: Detects collision with enemy lane minions
- **Jungle Monsters**: Accounts for jungle creeps (Dragon, Baron, buffs, camps)
- **Accurate Hitbox**: Uses proper bounding radius for each unit type

#### Summoned Units & Pets
- **Annie's Tibbers**: Detected as significant pet unit
- **Yorick's Ghouls**: Includes Maiden and other summons
- **Heimerdinger's Turrets**: Accounts for placed turrets
- **Other Pets**: Filters out wards and traps, focuses on collision-relevant pets

#### Hero Collision
- Detects enemy heroes blocking spell path
- Useful for skills that stop on first champion hit

### 3. **Hit Chance Calculation**

The system calculates hit chance based on multiple factors:

#### Factors Considered:
- **Movement Speed**: Target's current movement speed
- **Spell Width**: Effective width including bounding radius modifier
- **Distance**: Reduces hit chance for long-range shots (>80% of max range)
- **Delay**: Total delay including cast time and travel time
- **Movement Pattern**: Whether target is moving or standing still

#### Hit Chance Levels:
```lua
HitChance.Impossible    -- Cannot hit (invalid target)
HitChance.OutOfRange    -- Target too far
HitChance.Collision     -- Path blocked by collision
HitChance.Low           -- 50-65% confidence
HitChance.Medium        -- 65-75% confidence
HitChance.High          -- 75-85% confidence
HitChance.VeryHigh      -- 85%+ confidence
HitChance.Immobile      -- Target is CC'd (highest confidence)
HitChance.Dashing       -- Target is dashing (predictable path)
```

### 4. **Performance Optimization**
- Efficient geometric calculations
- Early exit conditions
- Minimal redundant processing
- Optimized collision checking order (wind walls first, then critical blockers)

## Usage Examples

### Basic Line Skillshot

```lua
local AdvancedPrediction = require("AdvancedPrediction")

-- Set up spell data
local spellData = {
    range = 1500,
    speed = 1700,
    delay = 0.25,
    width = 80,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}

-- Get prediction
local pred = AdvancedPrediction.GetPrediction(
    Game.localPlayer,  -- source
    target,            -- target enemy
    spellData          -- spell configuration
)

if pred and pred.hitChance >= HitChance.High then
    -- Cast spell at predicted position
    CastSpell(pred.castPosition)
end
```

### AOE Skillshot (Multiple Targets)

```lua
local targets = {}
for _, enemy in ObjectManager.enemyHeroes:pairs() do
    if enemy:IsValidTarget(1000) then
        table.insert(targets, enemy)
    end
end

local spellData = {
    range = 1000,
    speed = 1400,
    delay = 0.5,
    width = 250,
    radius = 250,  -- AOE radius
    collision = false,
    collisionFlags = CollisionFlag.CollidesWithNothing
}

local castPos, hitCount = AdvancedPrediction.GetAOEPrediction(
    Game.localPlayer,
    targets,
    spellData
)

if castPos and hitCount >= 2 then
    -- Cast AOE at position that hits multiple enemies
    CastSpell(castPos)
end
```

### Circular Skillshot

```lua
local spellData = {
    range = 900,
    speed = 1300,
    delay = 0.75,
    width = 300,
    collision = false,
    collisionFlags = CollisionFlag.CollidesWithNothing
}

local pred = AdvancedPrediction.GetCircularPrediction(
    Game.localPlayer,
    target,
    spellData
)

if pred and pred.hitChance >= HitChance.Medium then
    CastSpell(pred.castPosition)
end
```

### With Hero Collision (Skillshots that stop on first champion)

```lua
local spellData = {
    range = 1050,
    speed = 2000,
    delay = 0.25,
    width = 70,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}

local pred = AdvancedPrediction.GetPrediction(
    Game.localPlayer,
    target,
    spellData
)

if pred and pred.hitChance >= HitChance.High then
    CastSpell(pred.castPosition)
end
```

## API Reference

### Functions

#### `AdvancedPrediction.GetPrediction(source, target, spellData)`
Main prediction function for linear skillshots.

**Parameters:**
- `source` (AIBaseClient): The caster (usually Game.localPlayer)
- `target` (AIBaseClient): The target enemy unit
- `spellData` (table): Spell configuration (see Spell Data Structure)

**Returns:**
- `result` (table): Prediction result with fields:
  - `hitChance` (HitChance): Confidence level
  - `castPosition` (Vector3): Where to cast the spell
  - `unitPosition` (Vector3): Predicted target position

#### `AdvancedPrediction.GetAOEPrediction(source, targets, spellData)`
Finds optimal position to hit multiple targets with AOE.

**Parameters:**
- `source` (AIBaseClient): The caster
- `targets` (table): Array of target AIBaseClient units
- `spellData` (table): Spell configuration including `radius` field

**Returns:**
- `bestPosition` (Vector3): Optimal cast position
- `maxHits` (number): Number of targets that would be hit

#### `AdvancedPrediction.GetCircularPrediction(source, target, spellData)`
Optimized prediction for circular skillshots (slightly better hit chance).

#### `AdvancedPrediction.GetConePrediction(source, target, spellData)`
Prediction for cone-shaped skillshots.

#### `AdvancedPrediction.WillBeInRange(source, target, range, delay)`
Checks if target will be in range after specified delay.

**Parameters:**
- `source` (AIBaseClient): The caster
- `target` (AIBaseClient): The target
- `range` (number): Range to check
- `delay` (number): Delay in seconds

**Returns:**
- `boolean`: true if target will be in range

### Spell Data Structure

```lua
{
    range = 1000,          -- Maximum cast range
    speed = 1500,          -- Projectile speed (use math.huge for instant)
    delay = 0.25,          -- Cast delay in seconds
    width = 80,            -- Skillshot width
    radius = 200,          -- For AOE spells (optional)
    collision = true,      -- Enable collision checking
    collisionFlags = ...,  -- Bitwise OR of CollisionFlag values
    boundingRadiusMod = true,  -- Add target bounding radius to width
    coneAngle = 45,       -- For cone spells (optional)
}
```

### Collision Flags

Combine multiple flags using bitwise OR:

```lua
-- Single flag
CollisionFlag.CollidesWithMinions

-- Multiple flags
bit.bor(
    CollisionFlag.CollidesWithMinions,
    CollisionFlag.CollidesWithYasuoWall,
    CollisionFlag.CollidesWithHeroes
)

-- Available flags:
-- - CollidesWithNothing
-- - CollidesWithYasuoWall
-- - CollidesWithMinions
-- - CollidesWithWalls
-- - CollidesWithStructures
-- - CollidesWithHeroes
```

## Champion-Specific Examples

### Jinx W (Zap!)
```lua
local W_Data = {
    range = 1500,
    speed = 3300,
    delay = 0.6,
    width = 120,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Ezreal Q (Mystic Shot)
```lua
local Q_Data = {
    range = 1150,
    speed = 2000,
    delay = 0.25,
    width = 60,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Lux Q (Light Binding)
```lua
local Q_Data = {
    range = 1175,
    speed = 1200,
    delay = 0.25,
    width = 80,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

### Ahri E (Charm)
```lua
local E_Data = {
    range = 975,
    speed = 1550,
    delay = 0.25,
    width = 60,
    collision = true,
    collisionFlags = bit.bor(
        CollisionFlag.CollidesWithMinions,
        CollisionFlag.CollidesWithHeroes,
        CollisionFlag.CollidesWithYasuoWall
    ),
    boundingRadiusMod = true
}
```

## Best Practices

### 1. Choose Appropriate Hit Chance Threshold
```lua
-- For harass/poke (be conservative)
if pred.hitChance >= HitChance.High then

-- For combo/all-in (can be more aggressive)
if pred.hitChance >= HitChance.Medium then

-- For critical spells (be very conservative)
if pred.hitChance >= HitChance.VeryHigh then
```

### 2. Handle Different Scenarios
```lua
local pred = AdvancedPrediction.GetPrediction(source, target, spellData)

if not pred then
    return  -- Invalid prediction
end

if pred.hitChance == HitChance.OutOfRange then
    -- Target too far, maybe reposition
    return
end

if pred.hitChance == HitChance.Collision then
    -- Path blocked, wait or reposition
    return
end

if pred.hitChance == HitChance.Immobile then
    -- Target is CC'd, guaranteed hit!
    CastSpell(pred.castPosition)
    return
end

if pred.hitChance >= HitChance.High then
    CastSpell(pred.castPosition)
end
```

### 3. Optimize for Performance
```lua
-- Cache predictions if checking same target multiple times
local cachedPred = nil
local cacheTime = 0

function GetCachedPrediction(target)
    local currentTime = Game.time
    if cachedPred and currentTime - cacheTime < 0.05 then
        return cachedPred
    end
    
    cachedPred = AdvancedPrediction.GetPrediction(
        Game.localPlayer, target, spellData
    )
    cacheTime = currentTime
    
    return cachedPred
end
```

### 4. Combine with Mana Management
```lua
-- Don't waste mana on low hit chance
if pred.hitChance >= HitChance.High then
    if Game.localPlayer.mp >= spell:ManaCost() then
        CastSpell(pred.castPosition)
    end
end
```

## Technical Details

### Waypoint Analysis Algorithm

1. **Extract Waypoints**: Get target's path waypoints
2. **Calculate Distance**: Determine how far target moves in delay time
3. **Navigate Path**: Walk through waypoints until distance covered
4. **Interpolate**: Find exact position on path segment
5. **Iterative Refinement**: Recalculate with updated distance for accuracy

### Collision Detection Algorithm

1. **Wind Wall Check**: First priority (always blocks)
2. **Calculate Spell Path**: Direction vector from source to predicted position
3. **For Each Object**:
   - Check if between source and target
   - Project object position onto spell path
   - Calculate perpendicular distance
   - Compare to effective width (spell width + object radius)
4. **Return**: true if any collision detected

### Hit Chance Calculation Formula

```
effectiveWidth = spellWidth + (targetRadius if boundingRadiusMod)
maxMovement = targetMoveSpeed × totalDelay
accuracyRatio = effectiveWidth / maxMovement

If accuracyRatio >= 0.95: VeryHigh
If accuracyRatio >= 0.85: High
If accuracyRatio >= 0.75: Medium
If accuracyRatio >= 0.65: Low
Else: Low

Reduce by one level if distance > 80% of range
```

## Troubleshooting

### Prediction Too Conservative
- Lower the hit chance threshold (High → Medium)
- Increase spell width slightly in data
- Verify spell speed is correct

### Prediction Too Aggressive
- Raise the hit chance threshold (Medium → High)
- Verify collision flags are set correctly
- Check if delay includes cast time

### Spells Cast Behind Target
- Verify spell speed is not 0 or negative
- Check that delay is positive
- Ensure target direction is valid

### Collisions Not Detected
- Verify collision flags are set: `collision = true`
- Check collisionFlags includes appropriate flags
- Ensure ObjectManager lists are accessible

## Performance Notes

- **Typical Processing Time**: < 1ms per prediction
- **Collision Checks**: ~0.1-0.5ms depending on unit count
- **Waypoint Analysis**: Negligible overhead
- **Recommended Call Frequency**: Max once per game tick per target

## Future Enhancements

Potential areas for future improvement:
- Buff duration tracking for accurate immobile time
- Machine learning for player behavior prediction
- Terrain analysis for wall-following paths
- Blink/Flash prediction
- Reaction time modeling

---

**Version**: 2.0  
**Last Updated**: December 2024  
**Compatibility**: LegendsEN SDK  
**Author**: LS SDK Team
