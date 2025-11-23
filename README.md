# Disable Keystrokes on Breakpoint Plugin

## Problem

When you reach a breakpoint during runtime in Godot, the editor window gets focused and any keystrokes you press (like WASD from your game) are recorded into the editor, causing unwanted text input.

This is a known issue in the Godot repository around "main editor window steals focus when using debugging keyboard shortcuts." When you step through or continue from a breakpoint, Godot forces the main editor window to focus, which captures keyboard input intended for your game.

## Solution

This plugin automatically disables keyboard input in the editor for 2 seconds after a breakpoint is hit, preventing accidental keystrokes from being recorded.

## Installation

1. Copy the `disable_keystrokes_on_breakpoint` folder into your Godot project's `addons/` directory (create it if it doesn't exist).

2. In Godot, go to **Project → Project Settings → Plugins**.

3. Find "Disable Keystrokes on Breakpoint" in the list and enable it by checking the checkbox.

## How It Works

- The plugin uses `EditorDebuggerPlugin` to detect when a breakpoint is hit.
- When a breakpoint is detected, it creates an invisible control that grabs focus and intercepts all keyboard input.
- After 2 seconds, the control releases focus and normal editor input resumes.
- You'll see console messages indicating when input blocking starts and stops.

## Files

- `plugin.cfg` - Plugin configuration
- `plugin.gd` - Main plugin script
- `debugger_plugin.gd` - Handles breakpoint detection
- `input_blocker.gd` - Control node that intercepts keyboard input
