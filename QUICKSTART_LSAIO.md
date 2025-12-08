# LS AIO Quick Start Guide

## Quick Installation (5 Minutes)

### Step 1: Download Files
You need these 2 files:
1. `LSAIO.lua` - Main script
2. `AdvancedPrediction.lua` - Prediction module (optional, already included in LSAIO.lua)

### Step 2: Install
1. Copy `LSAIO.lua` to your LegendsEN SDK scripts folder
2. That's it! (AdvancedPrediction.lua is optional as it's already inlined)

### Step 3: Load in Game
1. Start League of Legends
2. Pick **Jinx** or **Ezreal**
3. Load the script in SDK
4. You'll see a notification for 2 seconds showing supported champions

## First Time Setup

### Menu Configuration

When you load the script, open the menu and configure:

#### 1. Prediction Settings (Global)
```
LS AIO v2.0.0
└── Prediction Settings
    └── Prediction Mode: Choose one
        • Standard LS (recommended for beginners)
        • Advanced (for better accuracy)
```

#### 2. Champion Settings

**For Jinx:**
```
Jinx Settings
├── Combo
│   ├── Use Q: ✓ (auto weapon switching)
│   ├── Min Range for Rocket: 550
│   ├── Use W: ✓ (skillshot)
│   ├── Use E: ✓ (traps)
│   └── Use R: ✓ (ultimate)
├── Harass
│   ├── Use W: ✓
│   └── Min Mana %: 40%
└── Drawing
    ├── Draw W Range: ✓
    └── Draw E Range: ✓
```

**For Ezreal:**
```
Ezreal Settings
├── Combo
│   ├── Use Q: ✓ (mystic shot)
│   ├── Use W: ✓ (essence flux)
│   └── Use E: ✗ (aggressive dash, off by default)
├── Harass
│   ├── Use Q: ✓
│   ├── Use W: ✓
│   └── Min Mana %: 40%
└── Drawing
    ├── Draw Q Range: ✓
    └── Draw W Range: ✓
```

## How to Use

### Combo Mode
**Key**: Usually Space or your configured combo key

**What it does:**
- Jinx: Auto Q switching, W poke, E traps, R for kills
- Ezreal: Q spam, W burst, optional E engage

**When to use:**
- All-in fights
- Securing kills
- Team fights

### Harass Mode
**Key**: Usually C or your configured harass key

**What it does:**
- Jinx: W poke with mana management
- Ezreal: Q + W poke with mana management

**When to use:**
- Laning phase
- Safe poking
- Wearing down opponents

## Understanding Prediction Modes

### Standard LS Mode
- **Speed**: ⚡⚡⚡ Very Fast
- **Accuracy**: ⭐⭐⭐ Good
- **Best for**: Beginners, stable performance
- **Use when**: You want reliable, tested prediction

### Advanced Mode
- **Speed**: ⚡⚡ Fast
- **Accuracy**: ⭐⭐⭐⭐ Excellent
- **Best for**: Advanced users, maximum accuracy
- **Use when**: You want the best hit rate possible

**Recommendation**: Start with Standard, switch to Advanced after getting comfortable.

## Visual Indicators

### On Screen
- **Green circles**: W range (Jinx) / Q range (Ezreal)
- **Red circles**: E range (Jinx)
- **Yellow circles**: W range (Ezreal)
- **Load notification**: Center screen, 2 seconds

### Console Messages
```
[LS AIO] Supported Champions:
• Jinx
• Ezreal

[LS AIO] Loaded successfully! Version 2.0.0
[LS AIO] Champion: Jinx
[LS AIO] Prediction mode: Check menu to select Standard or Advanced
```

## Common Questions

### Q: Which champion should I try first?
**A**: Start with Jinx - she's easier to use and the script handles Q switching automatically.

### Q: What prediction mode should I use?
**A**: Use Standard LS first. After you're comfortable, try Advanced for better accuracy.

