# Jinx AutoPlay Script

A comprehensive automation script for Jinx champion in League of Legends, built using the LegendsEN SDK.

## Features

### Abilities
- **Q (Switcheroo!)**: Automatic weapon switching between Pow-Pow (Minigun) and Fishbones (Rocket Launcher)
  - Switches to rockets for extended range when enemies are far
  - Switches to minigun for maximum attack speed when enemies are close
  - Intelligent range management for optimal DPS

- **W (Zap!)**: Skillshot with prediction
  - Line skillshot with collision detection
  - Prediction-based targeting for high accuracy
  - Configurable hitchance settings

- **E (Flame Chompers!)**: Trap placement
  - Smart trap placement on enemy path
  - Option to use only on CC'd targets
  - Anti-gapcloser functionality

- **R (Super Mega Death Rocket!)**: Global ultimate
  - Automatic killsteal with R
  - Range limitations (min/max)
  - Killable-only mode for safety

### Game Modes

#### Combo Mode
Activates when Orbwalker is in Combo mode. Uses all abilities aggressively to eliminate targets:
- Automatic R usage for kills at range
- W for poke and slow
- E for trap/CC
- Q for optimal damage output

#### Harass Mode
Activates when Orbwalker is in Harass mode. Pokes enemies while conserving mana:
- W for safe poke
- Q for extended range harass
- Mana management settings

#### Lane Clear Mode
Activates when Orbwalker is in LaneClear mode:
- Q rocket form for AoE waveclear
- Configurable minimum minion count
- Mana management

### Drawing Features
- W range indicator
- E range indicator
- R range indicator (optional, usually too large)
- Damage indicators on enemy health bars
- Customizable colors for each indicator

## Installation

1. Make sure you have the LegendsEN SDK installed
2. Copy `Jinx.lua` to your SDK scripts folder
3. Load the script in-game

## Configuration

### Combo Settings
- **Use Q (Switcheroo!)**: Enable/disable Q in combo
- **Min Range for Rocket**: Minimum distance to switch to rockets (default: 550)
- **Use W (Zap!)**: Enable/disable W in combo
- **W Hitchance**: Minimum hitchance for W (Low/Medium/High/VeryHigh)
- **Use E (Chompers)**: Enable/disable E in combo
- **E only on CC**: Only use E when target is crowd controlled
- **Use R (Ultimate)**: Enable/disable R in combo
- **R Min Range**: Minimum range for R usage (default: 1000)
- **R Max Range**: Maximum range for R usage (default: 4000)
- **R Only if Killable**: Only use R if target is killable

### Harass Settings
- **Use W (Zap!)**: Enable/disable W in harass
- **Min Mana % for W**: Minimum mana percentage for W (default: 40%)
- **Use Q for Range**: Use Q rockets for extended range harass
- **Min Mana % for Q**: Minimum mana percentage for Q (default: 30%)

### Lane Clear Settings
- **Use Q Rockets**: Use Q rockets for waveclear
- **Min Mana % for Q**: Minimum mana percentage for Q rockets (default: 40%)
- **Min Minions for Q**: Minimum minions needed to switch to rockets (default: 3)

### Drawing Settings
- **Draw W Range**: Show W range circle
- **W Color**: Color for W range indicator
- **Draw E Range**: Show E range circle
- **E Color**: Color for E range indicator
- **Draw R Range**: Show R range circle (optional)
- **R Color**: Color for R range indicator
- **Draw Damage on Healthbar**: Show combo damage on enemy health bars

### Misc Settings
- **Auto Q Switch**: Automatically switch Q based on situation
- **E on Enemy Dash**: Automatically use E when enemies dash close
- **R Killsteal**: Automatically use R to killsteal across the map

## Ability Information

### Jinx Abilities (Patch Reference)
- **Q - Switcheroo!**
  - Switches weapons with 0.9s cooldown
  - Rockets: +100/125/150/175/200 range, costs 20 mana per attack
  - Minigun: +15/27.5/40/52.5/65% attack speed

- **W - Zap!**
  - Range: 1500
  - Width: 120
  - Speed: 3300
  - Delay: 0.6s
  - Cooldown: 8/7/6/5/4s
  - Damage: 10/60/110/160/210 (+140% AD)
  - Slow: 40/50/60/70/80%

- **E - Flame Chompers!**
  - Range: 925
  - Cooldown: 24/20.5/17/13.5/10s
  - Arm Time: 0.75s
  - Root Duration: 1.5s

- **R - Super Mega Death Rocket!**
  - Range: Global
  - Width: 140
  - Speed: 1700 (accelerates)
  - Cooldown: 100/85/70s
  - Damage: Based on distance and target missing HP

## Tips & Tricks

1. **Mana Management**: Adjust mana settings based on your playstyle. Lower values allow more aggressive play but risk running out of mana.

2. **Q Switching**: The script automatically manages Q switching, but you can adjust the min range for rockets based on your preference.

3. **E Placement**: Enable "E only on CC" in teamfights to ensure traps hit. Disable for regular play to zone enemies.

4. **R Range**: Adjust R min/max range to avoid wasting ultimate on targets too close or too far away.

5. **Killsteal**: Enable R killsteal to secure kills across the map, but be mindful of cooldown management.

6. **Combo Damage**: Use the damage indicator to know when you can all-in an enemy.

## Troubleshooting

### Script Not Loading
- Ensure you're playing Jinx
- Check that the SDK is properly installed
- Verify the script is in the correct folder

### Abilities Not Casting
- Check that abilities are enabled in menu
- Verify mana settings aren't too high
- Ensure Orbwalker is in the correct mode

### Range Indicators Not Showing
- Check drawing settings are enabled
- Adjust colors if indicators are hard to see

## Credits

- Script Version: 1.0.0
- Built for LegendsEN SDK
- Reference: https://docs.legendsen.se/developers/getting-started

## Disclaimer

This script is for educational purposes. Use at your own risk. Always follow the game's terms of service.
