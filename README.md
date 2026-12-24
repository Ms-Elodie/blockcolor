# Blockcolor

**Version 2.3.0 — City Center**

**World generation:** Create a new world for the medium-sized island layout:
an urban center, natural wilderness, small rural home clusters, beaches, and
ocean. Existing worlds remain playable; their terrain and existing city sites
are not converted automatically.

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- New worlds generate a roughly 600-node-wide island, with a beach and ocean
  around its edge. Distant terrain fades into fog rather than ending at a
  visible wall.
- The first player automatically gets the bounded **City Center** with a
  temporary loading screen. Generation only accepts air and BlockColor mapgen
  nodes; it does not build over standard Minetest terrain or other nodes.
  The 180 x 176 block center has 16 homes (cabins, bungalows, and two-storey
  houses with stairs), a police station, hospital, fire station, taxi company,
  market, cafe, post office, school, library, a park, and neighborhood roads.
- Beyond the city are natural wilderness and three small rural home groups
  containing one, two, and three cabins.
- The player starts on a vacant 28 x 28 home plot marked **YOUR HOME** in
  letter blocks, connected to the city by an access road. Public buildings
  have English names made from BlockColor letter blocks.
- Police, hospital, fire, and taxi vehicles are parked beside their buildings
  in blue, white, red, and yellow. Moving cars follow loops on the residential
  neighborhood roads; they do not yet drive every connecting or service road.
- The city has a fixed footprint and cannot be extended or duplicated, but
  players can freely customize and build within it.
- Residents with needs-driven routines, visible mood icons, pathfinding,
  furniture activities, occasional mood sounds, and social interactions.
- A city wand for selecting residents and giving them activity or movement
  orders.
- Appearance customization for the original BlockColor character, with live
  preview and color options.
- The ambient music loop and neighborhood traffic are active by default.
  `/music` toggles the music; rain, birds, and villager mood sounds accompany
  their in-game events.
- Gentle village weather and low-volume outdoor ambience. The city also gets a
  pig and a panda when the animal mod is enabled.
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
- Use the First person / Third person button on the inventory menu to switch
  camera views.
- Moving cars appear automatically in each residential neighborhood;
  `/city cars` adds extra cars to the latest one. Service vehicles remain
  parked by their buildings.
- Use `/city animals` to add animals to an existing village, or
  `/city weather rain|clear` to preview weather ambience.

The original Blockcolor player model (`character.b3d`) is credited to
Quaternius (Human Low Poly), with the B3D conversion/export credited to
Kroukuk; the project license identifies the model as CC0. The original model
is normalized to BlockColor's player scale and is the player model used by
character customization. Its currently available locomotion and work
animations are used by villagers; dedicated activity poses are not included
yet.

The city mod generates a bounded city with multi-storey homes, public services,
shops, a park, streets, and traffic. Residents follow daily routines and use
the character model's available animations. Test the city in Luanti before
relying on its generated layout in a production world.

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
