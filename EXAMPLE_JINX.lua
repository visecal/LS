--[[
    Example: Basic Jinx Usage
    
    This is a simplified example showing the core concepts
    of how the Jinx script works with the SDK.
]]

-- Load the Jinx script
-- In actual usage, the SDK will load this automatically

local function ExampleComboLogic()
    -- Get the best target in range
    local target = TargetSelector.GetTarget(1500, DamageType.Physical, Game.localPlayer.position, false)
    
    if not target then
        return -- No target found
    end
    
    -- Example 1: Cast W skillshot with prediction
    if W:Ready() then
        local prediction = W:GetPrediction(target)
        if prediction and prediction.hitchance >= HitChance.High then
            W:Cast(prediction.castPosition)
        end
    end
    
    -- Example 2: Switch Q based on distance
    if Q:Ready() then
        local distance = Game.localPlayer.position:Distance(target.position)
        if distance > 600 then
            -- Target is far, use rockets
            SwitchWeapon(true)
        else
            -- Target is close, use minigun
            SwitchWeapon(false)
        end
    end
    
    -- Example 3: Cast E on target path
    if E:Ready() then
        local prediction = E:GetPrediction(target)
        if prediction and prediction.hitchance >= HitChance.High then
            E:Cast(prediction.castPosition)
        end
    end
    
    -- Example 4: Cast R if target is killable
    if R:Ready() then
        local rDamage = GetRDamage(target)
        if rDamage > target.totalHealth then
            local prediction = R:GetPrediction(target)
            if prediction and prediction.hitchance >= HitChance.High then
                R:Cast(prediction.castPosition)
            end
        end
    end
end

--[[
    Key SDK Concepts Used:
    
    1. TargetSelector.GetTarget() - Gets best target
    2. SDKSpell:Ready() - Checks if spell is ready
    3. SDKSpell:GetPrediction() - Gets prediction for target
    4. SDKSpell:Cast() - Casts the spell
    5. Game.localPlayer - Reference to your champion
    6. ObjectManager - Access to game objects
    7. Callback.Bind() - Register event handlers
    8. Menu API - Create configuration options
]]
