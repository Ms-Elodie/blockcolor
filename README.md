# Blockcolor

**Version 2.5.1 — Reborn**

This release is a rebirth of the game: rewritten code, a redesigned phone,
fixed driving, villagers with lives of their own, and more.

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
- A police car, ambulance, fire engine, taxi and post van wait in a garage beside
  their buildings (a village without room keeps them in front of the door).
  The adults of five homes work for these services: they wear the uniform and
  park their service vehicle in their own place of the garage. The island has no
  post garage. Right-click a vehicle to get in and drive it; you can do the same
  with the villagers' parked cars. Moving cars drive on every road and follow
  the rules of the road: they keep right, turn left, right or go straight on at
  junctions, give way to vehicles coming from the right, stop for pedestrians on
  crossings and only turn around at dead ends.
  Every moving car has someone at the wheel. The five service vehicles are also
  in **Palette → Vehicles → Services**.
- The first town, where players appear, is called **BlockCity**.
- One of each service vehicle drives on the roads, its driver in uniform:
  police officer, paramedic, firefighter, taxi driver and postal worker.
- Each public building has an employee in its uniform who stays inside.
- By day half of the adult villagers drive their own car and the others walk.
  When a walker wants to drive, a driver parks first. A player at the wheel takes
  a driver's place. At night everyone parks.
  Parking lots are only added to an existing village where the ground is empty.
- The city has a fixed footprint, but players can freely customize and build
  within it. In singleplayer, or in multiplayer with the `server` privilege,
  `/city create` builds another complete city plot centered on the caller's
  current position. It is rejected if it overlaps a city or rural home, or if the area
  is protected or contains non-natural nodes. Additional cities do not add
  rural homes or landscape outside their plot, and do not move the caller.
- A village starts with 40 residents: half the homes have a couple and a child,
  the others a single parent and a child. The
  host can lower the population (0 to 48) in the game settings. Residents have
  needs-driven routines,
  small mood and activity symbols, pathfinding, furniture activities, occasional
  mood sounds, and social interactions. Only Mayor Elodie keeps a visible name.
- Couples are diverse: straight, gay, lesbian, and a bisexual man married to a
  trans woman. Their contact card says who they are, and they talk about their
  partner when you ask how they are. Children have no orientation.
- A couple shares a double bed (also available in the Beds catalogue); somebody
  living alone and each child have a single bed. Older villages are upgraded
  where the bedroom is unchanged.
- The pretend web browser has **BlocCoeur**, a dating site: pick two single
  adults who like each other and choose who moves in. Their child follows, the
  bed becomes double, and a new villager gets the emptied house.
- Each adult villager's contact card shows their job: a public service or one of
  the village trades. A child's card shows their age.
- The pretend web browser has **MyBlock**, a village social network: read the
  news feed, like and publish posts, and add friends. Tap a face to open a
  profile with its photo, job, age, relationship, hobbies and favourite colour.
  An adult's contact card links to it.
  Children have no account, and nothing leaves the game.
- A city wand for selecting residents and giving them activity or movement
  orders.
- Residents physically collide and steer around each other. If one remains
  blocked for several seconds, it automatically tries to move to a nearby clear
  space before abandoning its current activity.
- Talk to Elodie with `/Elodie <message>` or `/elodie <message>`. Her local
  dialogue library responds to common greetings, requests, feelings, and town
  topics; `/Elodie` alone lists examples. She can follow or stop following the
  player and reacts to virtual hugs and comfort requests.
- Rename the mayor (`/elodie_name Lina`) and add, change or delete her questions
  and answers on the phone (Messages, then "Name and answers") or by command
  (`/elodie_answers add question = answer`, `edit 1 …`, `delete 1`, `list`,
  `reset`). Only the world owner or a server administrator can do this.
- Female and male block characters with live preview and color options. The
  first-person arm and the hand holding a colour use the same skin and outfit.
  The editor also offers hairstyles, hats, glasses, cat ears and tail, and
  patterns for the outfit and pants.
