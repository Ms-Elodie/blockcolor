# Blockcolor

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- A four-house village generated the first time a world is opened.
- Two-storey homes with furniture, stairs, doors, roofs, gardens, and a public
  space.
- Residents with day/night routines, pathfinding, furniture activities, and
  simple social interactions.
- A city wand for selecting residents and giving them activity or movement
  orders.

## City controls

- Use the city wand on a resident to select or interact with them.
- Use it on furniture to ask the selected resident to use that activity.
- Use it on the ground to send the selected resident there.
- Use the wand in the air or run `/city` to open the village menu.
- Run `/city build yes` in singleplayer or as a server operator to create
  another village. Choose a sufficiently distant area to avoid overlap.
- Run `/city cars` to add cars when the optional `driftcar` mod is enabled.

Residents use the animations available in the bundled character model. Their
sleeping, walking, and generic activity poses are implemented; dedicated seated,
hand-washing, and cooking animation clips are not yet included. Test the city in
Luanti before relying on its generated layout in a production world.

## Install

Install Blockcolor through Luanti's ContentDB or place the game folder in the
engine's `games` directory. The independent desktop/Android fork is maintained
in [BlockColor-Standalone](https://github.com/Ms-Elodie/BlockColor-Standalone);
that distribution removes ContentDB from its own interface.
