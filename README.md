# csfix

Ashita v4 addon that fixes two FFXI cutscene freezes.

- **Empty messages.** Ashita drops empty text, so a cutscene waiting on an empty message stays black. Any frame rate.
- **Stuck moves above 60 fps.** A character walking to a spot slightly off the ground never arrives. Cutscenes stay
  fast.

## Tested

| Scene | Zone | Freeze |
|---|---|---|
| ASA 6, Enemy of the Empire II | Gustav Tunnel | Empty message |
| ASA 8, Shantotto in Chains | Ro'Maeve | Empty message |
| CoP 2-3, Distant Beliefs | Tavnazian Safehold | Stuck move |
| CoP 4-1, Sheltering Doubt | Misareaux Coast | Stuck move |
| WotG, The Will of the World | Southern San d'Oria [S] | Stuck move |

Not fixed: Borne by the Wind. Above 60 fps, Barnabas reaches a door before it opens.

## Install

Copy `csfix` into `addons` and run `/addon load csfix`.

## Notes

- Writes game memory only to clear a lost message wait or finish a stuck move, and says so in chat.
- Sends nothing to the server, changes no files.
- Prints `Game code not found, csfix is off.` if a game update breaks it.

## Credits

atom0s, for [XiEvents](https://github.com/atom0s/XiEvents) and for tracing the high fps freezes to the move opcodes.