- Mayor Elodie has her own look: she is a nekomimi (cat ears and tail), with a
  long side braid, a swept fringe and bunches of hydrangeas in her dark hair.
- Furniture in the eight colours: chairs, sofas, tables, beds, fridges,
  wardrobes, desks, computers and benches. Glass makes thin framed windows that
  join the walls and the panes next to them.
- Open-cockpit cars, airboats and spaceships: the character stays visible while
  riding. Press jump in a car to honk; in the police car, ambulance and fire
  engine it switches the siren on and off.
- Kick scooters in the eight colours (**Vehicles → Scooter**): you ride them
  standing up.
- Passengers: ask a nearby villager, Mayor Elodie included, to **Ride with me**
  from their talk menu while you drive. Every vehicle has room for one: they sit
  behind you, on top of the ambulance, post van or fire engine, and stand behind
  you on a scooter or surfboard. A villager who is following you climbs in by
  themself, and steps out when you leave the vehicle.
- Varied traffic: cars of different colors, kick scooters and the police car,
  taxi, ambulance, post van and fire engine.
- The ambient music loop and city traffic are active by default.
  `/music` toggles the music; its volume can be changed in Settings without
  restarting the current track. Music and city ambience have separate volume
  controls; rain, birds, and villager mood sounds accompany their in-game events.
- Gentle village weather and low-volume outdoor ambience. The city also gets a
  dogs and cats when the animal mod is enabled, and birds fly over by day.
- Resident activity routines use dedicated sitting, cooking, washing, eating,
  and computer-use animations, alongside the existing locomotion and work
  animations.
- A sky of its own: a smiling sun, a sleeping crescent moon, bright stars at
  night and round fluffy clouds drifting with the wind, more numerous and grey
  under the rain.
- A contextual interaction prompt near chairs and interactive blocks; the
  existing right-click or touch control can activate it.

## The phone menu

When a player joins a game, a black loading screen with the animated BlockColor
banner across 90% of the screen appears for a few seconds (`Esc` skips it).

The inventory menu (key `I` by default) is shown as a smartphone. Its home screen
opens the character editor, the vehicle and block collections, the letters and
numbers pages, the settings, the village screen, the games, the dances, the
sprays and the piano.

The **Route** app builds roads: a road as wide as those of the city (7 blocks),
center line, pedestrian crossing, sidewalk, traffic light, stop and speed limit
signs, direction arrow, barrier and vehicle starting point. Vehicles obey them.
Clicking inside a road with **Road** replaces only that block; clicking its end
extends it.
The row of colours at the top paints the whole kit in one of the eight colours,
or keeps the normal look. The bar at the
bottom of the screen returns to the home screen. The character editor is a page
of the phone too, with **Save** and **Back** buttons; Back undoes the changes.
The **Wallpaper** app changes the background of the phone, including the
**BlockColor OS** one, and each player's choice is saved.

The first time the phone is opened it shows a startup screen; closing it plays a
short switch-off animation, and opening it again unlocks the screen. The
inventory key triggers these animations and they never block a click.

Every villager has a phone number, shown in **Contacts**. It starts with
`00 00`, so it cannot exist in real life. Dial it on the **Keypad** of Contacts:
the phone rings and the villager answers.

The **Internet** app is a pretend web browser that never leaves the game: a
search bar, **BlockPedia** (the dictionary as an encyclopedia), the village
newspaper, a "Did you know?" page and **BlocQuiz**, which scores one point for
each right answer.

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
  or bed to repaint it in the brush colour without breaking it. It also repaints
  an empty car or scooter.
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

The **Animals and villagers** app creates animals and villagers. Choose a dog, a cat,
a girl or a boy, its size (small, medium or large) and its colours (seven coats
for dogs and cats; skin, hair, outfit and pants for villagers), watch the 3D
preview, then press **Make it appear**: it shows up in front of you. Villagers made
this way stroll around but are not
residents of the city: they have no home or routine and are not in Contacts.

