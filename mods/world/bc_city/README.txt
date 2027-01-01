BlockColor City - City Center

Island worlds use a medium-sized island with a city, natural wilderness, small
rural home groups, a beach, and ocean. To opt in, set
`blockcolor_city_island_world = true` in that world's `world.mt` before its
first start. A global `minetest.conf` setting does not opt in every world. By
default, new worlds use flat mapgen and the standard city layout.
The first player automatically triggers city generation. A black loading
screen stays up while terrain is prepared. The fixed 180 x 176 block layout has
16 homes, a separate 28 x 28 plot reserved for the player's house, a police
station, hospital, fire station, taxi company, market, cafe, post office,
school, library, city hall, and a public park. The city hall and civic services
are near the center, homes are arranged in the south, the park is on the east
side, and a mountain rises to the west. The player starts on the vacant plot,
marked with BlockColor letters spelling "YOUR HOME", and can walk along the
access road to visit the city. Public buildings are named in English with
BlockColor letter blocks.
Classic cities fill their empty grass with white paths, benches, lamps, flowers
and trees. A round forest surrounds the city, ringed by a mountain. Only free
grass is used, so roads, houses and player builds stay. Island worlds keep their
own scenery.
Island worlds also get paved roads to all three rural home groups, small wooded
groves, and three freshwater ponds with sandy banks. This scenery is generated
with the island city. Island terrain affects only newly generated chunks; it
does not convert existing terrain retroactively. Without the island opt-in, an
older world without saved city data can still get the standard city through
the existing first-join generation hook if a clear, unprotected plot is
available. City generation may reshape its reserved plot.
Use `/spawn` to return to the starting plot.
Homes include one-storey cabins, bungalows, and two-storey houses with stairs.
For a new world, set `blockcolor_city_island_world = true` in its `world.mt`
before first start to use the island layout. On an existing world with an empty
city state, set the same per-world option before startup to explicitly opt in;
existing terrain will not be converted to island terrain, though first-join
city generation may reshape its reserved plot. Worlds with an already saved
city mode keep that mode.

The default village has 40 residents: a couple and a child, or a single parent
and a child. The host can adjust the population limit from 0 to 48 in the game
settings. Couples are straight, gay, lesbian, or a bisexual man married to a
trans woman; they share a double bed. The phone's dating site lets two singles
move in together, and a new villager gets the emptied house.
During the day, adults walk to work and children to school, with lunch at the
cafe when hungry. In the evening some go to a park bench, the cafe or the
market, then come home; they stay in, or walk back, when it rains.
Each public service has a head, recognisable by a tall navy cap with a gold band
(the mayor keeps her own look); the phone's browser shows their face on the
service's web site.
Villagers become friends with colleagues, people who share their hobbies
and those they chat with. Best friends go out together in the evening, and
MyBlock profiles show who their friends are.
A bench seats two, villagers or players: right click or tap it to sit, and move
to get up.
Work clothes are only worn at work: adults change at their service's locker on
arrival and again before leaving. Right click a locker to join that service in
uniform, and again to return to civilian clothes.
Houses and public buildings light up at night, except a room where someone
sleeps. The button on the front wall, beside the door, switches them on or off
until the next dawn or dusk.
Residents follow needs-driven day/night routines, choose nearby available
furniture, navigate between rooms, and can be given activity or movement orders
with the city wand. Villagers have no visible name tags; their small floating
icons show changing moods and brief symbols for activities. Elodie keeps her
name and mayor title. Residents make occasional quiet sounds matching their
needs. Residents use BlockColor's female and male models with dedicated
poses for sitting, cooking, hand-washing, eating, and computer use. The city also
welcomes dogs and cats when the animal mod is available.
Elodie is the mayor of each city; she wears pink and lives in the pink house.
Type `/Elodie your message` or `/elodie your message` in the chat to talk to
her. Her messages and replies appear in the public chat, and she can answer
even when you are away from the city. `/Elodie` alone lists example messages.
She can follow you with `/Elodie follow me` or `/Elodie suis-moi`, stop
following with `/Elodie stop following me`, and react to virtual hugs or
comfort requests. She recognizes common greetings,
questions, feelings, requests, and topics about the town, and varies her
replies according to her current mood. Her dialogue is generated locally from
the game's response library;
it needs no external AI or software. This is not a generative language model,
so she may not understand every phrase. Use the city wand for actions that
change resident behavior; chat orders are answered conversationally and do not
execute game actions.
Elodie also greets each player in chat after they join, using a greeting that
matches her current mood.

