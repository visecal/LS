# LegendsEN SDK Scripts Repository

Welcome to the LS (LegendsEN SDK) Scripts Repository! This repository contains automation scripts for League of Legends champions, built using the LegendsEN SDK.

## 📦 Available Components

### 🎯 Advanced Prediction System - **NEW!** ⭐
**File**: `AdvancedPrediction.lua`
**Version**: 2.0

An intelligent, high-performance prediction system for skillshots with comprehensive collision detection:

- **Smart Movement Prediction**: Waypoint-based path analysis for accurate targeting
- **Advanced Collision Detection**: Wind walls, minions, monsters, pets, summoned units
- **High Accuracy**: Multi-factor hit chance calculation with distance-based adjustments
- **Fast Performance**: < 1ms per prediction with optimized algorithms
- **Comprehensive Support**: Linear, circular, cone, and AOE skillshots

**Documentation**:
- 📖 [English Guide](PREDICTION_GUIDE.md)
- 🇻🇳 [Hướng dẫn Tiếng Việt](HUONGDAN_PREDICTION.md)

### LS AIO (All-In-One) Script - **RECOMMENDED** ⭐
**File**: `LSAIO.lua`
**Version**: 2.0.0

The ultimate multi-champion automation script with advanced features:

- **Supported Champions**: Jinx, Ezreal
- **Advanced Prediction System**: Enhanced skillshot accuracy
- **Dual Prediction Modes**: Choose between Standard LS or Advanced
- **Load Notification**: 2-second display showing supported champions
- **Modular Architecture**: Easy to extend with new champions

**Quick Links**:
- 📖 [English Guide](README_LSAIO.md)
- 🇻🇳 [Hướng dẫn Tiếng Việt](HUONGDAN_LSAIO.md)
- ⚡ [Quick Start](QUICKSTART_LSAIO.md)
- 🔧 [Implementation Details](IMPLEMENTATION_SUMMARY_AIO.md)

### Jinx Script (Original)
**File**: `Jinx.lua`
**Version**: 1.0.0

Single-champion script focused on Jinx automation:

- Q weapon switching (minigun/rockets)
- W skillshot with prediction
- E trap placement
- R global ultimate
- Combo, Harass, Lane Clear modes

**Quick Links**:
- 📖 [English Guide](README_JINX.md)
- 🇻🇳 [Hướng dẫn Tiếng Việt](HUONGDAN_JINX.md)
- 📚 [Example Usage](EXAMPLE_JINX.lua)

## 🚀 Quick Start

### Choose Your Script

**New Users?** → Start with **LS AIO** for the best experience
**Jinx Only?** → Use either **LS AIO** or **Jinx Script**
**Want Multiple Champions?** → Use **LS AIO**

### Installation

1. **Install LegendsEN SDK** (if not already installed)
2. **Download the script** you want to use
3. **Copy to SDK folder** (usually in your game directory)
4. **Load in-game** when playing a supported champion

### First Load

When you load **LS AIO**, you'll see:
```
✓ LS AIO Script Loaded!
✓ Champion: [Your Champion]
✓ Supported: Jinx, Ezreal
```

This notification displays for 2 seconds.

## 🎮 Supported Champions

| Champion | LS AIO | Jinx Script |
|----------|---------|-------------|
| Jinx | ✅ | ✅ |
| Ezreal | ✅ | ❌ |

## ⚡ Key Features

### Advanced Prediction System (AdvancedPrediction.lua)

#### 🎯 Intelligent Prediction
- **Waypoint-Based Analysis**: Analyzes target's path waypoints for accurate trajectory prediction
- **Iterative Refinement**: Recalculates prediction with updated travel time for maximum accuracy
- **Dash & CC Detection**: Special handling for dashing and immobilized targets
- **Movement Patterns**: Recognizes and adapts to target movement behavior

#### 🛡️ Comprehensive Collision Detection
- **Wind Walls**: Yasuo W, Braum E detection (~300 unit width)
- **Minions**: Lane minions and jungle monsters (Dragon, Baron, camps)
- **Summoned Units**: Annie's Tibbers, Yorick's ghouls, Heimerdinger's turrets
- **Pets**: Filters significant pets while ignoring wards and traps
- **Heroes**: Detects champion collision for skills that stop on first hit

#### 📊 Multi-Factor Hit Chance
- Movement speed and spell width analysis
- Distance-based accuracy adjustments (reduced for long-range)
- Total delay calculation (cast time + travel time)
- Bounding radius modifiers for precise hitbox calculation

#### ⚡ High Performance
- < 1ms processing time per prediction
- Optimized collision check order (wind walls → critical blockers)
- Early exit conditions
- Minimal redundant calculations

#### 📚 Comprehensive API
- `GetPrediction()` - Linear skillshots
- `GetAOEPrediction()` - Multi-target AOE positioning
- `GetCircularPrediction()` - Circular skillshots
- `GetConePrediction()` - Cone-shaped skillshots
- `WillBeInRange()` - Range checking with delay

### LS AIO Script