The **Contacts** app lists the villagers of the city; no two villagers of a
village share a first name. Pick one to make them come
and follow you, go and see them, say hello, ask how they are or send them back
home. A villager who is far away is looked for where they were last seen. In
multiplayer, **Go and see** needs the `teleport` privilege. **Rename** gives a
villager a new name, shown above their head; their looks, number and friends do
not change, and an empty name gives the old one back. In multiplayer, only the
host or a server administrator can rename.

Every villager of the city has their own hairstyle, and may wear a hat, glasses,
patterned clothes or cat ears and a tail; they keep this look. Only Mayor Elodie
keeps hers.

The **Letters** pages have a **Dictionary** button: pick a letter, then a word of
the game (block, beacon, quest, …) to read its definition with its
picture. Words are sorted in the player's language; the definitions are written
in English and French.

The **Maths** pages have a **Calculator** button: add, subtract, multiply and
divide, with decimal numbers.

The **Dances** app has seven dances: wave hello, disco, robot, the wave,
windmill, French cancan and star jumps. The camera turns to face you, and idle
villagers nearby join in for a few seconds. Move, jump, sneak, click or press
**Stop** to end the dance.

The **Sprays** app paints on walls, in the eight colours. Its three tabs hold
drawings (heart, star, cat paw, sun, rocket, …), the letters, and the numbers
and maths signs. Pick a colour and a drawing: the spray can goes in
your hand, then use it on a wall. Right-click a drawing with the can to wipe it
off (or punch it with another item), repaint it with
the brush, or take it back with **Undo**.

The **Infos** button in **Settings** says what BlockColor is, a simple and creative game without
violence for children and adults, and that Ms Elodie created it. Players never get hurt, whether
by falling, drowning or being hit, even in a world with damage enabled.

The phone and the game messages are translated; the French translation is the most
complete.

The **Piano** app plays one octave and the next C on coloured keys, with the
black keys; the players around hear it too.

The **Games** app contains four mini-games played with on-screen buttons (a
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
- **Memory**: turn over two cards at a time to find the eight pairs of coloured
  drawings and letters, in as few moves as possible.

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
- Moving cars appear automatically on the roads near players. Service vehicles
  remain parked by their buildings.
- Only the host or a server administrator can change the city menu's time and
  weather settings in multiplayer. The Settings page of the inventory menu
  also lets the host toggle city traffic and weather effects and set the
  village population (0 to 48); every player has their own music and city
  ambience volume.
- In multiplayer, `/city create`, `/city animals`, and
  `/city weather` require the `server` privilege.
- Use `/city animals` to add animals to an existing village, or
  `/city weather rain|clear` to preview weather ambience.

Players, the character preview, and villagers use the female and male models
with sitting, sleeping, cooking, washing, eating and computer poses. The models,
the first-person arm and the hand textures are generated by
`lua build_character.lua` in `mods/base/bc_core/models`; the hairstyles, accessories
and patterns are listed in `mods/base/bc_core/looks.lua`. The vehicle meshes come from
`lua5.3 tools/build_vehicles.lua`; the node, slope, tree and surfboard meshes from
`lua tools/build_models.lua`; the beacon, rail, door, shield, car icon, torch, flower, trampoline, award and screwdriver textures from
`lua5.3 tools/build_textures.lua`, and the sounds from `python3 tools/build_sounds.py`. The white menu and item icons, and the
letter and number blocks, come from `lua build_icons.lua` in
`mods/player/bc_phone`, and the sun, moon and clouds from
`lua build_sky.lua` in `mods/base/bc_core`.

The city mod generates a bounded city with multi-storey homes, public services,
shops, a park, streets, and traffic. Residents follow daily routines and use
the character model's available animations. Test the city in Luanti before
relying on its generated layout in a production world.

## Licence

Code and build-script media: GNU LGPL 2.1 (see `LICENSE.txt`).

## Install

Place the game folder in Luanti's `games` directory. BlockColor is maintained as
a source game for Luanti; no standalone, web, or Android edition is provided.
