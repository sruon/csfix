# csfix

An Ashita v4 addon that fixes two kinds of FFXI cutscene freeze.

## What it fixes

**Empty messages.** Some cutscenes show a message with no text, then wait for it to close. Ashita drops empty text
before the game sees it, so the message never opens and the screen stays black. This happens at any frame rate.

**Stuck moves above 60 fps.** Above 60 fps the game still counts each frame as 1/60 s, so cutscene characters walk
faster, in smaller steps. Each frame the game starts a walking character again from the ground, and ends the walk
once one step covers what is left. If the spot is a little above or below the ground, a small step never covers it,
and the scene waits forever. Lowering the frame rate or dragging the window used to unstick these scenes. csfix
leaves walking speed alone, so cutscenes stay fast.

## Tested

| Scene | Zone | Freeze |
|---|---|---|
| A Shantotto Ascension 6, Enemy of the Empire II | Gustav Tunnel | Empty message |
| Chains of Promathia 2-3, Distant Beliefs | Tavnazian Safehold | Stuck move (the three Tarutaru) |
| Chains of Promathia 4-1, Sheltering Doubt | Misareaux Coast | Stuck move (Ulmia) |
| Wings of the Goddess, The Will of the World | Southern San d'Oria [S] | Stuck move (Cait Sith) |

Should also work, not tested: the empty message in Breaking the Ice (Kamihr Drifts) and in A Shantotto Ascension 8,
Shantotto in Chains (Ro'Maeve).

Not fixed: Borne by the Wind (Sauromugue Champaign [S]). Above 60 fps, Barnabas reaches a door before it opens and
stops against it.

## Install

Copy the `csfix` folder into Ashita's `addons` folder and run `/addon load csfix`. Add that line to your startup
script to load it every time.

## How it works

csfix reads game memory each frame. It writes only in two cases:

- The game waits for a message that never opened: csfix clears the wait.
- A walking character has reached its spot except for height and has not moved for 10 frames: csfix puts it on the
  spot and moves the scene on, as the game would.

It prints a line in chat each time. It sends nothing to the server and changes no files.

If a game update moves the code csfix looks for, it prints `Game code not found, csfix is off.` and does nothing.

It does not help Windower: Windower addons cannot write game memory.

## Credits

atom0s, for [XiEvents](https://github.com/atom0s/XiEvents), which documents the event script opcodes used to read
these cutscenes, and for tracking the high frame rate freezes to the move opcodes and testing the affected scenes.
