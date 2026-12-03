# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

The creature is a dragon eating dragonfruit on a picnic blanket. The game should feel playful and relaxed. The grid is 48x48.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| _Levels in Text Files_ | _Language_ | _Levels are able to be added as text without code, there will be 3 levels_ |
| _Powerups_ | _Systems_ | _There powerups with own classes that effect gameplay_ |

## Words we use

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| food | dragonfruit that the dragon eats: one fruit makes the dragon grow by one segment and adds one point to score | `Session.food`, `Session.tick()` |
| powerup | Effect that can apply to the game state to effect gameplay, applied via powerup class |
| levels | .txt files that are loaded by main.gd from level |


## Where things live
Rules are in core/ , Drawing is in app/, events are handled in main.gd with session.tick

## Adding a tile kind

You can add a tile kind by adding its rules to board.tiles in board.gs, then building it in build art for it. You then add it to a level by adding it to the legend with its on symbol then adding its charcter to level.gd as well.

## Patterns, and what they bought us

Command queue pattern bought us a way to handle inputs. 
Solid principles bought powerup  class structure, via open/closed structure, which means you can add powerups can be extended while session in closed for modification. 

## One idea we carried over

This project use Command queue. This is done via dragon._turns, which is an array that tick pops. This mean each tick only handles one input at a time, and follows the command queue structure.

## Sources we relied on

File paths have to be hard coded in instead of refactored out of the structure when creating buttons, as certain commands work locally like diraccess but don't work when the file structure changes via exporting.

| Claim | Source (link) | How we checked it |
| DirAccess command can fail after exporting godot project | "Keep in mind that file names may change or be remapped after export. If you want to see the actual resource file list as it appears in the editor, use ResourceLoader.list_directory() instead." "https://docs.godotengine.org/en/stable/classes/class_diraccess.html"| Avoided this and hardcoded file paths |
| The glTF exporter uses the node's base color as the exported material's base color | https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html | Checked that exported colors behaved as expected with 'deno task art' and 'deno task kit' |
