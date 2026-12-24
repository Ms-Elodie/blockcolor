# Blockcolor

**Version 2.1.2**

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- An initial village with small one-storey cabins, medium bungalows, and
  two-storey homes with stairs, furniture, doors, and gabled roofs.
- Connected village extensions with streets and automatically spawned traffic.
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
  another village. If the requested location is close to an existing one, it
  expands that village with an adjacent neighborhood and a connecting road.
- Cars appear automatically in each neighborhood; `/city cars` adds extra cars.

Residents use the animations available in the bundled character model. Their
sleeping, walking, and generic activity poses are implemented; dedicated seated,
hand-washing, and cooking animation clips are not yet included. Test the city in
Luanti before relying on its generated layout in a production world.

## Install

Install Blockcolor through Luanti's ContentDB or place the game folder in the
engine's `games` directory. The independent desktop/Android fork is maintained
in [BlockColor-Standalone](https://github.com/Ms-Elodie/BlockColor-Standalone);
that distribution removes ContentDB from its own interface.