#### Advanced Prediction System
- Enhanced target path prediction
- Multi-point trajectory analysis
- Improved collision detection
- Movement pattern recognition
- Accuracy-based hit chance calculation

#### Dual Prediction Modes
1. **Standard LS**: Built-in SDK prediction (fast, reliable)
2. **Advanced**: New enhanced system (more accurate)

#### Champion Modules

**Jinx Module**:
- Auto Q switching between minigun and rockets
- W skillshot with both prediction modes
- E trap placement on enemy path
- R ultimate for long-range kills
- Combo, Harass, Lane Clear support

**Ezreal Module**:
- Q Mystic Shot with both prediction modes
- W Essence Flux for burst damage
- E Arcane Shift (optional aggressive use)
- R Trueshot Barrage
- Combo and Harass support

### Jinx Script (Original)

- Focused on Jinx only
- Proven stability
- Comprehensive Jinx automation
- All abilities covered
- Multiple game modes

## 📊 Comparison

| Feature | LS AIO | Jinx Script |
|---------|---------|-------------|
| Champions | Multiple | Jinx only |
| Prediction Modes | 2 (Standard + Advanced) | 1 (Standard) |
| Load Notification | ✅ 2 seconds | ✅ Console only |
| Modular Design | ✅ | ❌ |
| Future Updates | Easy to add champions | Jinx specific |
| File Size | ~25KB | ~16KB |

## 🛠️ Configuration

Both scripts offer extensive configuration through in-game menus:

- **Combo Settings**: Which abilities to use, ranges, conditions
- **Harass Settings**: Poke configuration, mana management
- **Lane Clear Settings**: Farm automation (where applicable)
- **Drawing Settings**: Visual indicators, colors
- **Misc Settings**: Additional features, auto-functions

## 📚 Documentation

### LS AIO Documentation
- [README_LSAIO.md](README_LSAIO.md) - Complete English guide
- [HUONGDAN_LSAIO.md](HUONGDAN_LSAIO.md) - Hướng dẫn đầy đủ tiếng Việt
- [QUICKSTART_LSAIO.md](QUICKSTART_LSAIO.md) - Quick start guide
- [IMPLEMENTATION_SUMMARY_AIO.md](IMPLEMENTATION_SUMMARY_AIO.md) - Technical details

### Jinx Script Documentation
- [README_JINX.md](README_JINX.md) - Complete English guide
- [HUONGDAN_JINX.md](HUONGDAN_JINX.md) - Hướng dẫn đầy đủ tiếng Việt
- [EXAMPLE_JINX.lua](EXAMPLE_JINX.lua) - Code examples
- [IMPLEMENTATION_SUMMARY.md](IMPLEMENTATION_SUMMARY.md) - Technical details

## 🔧 Advanced Users

### Extending LS AIO

Want to add more champions? The modular architecture makes it easy:

```lua
-- Add to SUPPORTED_CHAMPIONS
local SUPPORTED_CHAMPIONS = {
    "Jinx",
    "Ezreal",
    "YourChampion"  -- Add here
}

-- Create module
local YourChampionModule = {}
function YourChampionModule.Initialize() ... end
function YourChampionModule.OnTick(data) ... end
function YourChampionModule.OnDraw(data) ... end
function YourChampionModule.Cleanup(data) ... end
```

See [IMPLEMENTATION_SUMMARY_AIO.md](IMPLEMENTATION_SUMMARY_AIO.md) for details.

## 🐛 Troubleshooting

### Script Not Loading
- Ensure you're playing a supported champion
- Check SDK is properly installed
- Verify file is in correct folder
- Check console for error messages

### Abilities Not Casting
- Verify abilities are enabled in menu
- Check mana thresholds
- Ensure Orbwalker is in correct mode
- Try adjusting hit chance settings

### Low FPS
- Disable drawing features
- Use Standard prediction mode
- Close other background programs

See documentation for more troubleshooting tips.

## 🎯 Performance

Both scripts are optimized for performance:
- Efficient callback management
- Smart memory usage
- Minimal processing overhead
- No memory leaks

**FPS Impact**: Negligible on modern systems

## 📝 Version History

### LS AIO v2.0.0 (Latest)
- Multi-champion support (Jinx, Ezreal)
- Advanced prediction system
- Dual prediction modes
- Load notification system
- Modular architecture

### Jinx Script v1.0.0
- Initial Jinx automation
- Complete ability coverage
- Multiple game modes
- Drawing features

## ⚠️ Disclaimer

**Important**: These scripts are for educational purposes only.

- Use at your own risk
- Follow the game's terms of service
- We are not responsible for any consequences
- Scripts may need updates after game patches

## 🤝 Contributing

Want to contribute?
- Report bugs
- Suggest features
- Submit champion requests
- Share improvements

## 📞 Support

Need help?
1. Check the documentation
2. Review console messages
3. Verify SDK version
4. Read troubleshooting section

## 📜 License

Educational use only. See individual script files for details.

## 🌟 Credits

- Built for LegendsEN SDK
- Community feedback and testing
- League of Legends by Riot Games

---

**Choose your script and dominate the rift! 🎮**

For detailed usage instructions, see the respective documentation files linked above.
