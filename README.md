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
- Use `/spawn` to return to this starting plot. If movement remains blocked
  for several seconds, the player is returned there automatically.
- Police, hospital, fire, and taxi vehicles are parked beside their buildings
  in blue, white, red, and yellow. Moving cars follow loops on the residential
  neighborhood roads; they do not yet drive every connecting or service road.
- The initial City Center has a fixed footprint. Players can freely
  customize and build within it.
- A village starts with 16 residents, one per home; the host can adjust the
  population up to 48 in the game settings. Residents have needs-driven routines,
  small mood and activity symbols, pathfinding, furniture activities, occasional
  mood sounds, and social interactions. Only Mayor Elodie keeps a visible name.
- A city wand for selecting residents and giving them activity or movement
  orders.
- Residents physically collide and steer around each other. If one remains
  blocked for several seconds, it automatically tries to move to a nearby clear
  space before abandoning its current activity.
- Talk to Elodie with `/Elodie <message>` or `/elodie <message>`. Her local
  dialogue library responds to common greetings, requests, feelings, and town
  topics; `/Elodie` alone lists examples. She can follow or stop following the
  player and reacts to virtual hugs and comfort requests.
- Appearance customization for the original BlockColor character, with live
  preview and color options. Players use the original rig's idle, walking,
  running, and jump clips in game.
- The ambient music loop and neighborhood traffic are active by default.
  `/music` toggles the music; its volume can be changed in Settings without
  restarting the current track. Music and city ambience have separate volume
  controls; rain, birds, and villager mood sounds accompany their in-game events.
- Gentle village weather and low-volume outdoor ambience. The city also gets a
  pig and a panda when the animal mod is enabled.
- Resident activity routines use dedicated sitting, cooking, washing, eating,
  and computer-use animations, alongside the existing locomotion and work
  animations. The original `character.b3d` remains unchanged as a fallback.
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
is preserved as the fallback. `character_animated.b3d` adds dedicated sitting,
cooking, washing, eating, and computer-use poses while keeping the original
mesh proportions and skeleton. Players, the character preview, and villagers
use the animated variant. Rebuild it with Blender 4.x and the
`io_scene_b3d` import/export add-on; `build_character.py` writes a separate
file and checks mesh geometry, skin weights, proportions, and bone hierarchy
before replacing that variant.

The city mod generates a bounded city with multi-storey homes, public services,
shops, a park, streets, and traffic. Residents follow daily routines and use
the character model's available animations. Test the city in Luanti before
relying on its generated layout in a production world.

## City development status

### Fait

- Dialogue et menu des habitants, chaînes en français, style de formspec
  partagé et sons et icônes d'humeur implémentés. La musique de fond sous
  licence est déjà intégrée.
- Centre-ville fixe de 180 × 176 blocs : 16 maisons, 10 bâtiments publics,
  parc, routes et ceinture de montagnes.
- Génération du village à la connexion avec écran noir de chargement.
- Tests vérifiant le dégagement des portes, la couverture et l'espace intérieur
  des toits, et l'accès aux escaliers des maisons standard.
- Le plancher de l'étage est retiré de la cage d'escalier des maisons standard.
- La correction de l'animation de sommeil a été testée localement dans une
  branche source distincte.
- Le correctif des messages d'erreur d'ambiance est publié dans la
  [PR source #42](https://github.com/Ms-Elodie/blockcolor/pull/42), ouverte en
  brouillon.

### En cours

- La [PR #41](https://github.com/Ms-Elodie/blockcolor/pull/41) pour la
  correction de l'animation de sommeil est ouverte en brouillon.
- Le terrain plat de départ est en cours de traitement dans une branche source
  distincte.
- La création manuelle de villages supplémentaires sur le modèle du village
  initial, dans d'autres zones du monde, est en cours de développement
  dans la [PR #39](https://github.com/Ms-Elodie/blockcolor/pull/39).
- L'intégration standalone est bloquée par la vérification des métadonnées PNG.
  Le miroir du correctif d'ambiance reste local et n'a pas été poussé.

### À réaliser

- Vérifier en jeu le retour à l'apparence d'origine du personnage et valider
  la ville dans Luanti. La reprise du trafic reste bloquée.
- Valider et synchroniser le miroir standalone, puis fusionner les corrections
  après réussite des vérifications distantes requises.

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
