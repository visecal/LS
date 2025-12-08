# LS AIO (All-In-One) Script

A comprehensive multi-champion automation script for League of Legends, built using the LegendsEN SDK.

## Overview

The LS AIO script is an all-in-one solution that supports multiple champions with advanced features including:
- **Multi-champion support** with automatic detection
- **Advanced prediction system** for accurate skillshots
- **Customizable prediction modes** (Standard LS or Advanced)
- **Smart menu configuration** per champion
- **Load notification system** that displays supported champions

## Supported Champions

### Currently Supported:
1. **Jinx** - ADC with range management and skillshots
2. **Ezreal** - ADC with skillshots and poke

The script automatically detects which champion you're playing and loads the appropriate module.

## Features

### Advanced Prediction System

The script includes a new advanced prediction module (`AdvancedPrediction.lua`) that provides:

- **Enhanced target path prediction** - Analyzes target movement patterns
- **Multi-point trajectory analysis** - Considers multiple waypoints
- **Improved collision detection** - Better minion/champion collision checks
- **Movement pattern recognition** - Adapts to target behavior
- **Accuracy-based hit chance calculation** - More realistic hit chance estimation

### Prediction Modes

You can choose between two prediction modes in the menu:

1. **Standard LS** - Uses the built-in LS SDK prediction system
2. **Advanced** - Uses the new advanced prediction system with enhanced accuracy

### Load Notification

When the script loads, it displays:
- A notification in the center of the screen for 2 seconds
- The current champion being played
- List of all supported champions
- Console messages with script information

## Champion Modules

### Jinx Module

**Abilities:**
- **Q (Switcheroo!)**: Automatic weapon switching between minigun and rockets
  - Switches based on target distance
  - Optimal range management for DPS
  
- **W (Zap!)**: Skillshot with prediction
  - Line skillshot with collision detection
  - Supports both prediction modes
  
- **E (Flame Chompers!)**: Trap placement
  - Smart trap placement on enemy path
  
- **R (Super Mega Death Rocket!)**: Global ultimate
  - Configurable range settings

**Menu Options:**
- Combo settings: Enable/disable each ability, range configurations
- Harass settings: Mana management, ability toggles
- Drawing settings: Range indicators

### Ezreal Module

**Abilities:**
- **Q (Mystic Shot)**: Skillshot line ability
  - Fast projectile with collision
  - Primary poke and damage tool
  - Supports both prediction modes
  
- **W (Essence Flux)**: Skillshot line ability
  - No collision
  - Magic damage
  - Supports both prediction modes
  
- **E (Arcane Shift)**: Blink ability
  - Can be used aggressively in combo (optional)
  
- **R (Trueshot Barrage)**: Global ultimate
  - Long-range execution tool

**Menu Options:**
- Combo settings: Q, W, E, R toggles, range settings
- Harass settings: Q, W toggles, mana management
- Drawing settings: Q and W range indicators

## Installation

1. Make sure you have the LegendsEN SDK installed
2. Copy `LSAIO.lua` to your SDK scripts folder
   - Note: `AdvancedPrediction.lua` is optional (functionality is already included in LSAIO.lua)
3. Load the script in-game when playing a supported champion

## Usage

### Starting the Script

1. Load the script when playing Jinx or Ezreal
2. A notification will appear showing supported champions
3. The script will automatically initialize the correct champion module
4. Configure your settings in the menu

### Selecting Prediction Mode

1. Open the script menu
2. Go to "Prediction Settings"
3. Choose between:
   - **Standard LS**: Traditional prediction (faster, reliable)
   - **Advanced**: Enhanced prediction (more accurate, slightly more processing)

### Combo Mode

Activate by pressing the Combo key (usually Space):
- Uses all enabled abilities aggressively
- Automatic skillshot prediction
- Smart ability timing

### Harass Mode

Activate by pressing the Harass key:
- Pokes enemies while managing mana
- Only uses configured abilities
- Respects mana thresholds

