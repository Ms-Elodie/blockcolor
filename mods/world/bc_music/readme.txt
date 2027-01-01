
### BlockColor background music

BlockColor plays "Sleep" by Ms Elodie, released under the Berukiti label, for
connected players by default. Ms Elodie created the track and authorizes its use
in BlockColor. See `LICENSE-AUDIO.txt`.

Use `/music` to toggle the track or `/music on` and `/music off` to set a
preference. Adjust its volume in the in-game Settings menu; changing the volume
fades the current loop instead of restarting it. The server can disable it with
`blockcolor_music_enabled` or adjust `blockcolor_music_gain` from 0 to 1
(default: 1.0).

The supplied master was sped up by 5%, normalized to a moderate listening level,
and converted to OGG Vorbis for the game. `generate_assets.py` regenerates the
original city sound effects and does not overwrite the music.
