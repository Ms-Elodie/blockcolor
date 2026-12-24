# Blockcolor

**Version 2.3.0 — City Center**

**World recommendation for 2.3.0:** Create a new world to get the flat start
and automatically generated City Center. Existing worlds remain playable;
their terrain and existing city sites are not converted automatically.

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- New worlds use flat terrain and automatically generate the bounded
  **City Center** after entry, with a temporary loading screen. It has 16 homes
  (cabins, bungalows, and two-storey houses with stairs), a police station,
  hospital, fire station, taxi company, market, cafe, post office, school,
  library, a park, neighborhood roads, and a high mountain wall around its
  180 x 176 block footprint.
- The player starts on a vacant 28 x 28 home plot marked **YOUR HOME** in
  letter blocks, connected to the city by an access road. Public buildings
  have English names made from BlockColor letter blocks.
- Police, hospital, fire, and taxi vehicles are parked beside their buildings
  in blue, white, red, and yellow. Moving cars follow loops on the residential
  neighborhood roads; they do not yet drive every connecting or service road.
- Cities do not extend automatically. A new complete city can be created only
  in a separate, open and unprotected area; existing city sites are preserved.
- Residents with needs-driven routines, visible mood icons, pathfinding,
  furniture activities, occasional mood sounds, and social interactions.
- A city wand for selecting residents and giving them activity or movement
  orders.
- The original Blockcolor character as the default, with preserved male/female
  alternatives and a live preview for appearance customization.
- A softly mixed original ambient music loop, with optional rain, bird, traffic,
  and villager mood sounds; music can be toggled with `/music`.
- Gentle village weather, resident pigs and pandas, and low-volume outdoor
  ambience.
- Resident activity routines use the character model's currently available
  locomotion and work animations. Dedicated sitting, cooking, washing, eating,
  and computer-use poses are not included yet.
- A contextual interaction prompt near chairs and interactive blocks; the
  existing right-click or touch control can activate it.

## City controls

- Use the city wand on a resident to select or interact with them.
- Use it on furniture to ask the selected resident to use that activity.
- Use it on the ground to send the selected resident there.
- Use the wand in the air or run `/city` to open the village menu.
- Run `/skin` or choose Character from the inventory menu to customize your
  character and preview changes before saving.
- Run `/city build yes` in singleplayer or as a server operator to create
  another complete city in open space. A nearby city cannot be extended, and
  generation checks protection and rejects non-natural terrain nodes.
  Natural-material player builds may not be distinguishable from map terrain.
- Moving cars appear automatically in each residential neighborhood;
  `/city cars` adds extra cars to the latest one. Service vehicles remain
  parked by their buildings.
- Use `/city animals` to add animals to an existing village, or
  `/city weather rain|clear` to preview weather ambience.

The original Blockcolor player model (`character.b3d`) is credited to
Quaternius (Human Low Poly), with the B3D conversion/export credited to
Kroukuk; the project license identifies the model as CC0. The male and female
customization alternatives are separate adaptations of the CC0 Modular RPG
Characters pack by System G6 (Qoma), available on
[OpenGameArt](https://opengameart.org/content/modular-rpg-characters). The
original model is normalized to BlockColor's player scale. Its currently
available locomotion and work animations are used by villagers; dedicated
activity poses are not included yet.

**Known character rendering issue:** the exported male and female B3D models
do not include skinning for their hair, outfit, or boots, so these pieces do
not follow the animated body. The source Blender meshes contain vertex
weights, but need armature modifiers before export. The current B3D animation
export also needs its bone transforms checked against Blender before a new
export can be trusted. Character proportions and clothing alignment have not
been visually verified in Luanti; changing the overall scale alone does not
fix the deformation.

The city mod generates a bounded city with multi-storey homes, public services,
shops, a park, streets, and traffic. Residents follow daily routines and use
the character model's available animations. Test the city in Luanti before
relying on its generated layout in a production world.

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