### Q: Why aren't my skills casting?
**A**: Check:
1. Skills are enabled in menu
2. Mana % threshold isn't too high
3. You're in the right mode (Combo/Harass)
4. Target is in range

### Q: The script isn't loading!
**A**: Make sure:
1. You're playing Jinx or Ezreal
2. File is in the correct SDK folder
3. SDK is updated

### Q: How do I see the notification again?
**A**: Reload the script - it shows for 2 seconds on load.

## Hotkeys Reference

| Mode | Default Key | Description |
|------|-------------|-------------|
| Combo | Space | Full combo, aggressive |
| Harass | C | Poke mode, conservative |
| Lane Clear | V | Farm mode (Jinx) |
| Last Hit | X | CS mode |

*Note: Keys may vary based on your Orbwalker configuration*

## Tips & Tricks

### For Jinx:
1. **Q Switching**: Script auto-switches based on range
2. **W Poke**: Enable in harass for safe lane pressure
3. **E Placement**: Use in combo for CC'd targets
4. **R Killsteal**: Script can auto-snipe low HP enemies

### For Ezreal:
1. **Q Spam**: Primary damage in combo and harass
2. **W Burst**: Combo with other abilities for burst
3. **E Safety**: Keep "Use E" off unless you want aggressive plays
4. **Q Farm**: Can help with CS at range

### General:
1. **Mana Management**: Adjust mana % based on game state
2. **Drawing**: Turn off if FPS drops
3. **Prediction**: Test both modes to find preference
4. **Menu**: Customize per your playstyle

## Performance Tips

### If you experience lag:
1. Turn off drawing features
2. Use Standard prediction (faster)
3. Close other background programs
4. Check SDK settings

### For best accuracy:
1. Use Advanced prediction
2. Enable all drawing to see ranges
3. Adjust hit chance thresholds
4. Practice with both modes

## Supported Features by Champion

| Feature | Jinx | Ezreal |
|---------|------|--------|
| Combo Mode | ✅ | ✅ |
| Harass Mode | ✅ | ✅ |
| Lane Clear | ✅ | ❌ |
| Auto Q | ✅ | ✅ |
| Auto W | ✅ | ✅ |
| Auto E | ✅ | ✅ |
| Auto R | ✅ | ✅ |
| Mana Management | ✅ | ✅ |
| Drawing | ✅ | ✅ |
| Both Predictions | ✅ | ✅ |

## Next Steps

After getting comfortable with basic usage:

1. **Experiment with Prediction Modes**
   - Try Standard for a few games
   - Switch to Advanced and compare
   - Choose your preference

2. **Customize Settings**
   - Adjust mana thresholds
   - Configure ability usage
   - Set range preferences

3. **Try Both Champions**
   - Master Jinx first
   - Move to Ezreal for variety
   - Compare playstyles

4. **Read Full Documentation**
   - `README_LSAIO.md` (English)
   - `HUONGDAN_LSAIO.md` (Vietnamese)
   - `IMPLEMENTATION_SUMMARY_AIO.md` (Technical)

## Getting Help

If you have issues:

1. **Check Console** - Look for error messages
2. **Verify Settings** - Review menu configuration
3. **Test Components** - Try disabling features one by one
4. **Read Docs** - Check full documentation
5. **SDK Version** - Ensure SDK is updated

## Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Script won't load | Check champion is Jinx/Ezreal |
| Skills don't cast | Check mana %, enable in menu |
| Low FPS | Turn off drawing features |
| Missing targets | Try Advanced prediction |
| Too aggressive | Adjust mana thresholds |

## Safety Reminder

- This script is for **educational purposes**
- Use at your own risk
- Follow game's terms of service
- Don't rely 100% on automation
- Learn and improve your own skills

## Version Info

- **Version**: 2.0.0
- **Last Updated**: December 2024
- **Supported SDK**: LegendsEN SDK
- **Champions**: Jinx, Ezreal

---

**Ready to play? Load LSAIO.lua and dominate the rift! 🎮**
