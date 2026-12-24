# BlockColor

BlockColor is a creative sandbox game for the [Luanti](https://luanti.org/) voxel engine (formerly Minetest).

![BlockColor logo](menu/header.png)

*Logo artwork credited to LMD, azekill_DIABLO, and MrChiantos; see [LICENSE.txt](LICENSE.txt).*

## Project purpose

BlockColor's purpose is to make building and visual experimentation the center of play. It replaces the pressure of survival progression with an open creative space, then uses a deliberately small palette of eight colors to encourage players to explore shapes, patterns, and architecture. The included city gives players a lively place to explore and customize alongside their own builds.

## Get the game

1. Install Luanti from [luanti.org](https://luanti.org/).
2. Download or clone this repository into the `games` folder inside Luanti's user data directory. With Git, run this command from that `games` folder:

   ```sh
   git clone https://github.com/Ms-Elodie/blockcolor.git BlockColor
   ```

3. Start Luanti, choose **BlockColor** from the game list, and create a world.

## Create and explore

BlockColor is designed for creative building. The included `bc_core` mod provides creative inventory behavior and a color-themed map; the `city` mod adds a town with residents and furniture.

The city appears a few seconds after entering a new world. Use the City wand on a resident, furniture, or the ground to open its interaction menu. Use the wand in the air or run `/city` to open the city menu. The commands `/city cars` and `/city build yes` add cars and rebuild the city at your location, respectively.

See [`mods/city/README.txt`](mods/city/README.txt) for the city controls.

## Development

The repository is a Luanti game directory. For local development, place it under Luanti's `games` directory and launch it from Luanti. The game metadata is in [`game.conf`](game.conf); core game behavior is in [`mods/bc_core`](mods/bc_core), and city gameplay is in [`mods/city`](mods/city).

## Contributing and support

Please report bugs and suggestions in the [GitHub issue tracker](https://github.com/Ms-Elodie/blockcolor/issues). Contributions are welcome through pull requests.

BlockColor is an independent game project built for Luanti. Luanti and its bundled components retain their respective names, licenses, and attributions.