Residents use physical collision and steer around each other while moving.
Their paths keep a small personal-space gap. After three seconds blocked, a
resident automatically looks for a clear nearby spot, then resumes its routine;
if no spot is available, it abandons that task and retries later.

The weather gently alternates between clear periods and short rain showers.
Rain has soft audio and particle effects; birds sing near villages during the
day, and traffic can be heard close to moving cars. Music and moving cars are
active by default. Use `/city weather rain` or `/city weather clear` to preview
either state. `/city animals` adds the village animals to an existing city.
Music volume and city ambience can be adjusted separately in the game settings.
Changing music volume fades the current loop without restarting it. `/music`
toggles the background track for your player.

When the player looks at an interactive block or comes near a chair, a small
prompt shows the available action. Use the normal right-click control or tap
the target on touch screens.

Controls:
1. Punch a resident with the city wand to select or interact with them.
2. Punch furniture to give the selected resident an activity order.
3. Punch the ground to send the selected resident there.
4. Use the wand in the air or type /city to open the city menu.
5. Cities have a fixed footprint, and players can freely customize and build
   within them. The initial city is generated automatically when the first
   player joins. In singleplayer, or in multiplayer with the `server` privilege,
   /city create builds another complete city plot centered on the caller's
   current position; overlapping, protected, or non-natural areas are rejected.
   Additional cities do not add rural homes or landscape outside their plot,
   and do not move the caller.
6. Cars, kick scooters and service vehicles drive on the roads near players.
   They keep right, choose a way at each junction, give way to the right, stop
   for pedestrians on crossings and only turn around at dead ends. Police,
   hospital, fire, taxi and post vehicles wait in a garage by their building
   (in front of the door when there is no room). Adults of five homes work for
   these services, in uniform, and park in their own garage place. Every moving
   vehicle has a driver. Adult villagers also drive between
   the parking lots; cars left there stay empty. The Route app of the phone
   adds roads, crossings, lights, signs, arrows, barriers and vehicle starting
   points, in their normal look or one of the eight colours.

Talk to Elodie with `/Elodie <message>` or `/elodie <message>`. Type `/Elodie`
without a message to see examples. Her dialogue is generated locally from the
game's response library, can follow or stop following the player, and reacts to
virtual hugs and comfort requests.

The owner of the world (or a server administrator) can rename the mayor (20
letters at most) and add, change or remove her questions and answers:

- `/elodie_name Lina` renames her, `/elodie_name reset` restores Elodie.
- `/elodie_answers` explains how to use it. On the phone, the Messages app has a
  "Name and answers" page to do the same with buttons.
- `/elodie_answers list` shows the numbered entries.
- `/elodie_answers add pizza | tu aimes la pizza = Oh oui !` adds one.
- `/elodie_answers edit 1 pizza = Beurk.` replaces entry 1.
- `/elodie_answers delete 1` removes it, `/elodie_answers reset` restores all.

Several questions or answers are separated with `|`. The chat command stays
`/Elodie` after a rename.

The village menu (/city or the wand used in the air) has day/night and
sunny/rainy controls. In multiplayer, only the host or a server administrator
can change the time and weather. The Settings page of the inventory menu also
lets the host toggle city traffic and weather effects and set the village
population (0 to 48); these choices and the city data persist with the world.

City generation reshapes only its fixed plot and checks protection before
building. Existing worlds and city sites are not converted automatically.

City residents use the models generated by
`mods/base/bc_core/models/build_character.lua`.
