# The Count Lucanor auto splitter

A [LiveSplit](https://livesplit.org/) auto splitter for **Any%** runs of The Count Lucanor on PC. It starts, splits and resets the timer for you.

It was made for the Steam version, 1.6.10. Other versions haven't been tested.

## Install

1. Download [`TheCountLucanor.asl`](TheCountLucanor.asl) and [`The Count Lucanor - Any%.lss`](The%20Count%20Lucanor%20-%20Any%25.lss).
2. Open the `.lss` file in LiveSplit. It has the 13 splits in the right order, with no times.
3. Right-click LiveSplit and choose **Edit Layout**. Click **+**, then **Control**, then **Scriptable Auto Splitter**.
4. Double-click **Scriptable Auto Splitter** in the list, click **Browse**, and pick the `.asl` file.
5. Check that **Start**, **Split** and **Reset** are ticked, click **OK**, and save your layout.

If you already have your own splits, you can keep them. LiveSplit always moves to the next split on your list, so your splits must match the ones ticked in the script's settings, in the order you play them. If you open the castle rooms in another order, just reorder your splits. The script works with any order.

## What it does

**Start:** the timer starts when you advance the first line of dialogue. Mashing before that does nothing.

**Split:** these are on by default, in this order.

| Split | When it happens |
| --- | --- |
| Day Intro | The night begins |
| Night Intro | You leave the castle entrance |
| Spikes Room | You leave the room |
| Magic Boxes Room | You leave the room |
| Maze Room | You leave the room |
| Levers Room | You leave the room |
| Fire Room | You leave the room |
| Blind Room | You leave the room |
| Cage Room | You leave the room |
| Kobold Name | You leave the letters room |
| Emblem | You pick up the emblem |
| Water the seed | You pour the blood on the planted seed |
| Count Hans | You press the throne |

A room only splits the first time you leave it. More events, such as entering the castle, are under **Other events you can split on** in the script's settings.

**Reset:** the timer resets when you return to the main menu, start a new game or close the game. A game crash counts as closing it. If you'd rather keep the timer running then, untick **Reset the timer when the game closes during a run** in the script's settings. Loading a save from the pause menu doesn't reset it. After a finished run, your final time stays on screen until you start a new game. LiveSplit keeps the run in its history, but remember to save your splits.

## How it works

The game writes a log while it runs, `logs\game.log`, inside its install folder. It has a line for each thing that happens, such as advancing a dialogue, leaving a room or pressing the throne. The script reads new lines as they appear, and starts, splits or resets when it finds one it's looking for. It never changes the game's files or its memory.

LiveSplit runs the script 60 times a second. The script is split into blocks, and each has one job:

| Block | What it does |
| --- | --- |
| `startup` | Lists the splits you can tick and prepares the log reader |
| `init` | Finds the game's folder, and so its log, when the game opens |
| `update` | Reads the new log lines and notes what happened |
| `start`, `split`, `reset` | Tell LiveSplit yes or no, based on those notes |
| `exit` | Resets a run in progress when the game closes |

These are the lines it reacts to:

| In the log | Meaning | Action |
| --- | --- | --- |
| `loading level Starter_map` | New Game | Reset and get ready |
| `loading level forest_house_inside` | The opening scene | Wait for the first dialogue |
| `Dialog - executing callback of message` | First dialogue advanced | Start |
| `Saving actors for map castle_spikes` | You left the Spikes Room | Split |
| `event for emblem_true` | Emblem picked up | Split |
| `Playing sound : water_plant.ogg` | Seed watered | Split |
| `event for throne` | Throne pressed | Final split |
| `showUIComponent start-menu-container` | Main menu opened | Reset |

The other rooms work like the Spikes Room. The script remembers how far a new game has got (`vars.Stage`), so loading a save never starts the timer. It also remembers what already happened in the run (`vars.Seen`), so going back to a room doesn't split twice.

**Why not read the game's memory?** Many auto splitters do, by finding where the game keeps a value, such as the current room, and reading it from there. That's harder here because the game is written in Java. Java moves data around in memory while the game runs, and puts it in different places each time you launch it, so an address that works now can be wrong a moment later. The log is simpler to read and easier to check.

**Is there a delay?** There is, but you're unlikely to notice it. The game has to write the line, and then the script has to read it, which it tries to do 60 times a second. In a full 15:45 test run on one PC, every split was within about 0.13 seconds of the time in the game's log, and the final time was within 0.05 seconds. For leaderboard times, the video still decides.

If a game update changes the log, the script will need an update too.

## Problems

Please open an issue and say what happened, which LiveSplit version you use, and which split was wrong. A video of the moment helps a lot.

## License

[MIT](LICENSE)