## Configuration

### Global Settings

**Prediction Settings:**
- **Prediction Mode**: Choose between Standard LS or Advanced
- Info tooltips explaining each mode

### Champion-Specific Settings

Each champion has its own menu section with:
- Combo configurations
- Harass configurations
- Drawing options
- Champion-specific features

## Advanced Prediction Details

The Advanced Prediction system calculates hit chance based on:
1. **Target movement speed** vs **spell width**
2. **Spell travel time** and **cast delay**
3. **Target status** (immobile, dashing, moving, standing)
4. **Distance factor** (reduced accuracy at long range)
5. **Collision probability** with minions/champions

**Hit Chance Levels:**
- **Immobile**: Target is stunned/rooted/snared
- **Dashing**: Target is dashing (predicts end position)
- **VeryHigh**: >85% accuracy ratio
- **High**: >75% accuracy ratio
- **Medium**: >65% accuracy ratio
- **Low**: >50% accuracy ratio
- **Collision**: Blocked by minions/champions
- **OutOfRange**: Target too far
- **Impossible**: Cannot hit

## Performance

The script is optimized for performance:
- Efficient champion detection
- Minimal memory footprint
- Smart callback management
- Only processes active champion module

## Troubleshooting

### Script Not Loading

**Issue**: Script doesn't start when loaded
**Solution**: 
- Ensure you're playing a supported champion (Jinx or Ezreal)
- Check console for error messages
- Verify SDK is properly installed

### Abilities Not Casting

**Issue**: Skills don't cast automatically
**Solution**:
- Check that abilities are enabled in the champion menu
- Verify Orbwalker is in the correct mode (Combo/Harass)
- Check mana settings aren't too restrictive
- Ensure prediction mode is selected

### Prediction Not Accurate

**Issue**: Skillshots missing frequently
**Solution**:
- Try switching between Standard and Advanced prediction modes
- Check if the target is moving unpredictably
- Adjust hit chance requirements in champion settings
- Consider target movement speed and distance

### Load Notification Not Showing

**Issue**: Don't see the 2-second notification
**Solution**:
- The notification only shows for 2 seconds after loading
- Check console messages for load confirmation
- Reload the script to see it again

## Extending the Script

### Adding New Champions

To add a new champion:

1. Add champion name to `SUPPORTED_CHAMPIONS` table
2. Create a new module following the pattern:
```lua
local NewChampionModule = {}

function NewChampionModule.Initialize()
    -- Initialize spells and menu
end

function NewChampionModule.OnTick(data)
    -- Tick logic
end

function NewChampionModule.OnDraw(data)
    -- Drawing logic
end

function NewChampionModule.Cleanup(data)
    -- Cleanup
end
```

3. Add module initialization in `Initialize()` function
4. Add module calls in `OnTick()` and `OnDraw()` callbacks

## Technical Details

### Files
- **LSAIO.lua**: Main AIO script with champion modules
- **AdvancedPrediction.lua**: Advanced prediction system module

### Dependencies
- LegendsEN SDK
- Standard Lua libraries
- SDK modules: SDKSpell, Menu, Callback, TargetSelector, Orbwalker, etc.

### Memory Management
- Proper cleanup of spell instances on unload
- Efficient module loading
- No memory leaks

## Credits

- **Version**: 2.0.0
- **Built for**: LegendsEN SDK
- **License**: Educational purposes

## Changelog

### Version 2.0.0
- Initial AIO release
- Multi-champion support (Jinx, Ezreal)
- Advanced prediction system
- Dual prediction mode support
- Load notification system
- Modular architecture

## Support

For issues, suggestions, or contributions:
- Check the documentation
- Review the console for error messages
- Ensure SDK is up to date
- Verify champion is supported

## Disclaimer

This script is for educational purposes only. Use at your own risk. Always follow the game's terms of service.
