# Complete cookbook examples

Copy all files from one example directory into a single mod folder. Each
manifest targets Red. Turn off other mods that register the same IDs.

- `berry`: combines R08 and R09. Buy MODBERRY at Viridian Mart, then use it
  outside battle on a living, injured party Pokemon. It restores up to 10 HP;
  at full HP or zero HP it has no effect and is kept.
- `find-ids`: prints move IDs and display names to terminal output on load.
  See Troubleshooting for how to launch the source game from a terminal.

From the engine root, validate with `python3 tools/modkit.py validate`
followed by the path to the chosen folder and `--base imported`. These
examples contain no assets or ROM data. Disable them and restart when done.
