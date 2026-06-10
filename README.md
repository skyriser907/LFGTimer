# LFGTimer

LFGTimer is a lightweight World of Warcraft addon that automatically adds a timer to the Premade Groups (LFG) frame. The timer instantly starts tracking how long your group has been listed in the Group Finder the moment you list it.

## Features

- **Automatic Start/Stop:** Detects when your group successfully lists on the Premade Groups finder and starts counting from `00:00`.
- **Dynamic Anchoring:** Anchors flawlessly to the top right of the Premade Groups UI window.
- **Customization Options:** Easily change the timer's font and color through the standard AddOns options panel.
- **Reload Safe:** Safe to `/reload` while your group is active; the addon will detect your existing listing and continue tracking time.

## Installation

1. Download the code or clone this repository.
2. Place the `LFGTimer` directory inside your World of Warcraft AddOns folder (e.g., `_retail_\Interface\AddOns\LFGTimer`).
3. Ensure the addon is enabled on the character selection screen.

## Configuration

You can configure LFGTimer in two ways:
1. In-game, open the chat box and type `/lfgtimer` to jump straight to the options.
2. Open the Game Menu (`Esc`) -> **Options** -> **AddOns** tab -> **LFGTimer**.

From there, you can use the dropdown to select a different font or use the color picker to customize the text color!

## Compatibility

Designed for modern World of Warcraft (Dragonflight 10.2.7 and The War Within).
