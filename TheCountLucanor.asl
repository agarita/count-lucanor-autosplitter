// The Count Lucanor (Steam 1.6.10) - LiveSplit auto splitter for Any%
//
// The game is written in Java, so its memory addresses move around while you play.
// This script reads the log that the game writes while it runs instead: logs\game.log,
// in the game's folder. It never changes the game's files or its memory.

state("javaw") {}
state("java") {}

startup
{
    refreshRate = 60;

    // Each setting splits the first time its event happens in a run.
    // "room" = you left that room, "use" = you interacted with that object,
    // "sound" = the game played that sound.
    settings.Add("room:cutscene_02", true, "Day Intro (night begins)");
    settings.Add("room:castle_begin", true, "Night Intro (leave the castle entrance)");
    settings.Add("room:castle_spikes", true, "Spikes Room (leave)");
    settings.Add("room:castle_boxes", true, "Magic Boxes Room (leave)");
    settings.Add("room:castle_maze", true, "Maze Room (leave)");
    settings.Add("room:castle_levers", true, "Levers Room (leave)");
    settings.Add("room:castle_fire", true, "Fire Room (leave)");
    settings.Add("room:castle_columns", true, "Blind Room (leave)");
    settings.Add("room:castle_jail_a", true, "Cage Room / Stairs Room (leave)");
    settings.Add("room:castle_letters", true, "Kobold Name (leave the letters room)");
    settings.Add("use:emblem_true", true, "Emblem (pick up)");
    settings.Add("sound:water_plant", true, "Water the seed (the blood is poured)");
    settings.Add("use:throne", true, "Count Hans (press the throne)");

    settings.Add("reset_on_exit", true, "Reset the timer when the game closes during a run");

    settings.Add("extra", false, "Other events you can split on");
    settings.Add("room:forest_castle", false, "Enter the castle", "extra");
    settings.Add("room:castle_room_4", false, "Leave castle room 4", "extra");
    settings.Add("room:bridge", false, "Leave the falling bridge", "extra");
    settings.Add("room:cutscene_03", false, "Fall into the dungeon", "extra");
    settings.Add("room:dungeon_main", false, "Leave the main dungeon", "extra");
    settings.Add("room:dungeon_long_room", false, "Leave the long dungeon room", "extra");
    settings.Add("room:dungeon_house_out", false, "Leave the outside of the dungeon house", "extra");
    settings.Add("room:palace_plant_room", false, "Leave the palace plant room", "extra");

    // Returns the lines that the game has added to its log since the last call.
    long position = -1;
    string unfinished = "";
    vars.ForgetLog = (Action)(() => { position = -1; unfinished = ""; });
    vars.ReadLog = (Func<string, string[]>)(path =>
    {
        try
        {
            using (var file = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
            {
                long size = file.Length;
                if (position < 0) position = size; // start with what happens from now on
                if (size < position) { position = 0; unfinished = ""; } // the game started a new log
                if (size == position) return new string[0];

                var data = new byte[size - position];
                file.Position = position;
                int count = 0, read;
                while (count < data.Length && (read = file.Read(data, count, data.Length - count)) > 0) count += read;
                position += count;

                // The last line can be half written, so it is kept for the next call.
                string[] lines = (unfinished + Encoding.GetEncoding(28591).GetString(data, 0, count)).Split('\n');
                unfinished = lines[lines.Length - 1];
                Array.Resize(ref lines, lines.Length - 1);
                return lines;
            }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
        return new string[0];
    });

    // Returns the word that follows the given text in a log line, or null if the text isn't there.
    vars.WordAfter = (Func<string, string, string>)((line, text) =>
    {
        int at = line.IndexOf(text, StringComparison.Ordinal);
        return at < 0 ? null : line.Substring(at + text.Length).Trim().Split(' ')[0];
    });

    vars.Stage = "";                    // "" = no new game yet, then "intro", "scene", "run"
    vars.StartNow = false;
    vars.ResetNow = false;
    vars.Seen = new HashSet<string>();  // events that already happened in this run
    vars.Pending = new Queue<string>(); // events that still have to be checked for a split
}

init
{
    // javaw.exe is in <game folder>\jre\bin
    string exe = modules.First().FileName;
    string root = Path.GetDirectoryName(Path.GetDirectoryName(Path.GetDirectoryName(exe)));
    if (!Directory.Exists(Path.Combine(root, "res", "db")))
        throw new Exception("This Java program is not The Count Lucanor: " + exe);
    vars.LogPath = Path.Combine(root, "logs", "game.log");
    vars.ForgetLog();
    vars.Stage = "";
}

update
{
    vars.StartNow = false;
    vars.ResetNow = false;

    foreach (string line in vars.ReadLog(vars.LogPath))
    {
        // The main menu opens: Return to Main, or the game has just started.
        if (line.Contains(" - showUIComponent start-menu-container"))
        {
            vars.ResetNow = true;
            vars.Stage = "";
        }
        // New Game: the intro video comes first, then the scene in the house.
        else if (line.Contains(" - loading level Starter_map"))
        {
            // LiveSplit doesn't check the reset block after a finished run, so this resets the timer
            // itself. The finished run is saved in LiveSplit's history like after a manual reset.
            if (settings.ResetEnabled && timer.CurrentPhase == TimerPhase.Ended)
                new TimerModel { CurrentState = timer }.Reset();
            vars.ResetNow = true;
            vars.StartNow = false;
            vars.Stage = "intro";
            vars.Seen.Clear();
            vars.Pending.Clear();
        }
        else if (vars.Stage == "intro" && line.Contains(" - loading level forest_house_inside"))
            vars.Stage = "scene";
        // The first line of dialogue was advanced.
        else if (vars.Stage == "scene" && line.Contains("Dialog - executing callback of message"))
        {
            vars.StartNow = true;
            vars.Stage = "run";
        }
        // A save is loaded before the first dialogue, so this is not a run.
        else if (vars.Stage != "run" && line.Contains(" - Restoring state : "))
            vars.Stage = "";
        else if (vars.Stage != "intro" && vars.Stage != "scene")
        {
            string name = null;
            string room = vars.WordAfter(line, " - Saving actors for map ");
            if (room != null) name = "room:" + room;
            else if (line.Contains(" - Resolving EVENT - ON_ACTIVATE"))
                name = "use:" + vars.WordAfter(line, " event for ");
            // Watering only shows in the log as its sound. The seed hole is also used for planting.
            else if (line.Contains(" - Playing sound : water_plant.ogg"))
                name = "sound:water_plant";
            if (name != null && vars.Seen.Add(name)) vars.Pending.Enqueue(name);
        }
    }
    return true;
}

start
{
    vars.Pending.Clear(); // nothing from before the run counts
    return vars.StartNow;
}

split
{
    while (vars.Pending.Count > 0)
    {
        string name = vars.Pending.Dequeue();
        if (settings.ContainsKey(name) && settings[name]) return true;
    }
    return false;
}

reset
{
    return vars.ResetNow;
}

exit
{
    // LiveSplit doesn't check the reset block once the game is closed, so this resets the timer
    // itself. A finished run has ended, so its time stays.
    vars.Stage = "";
    if (settings.ResetEnabled && settings["reset_on_exit"]
        && (timer.CurrentPhase == TimerPhase.Running || timer.CurrentPhase == TimerPhase.Paused))
        new TimerModel { CurrentState = timer }.Reset();
}
