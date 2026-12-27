# The Count Lucanor auto splitter

A [LiveSplit](https://livesplit.org/) auto splitter for **Any%** runs of The Count Lucanor on PC. It starts, splits and resets the timer for you.

It was made for the Steam version, 1.6.10. Other versions haven't been tested.

## Install

1. Download [`TheCountLucanor.asl`](TheCountLucanor.asl) and [`The Count Lucanor - Any%.lss`](The%20Count%20Lucanor%20-%20Any%25.lss).
2. Open the `.lss` file in LiveSplit. It has the 13 splits in the right order, with no times.
3. Right-click LiveSplit and choose **Edit Layout**. Click **+**, then **Control**, then **Scriptable Auto Splitter**.
4. Double-click **Scriptable Auto Splitter** in the list, click **Browse**, and pick the `.asl` file.
5. Check that **Start**, **Split** and **Reset** are ticked, click **OK**, and save your layout.

If you already have your own splits, you can keep them. LiveSplit always moves to the next split on your list, so your splits must match the ones ticked in the script's settings, in the same order.

## What it does

**Start:** the timer starts when you advance the first line of dialogue. Mashing before that does nothing.

**Split:** these are on by default, in this order.

| Split | When it happens |
| --- | --- |
| Day Intro | The night begins |
| Night Intro | You leave the castle entrance |
| Spikes Room | You leave the room |
| Magic Boxes Room | You leave the room |
| Levers Room | You leave the room |
| Maze Room | You leave the room |
| Fire Room | You leave the room |
| Blind Room | You leave the room |
| Cage Room | You leave the room |
| Kobold Name | You leave the letters room |
| Emblem | You pick up the emblem |
| Water the seed | You pour the blood on the planted seed |
| Count Hans | You press the throne |

A room only splits the first time you leave it. More events, such as entering the castle, are under **Other events you can split on** in the script's settings.

**Reset:** the timer resets when you return to the main menu, start a new game or close the game. A game crash counts as closing it. If you'd rather keep the timer running then, untick **Reset the timer when the game closes during a run** in the script's settings. Loading a save from the pause menu doesn't reset it. After a finished run, reset LiveSplit yourself.

## How it works

The game writes a log while it runs, `logs\game.log`, inside its install folder. The script reads new lines from that log as they appear. It never changes the game's files or its memory.

If a game update changes the log, the script will need an update too.

## Problems

Please open an issue and say what happened, which LiveSplit version you use, and which split was wrong. A video of the moment helps a lot.

## License

[MIT](LICENSE)
