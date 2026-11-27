GAME OF LIFE DSL
Model-based Design of Cyber-physical Systems 2026 - Assignment 2
Name: Chandler Greff, Noel Pinto

1. OVERVIEW

This DSL lets a user experiment with variations of Conway's Game of Life.
A .tdsl model specifies the board, the evolution rules, reusable patterns and
the initial live cells. The Xtext generator then creates RulesOfLife.java for
the provided short_life application.

Design idea: patterns, fills and rotations keep large initial grids short and
readable, and rules use only simple neighbour-count comparisons.

- Meta workspace: GoLMeta
- Runtime workspace: runtime-EclipseXtext
- Runtime project: short.life
- Language: gol.tasks.GoLDSL
- File extension: .tdsl

2. LANGUAGE DESIGN

Grammar: GoLMeta/gol.tasks/src/gol/tasks/GoLDSL.xtext

- A model contains a game name and grid, rules, optional pattern declarations,
  and an initial start configuration.
- Coordinates use (x, y): x is the column, y is the row, and (0, 0) is the
  top-left cell.
- Rule kinds map to the assignment as follows:
  - survive = a live cell stays alive ("live")
  - die     = a live cell dies
  - born    = a dead cell becomes alive
- Neighbour-count operators: <, <=, =, !=, >=, >.
- Conditions in a rule are joined with "or".
- Both "neighbours" and "neighbors" are accepted.
- The start configuration supports:
  - Individual cells.
  - Inclusive rectangular fills.
  - Reusable ASCII patterns.
- Pattern characters:
  - Live: "O", "#" or "*".
  - Dead: ".", "-" or a space.
- Patterns can be rotated clockwise by 0, 90, 180 or 270 degrees and
  optionally flipped left-to-right before rotation.
- Rule behaviour:
  - A matching "die" rule takes precedence over a "survive" rule.
  - If there are no "survive" rules, live cells survive unless a "die" rule
    matches.
  - Dead cells are born only when a "born" rule matches.
- Example:
    game Conway
    grid 100 x 60
    rules {
        born when neighbours = 3
        survive when neighbours = 2 or neighbours = 3
    }
    start {
        cells (20, 20) (21, 20) (22, 20)
    }

3. CODE GENERATION

Generator: GoLMeta/gol.tasks/src/gol/tasks/generator/GoLDSLGenerator.xtend

- Saving a .tdsl model generates or updates
  short.life/src-gen/GameOfLife/RulesOfLife.java.
- Only conway.tdsl is the active generation model; other .tdsl files remain
  available for validation but do not overwrite the runtime rules.
- To run another experiment, edit conway.tdsl and save it.
- The runtime project's classpath includes src-gen, so the generated class is
  compiled with the application; no manual copy is needed.
- RulesOfLife provides the grid dimensions, initial live cells and evolution
  methods.

4. VALIDATION

Validator: GoLMeta/gol.tasks/src/gol/tasks/validation/GoLDSLValidator.xtend
Helpers:   GoLMeta/gol.tasks/src/gol/tasks/util/ (GoLDSLExtensions.xtend, Cell.xtend)

Errors (the game cannot run with these):
- Grid width or height below 1.
- Neighbour conditions that cannot match any count from 0 to 8.
- Invalid pattern characters.
- Duplicate pattern names; each duplicate declaration is marked.
- Invalid rotations.
- Placements outside the grid.

Warnings (legal models that probably do not do what the author intended):
- Grid wider than 140 columns or taller than 80 rows.
- Redundant conditions or conflicting survive/die rules.
- Births with zero neighbours, or no born rule.
- Live cells with no rule that can make them die.
- Empty patterns, overlapping placements, or an empty start.

Information:
- A condition that matches every possible neighbour count.

5. EXTRA FEATURE: QUICK FIXES

Quick-fix provider:
GoLMeta/gol.tasks.ui/src/gol/tasks/ui/quickfix/GoLDSLQuickfixProvider.xtend

The fixes use the issue codes and issue data supplied by the validator.
Press Ctrl+1 on a diagnostic to:
- Adjust an invalid rotation to the nearest valid one.
- Enlarge the grid to fit an out-of-bounds placement.
- Shrink an oversized grid to the 140 x 80 maximum.

6. EXAMPLE MODELS

Models directory: runtime-EclipseXtext/short.life/models/

- conway.tdsl: a valid Conway example using patterns, fills, rotations, flips
  and individual cells.
- validation_checks_examples/: one model per validation check, named after the
  check it triggers:
  - [e.g. grid_too_small.tdsl]
  - [e.g. condition_never_true.tdsl]
  - [e.g. invalid_pattern_character.tdsl]
  - [e.g. duplicate_pattern_name.tdsl]
  - [e.g. invalid_rotation.tdsl]
  - [e.g. outside_grid.tdsl]
  - [e.g. grid_too_large.tdsl, ... warnings]

7. HOW TO RUN

1. Open GoLMeta as the meta workspace in the provided Eclipse/Xtext
   installation.
2. If needed, run GoLMeta/gol.tasks/src/gol/tasks/GenerateGoLDSL.mwe2
   as an MWE2 Workflow.
3. Launch the runtime Eclipse application from the meta workspace.
4. In the runtime instance, open short.life and edit models/conway.tdsl.
5. Save the model and allow the project to build. short.life then uses
   src-gen/GameOfLife/RulesOfLife.java.
6. Run GameOfLife as a Java Application. The model's initial cells load when
   the application starts. Game > Reset clears the board; restart the
   application to load the initial cells again. Use Game > Play to start the
   simulation.
