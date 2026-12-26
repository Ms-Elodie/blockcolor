# Blockcolor

**Version 2.3.0 — City Center**

**World generation:** New worlds use flat mapgen and automatically receive a
city in the standard layout. To opt into the island layout, enable
`blockcolor_city_island_world = true` in that world's `world.mt` before its
first start; a global `minetest.conf` value does not opt in other worlds.
Island terrain is never applied retroactively. An older world without saved
city data and without the island opt-in may still receive the standard city on
first join if a clear, unprotected plot is available. City generation can
reshape its reserved plot; saved city layouts keep their stored mode.

Blockcolor is a creative sandbox game for the Luanti voxel engine (formerly
Minetest). Its visual style is built around a bold palette of eight colors,
encouraging players to create with shapes, contrast, and architecture.

## Features

- Creative building with Blockcolor's eight-color palette and integrated mods.
- Opt-in island worlds generate a roughly 600-node-wide island, with a beach
  and ocean around its edge. The starting city sits on a flat central plateau
  that slopes into the island's natural shoreline. Distant terrain fades into
  fog rather than ending at a visible wall.
- The first player automatically gets the bounded **City Center** with a
  temporary loading screen. Generation only accepts air and BlockColor mapgen
  nodes; it does not build over standard Minetest terrain or other nodes.
  The 180 x 176 block center has 16 homes (cabins, bungalows, and two-storey
  houses with stairs), a city hall, police station, hospital, fire station,
  taxi company, market, cafe, post office, school, library, a park, and
  neighborhood roads.
- Beyond the city are natural wilderness and three small rural home groups
  containing one, two, and three cabins.
- The player starts on a vacant 28 x 28 home plot marked **YOUR HOME** in
  letter blocks, connected to the city by an access road. Public buildings
  have English names made from BlockColor letter blocks.
- Use `/spawn` to return to this starting plot.
- Police, hospital, fire, and taxi vehicles are parked beside their buildings
  in blue, white, red, and yellow. Moving cars follow loops on the residential
  neighborhood roads; they do not yet drive every connecting or service road.
- The city has a fixed footprint, but players can freely customize and build
  within it. In singleplayer, or in multiplayer with the `server` privilege,
  `/city create` builds another complete city plot centered on the caller's
  current position. It is rejected if it overlaps a city or rural home, or if the area
  is protected or contains non-natural nodes. Additional cities do not add
  rural homes or landscape outside their plot, and do not move the caller.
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
  dogs and cats when the animal mod is enabled, and birds fly over by day.
- Resident activity routines use dedicated sitting, cooking, washing, eating,
  and computer-use animations, alongside the existing locomotion and work
  animations. The original `character.b3d` remains unchanged as a fallback.
- A contextual interaction prompt near chairs and interactive blocks; the
  existing right-click or touch control can activate it.

## The phone menu

When a player joins a game, the BlockColor banner appears on a black screen for
a few seconds, like a phone starting up (`Esc` skips it).

The inventory menu (key `I` by default) is shown as a smartphone. Its home screen
opens the character editor, the vehicle and block collections, the letters and
numbers pages, the settings, the village screen and the games. The bar at the
bottom of the screen returns to the home screen. The character editor is a page
of the phone too, with **Save** and **Back** buttons; Back undoes the changes.
The **Wallpaper** app changes the background of the phone: eight are provided,
and each player's choice is saved.

On a touch device held in landscape (Android phones and tablets), the menu takes
the whole screen, like the system of a real phone, with layouts and wallpapers
made for it. To try it on a computer, use the **Full screen landscape** button at
the bottom of the Wallpaper app. A smaller game window (or a higher
`gui_scaling` setting) fills more of the screen; the `touch_controls = true`
client setting imitates a touch device.

The **Palette** app replaces the eight-slot hotbar, which only shows the item in
hand. Pick a shape (block, carpet, glass, light, fence, flower or brush), then
one of the eight colours: the item goes in your hand and the phone closes.
Choosing a collection (chairs, letters, vehicles, …) shows its items in the
Palette too. The last three choices stay under **Recent**, the city wand has its
own button and **Back to menu** returns to the home screen.

- **Brush**: use it on a block, carpet, pane, light, fence, flower, letter, chair
  or bed to repaint it in the brush colour without breaking it.
- **Undo** (in the Palette) takes back your last placed, broken or painted blocks,
  up to 20. The text of a broken sign is not restored.

The top of the screen shows the game time (by half hour) and the weather. Tapping
the time switches between day and night; in multiplayer this needs the `server`
privilege.

The **GPS** app takes you to your plot or to the city, and saves up to four places
of your own. In multiplayer, travelling to a saved place needs the `teleport`
privilege.

In the **Messages** app, Mayor Elodie sends little building challenges, such as
placing ten pink blocks. **Take what I need** puts the right item in your hand.
Each finished challenge unlocks a trophy named after it, announced like a console
achievement: a round badge pops up at the bottom of the screen with a chime, then
unfolds into a banner. **My trophies** lists the ones won. The awards for placing
coloured blocks use the same banner; breaking a block no longer gives a reward.
A red dot on the icon means a message is waiting.

The **Plans** app teaches building block by block with three models: a heart, a
tree and a little house. **Build here** shows see-through blocks a few steps in
front of you (on flat, empty ground); take each colour from the phone and fill
them. A finished model is marked as done.

The **Contacts** app lists the villagers of the city; no two villagers of a
village share a first name. Pick one to make them come
and follow you, go and see them, say hello, ask how they are or send them back
home. A villager who is far away is looked for where they were last seen. In
multiplayer, **Go and see** needs the `teleport` privilege.

The **Letters** pages have a **Dictionary** button: pick a letter, then a word of
the game (block, beacon, lasso, quest, …) to read its definition with its
picture. Words are sorted in the player's language; the definitions are written
in English and French.

The **Maths** pages have a **Calculator** button: add, subtract, multiply and
divide, with decimal numbers.

The phone and the game messages are translated; the French translation is the most
complete.

The **Games** app contains three mini-games played with on-screen buttons (a
menu cannot read the keyboard):

- **Snake**: eat the food without hitting the walls or your own tail. The snake
  speeds up, and every fifth fruit brings a golden one worth 50 points for a
  short while.
- **Tetris**: move, rotate and drop the pieces to complete lines. The next piece
  and a shadow of the landing spot are shown.
- **Glouton**: eat every dot of the maze while avoiding the ghosts. A big dot
  lets you eat them for a few moments, each one worth double the previous one;
  they flash just before turning dangerous again. A cherry appears after thirty
  dots. You have three lives.

The games list, every game screen and the village page opened from the phone have
a button back to the main menu. A game
pauses when you leave its screen or close the phone, and the best score of each
player is saved.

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
- Only the host or a server administrator can change the city menu's time and
  weather settings in multiplayer. The Settings page of the inventory menu
  also lets the host toggle city traffic and weather effects and set the
  village population (0 to 48); every player has their own music and city
  ambience volume.
- In multiplayer, `/city create`, `/city cars`, `/city animals`, and
  `/city weather` require the `server` privilege.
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

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
