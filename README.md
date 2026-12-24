# csfix

An Ashita v4 addon that fixes two kinds of cutscene freeze.

## What it fixes

**Empty messages.** Some cutscenes show a message with no text and wait for it to close. Ashita drops empty text
before the game sees it, so the message never opens and the scene stays on a black screen forever. This happens at
any frame rate.

**Stuck moves at high frame rates.** Above 60 fps, the game still counts each frame as a full 1/60 s, so characters
in cutscenes walk faster than normal and in smaller steps. Some walk up to a spot set a little above or below the
ground and stop just short of it, and the scene waits for them forever. Each frame the game starts them again from
the ground and checks whether one step covers what is left, and a small step never does. Lowering the frame rate or
dragging the window used to get these scenes going again. csfix leaves walking speed alone, so cutscenes stay fast.

Tested:

| Scene | Zone | Freeze |
|---|---|---|
| A Shantotto Ascension 6, Enemy of the Empire II | Gustav Tunnel | Empty message |
| Chains of Promathia 2-3, Distant Beliefs | Tavnazian Safehold | Stuck move (the three Tarutaru) |
| Chains of Promathia 4-1, Sheltering Doubt | Misareaux Coast | Stuck move (Ulmia) |
| Wings of the Goddess, The Will of the World | Southern San d'Oria [S] | Stuck move (Cait Sith) |

Should also fix, not tested: Breaking the Ice (Kamihr Drifts) and A Shantotto Ascension 8, Shantotto in Chains
(Ro'Maeve), which have the same empty message.

Not fixed: Borne by the Wind (Sauromugue Champaign [S]). Above 60 fps Barnabas reaches a door before it has opened
and stops against it.

## Install

Copy the `csfix` folder into Ashita's `addons` folder, then run `/addon load csfix`. To load it every time, add that
line to your startup script.

## How it works

It reads the game's memory each frame and writes only in two cases:

- When the game is waiting for a message that never opened, it clears the wait.
- When a character in a cutscene has reached the spot it walks to, except for its height, and has not moved for 10
  frames, it puts the character on the spot and lets the scene go on, as the game would have.

It prints a line in chat each time it does one of these. It sends nothing to the server and changes no files.

If a game update moves the code it looks for, it prints `Game code not found, csfix is off.` and does nothing.

It does not help Windower, whose addons cannot change game memory.
