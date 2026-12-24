# Blockcolor

**Version 2.2.0 — Living Village**

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- An initial village with small one-storey cabins, medium bungalows, and
  two-storey homes with stairs, furniture, doors, and gabled roofs.
- Connected village extensions with streets and automatically spawned traffic.
- Residents with needs-driven routines, visible moods, pathfinding, furniture
  activities, and relationship-aware social interactions.
- A city wand for selecting residents and giving them activity or movement
  orders.
- Male and female player characters with a live customization preview for skin,
  outfit, pants, and hair colors.
- Resident characters with dedicated sitting, sleeping, cooking, hand-washing,
  eating, and computer-use animations.
- A contextual interaction prompt near chairs and interactive blocks; the
  existing right-click or touch control can activate it, and chairs play a
  sitting animation.

## City controls

- Use the city wand on a resident to select or interact with them.
- Use it on furniture to ask the selected resident to use that activity.
- Use it on the ground to send the selected resident there.
- Use the wand in the air or run `/city` to open the village menu.
- Run `/skin` or choose Character from the inventory menu to customize your
  character and preview changes before saving.
- Run `/city build yes` in singleplayer or as a server operator to create
  another village. If the requested location is close to an existing one, it
  expands that village with an adjacent neighborhood and a connecting road.
- Cars appear automatically in each neighborhood; `/city cars` adds extra cars.

The male and female base characters are adapted from the CC0 Modular RPG
Characters pack by System G6 (Qoma), available on
[OpenGameArt](https://opengameart.org/content/modular-rpg-characters). The
custom activity animations use the same compatible character rigs.

**Known character rendering issue:** the exported male and female B3D models
do not include skinning for their hair, outfit, or boots, so these pieces do
not follow the animated body. The source Blender meshes contain vertex
weights, but need armature modifiers before export. The current B3D animation
export also needs its bone transforms checked against Blender before a new
export can be trusted. Character proportions and clothing alignment have not
been visually verified in Luanti; changing the overall scale alone does not
fix the deformation.

The city mod generates connected neighborhoods, multi-storey homes, streets,
and traffic. Residents follow daily routines and use task-specific animations
for sleeping, sitting, cooking, washing, eating, and using a computer. Test the
city in Luanti before relying on its generated layout in a production world.

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
