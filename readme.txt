GAME OF LIFE DSL
Model-based Design of Cyber-physical Systems 2026 - Assignment 2
Name: Noel Pinto

1. OVERVIEW

This project defines a domain-specific language for experiments with variations of
Conway's Game of Life. A .tdsl model specifies the board dimensions, evolution
rules, reusable patterns, and the initial live cells. The Xtext generator produces
the Java class RulesOfLife, which the provided short_life application uses for
its board size, initial population, and cell evolution.

Meta workspace: GoLMeta
Runtime workspace: runtime-EclipseXtext
Runtime project: short.life
Language: gol.tasks.GoLDSL
File extension: .tdsl

2. LANGUAGE DESIGN

A model starts with a game name and grid dimensions, followed by rules, optional
pattern declarations, and the initial start configuration. Coordinates are
written as (x, y), where x is the column, y is the row, and (0, 0) is the
top-left cell. The rules use simple comparisons against the number of live
neighbours: <, <=, =, !=, >=, or >. Multiple conditions of a rule are joined
with "or". "neighbours" and "neighbors" are both accepted.

For example:

game Conway
grid 100 x 60
rules {
    born when neighbours = 3
    survive when neighbours = 2 or neighbours = 3
}
start {
    cells (20, 20) (21, 20) (22, 20)
}

The start configuration supports individual cells, inclusive rectangular fills,
and placements of reusable ASCII patterns. "O", "#" and "*" mark live pattern
cells; ".", "-" and spaces mark dead cells. A pattern can be rotated clockwise
by 0, 90, 180, or 270 degrees, and optionally flipped left-to-right before
rotation. For live cells, a matching "die" rule takes precedence over a
"survive" rule. If no "survive" rules are specified, live cells survive unless
a "die" rule matches; dead cells are born only when a "born" rule matches.

3. CODE GENERATION

The generator is implemented in
GoLMeta/gol.tasks/src/gol/tasks/generator/GoLDSLGenerator.xtend. Saving a .tdsl
model generates or updates
short.life/src-gen/GameOfLife/RulesOfLife.java in the runtime workspace. The
runtime project's classpath includes src-gen, so the generated class is compiled
with the application; it does not need to be copied over the original source
file. RulesOfLife provides the configured grid dimensions, initial live cells,
and methods for applying the model's evolution rules.

4. VALIDATION

The validator is implemented in
GoLMeta/gol.tasks/src/gol/tasks/validation/GoLDSLValidator.xtend. Errors flag
grids smaller than 1 cell, neighbour conditions that cannot match any count
from 0 to 8, invalid pattern characters, invalid rotations, and placements
outside the grid. Warnings flag a grid wider than 140 columns or taller than
80 rows, redundant conditions, conflicting survive/die rules, births with zero
neighbours, a missing born rule, live cells with no rule that can make them die,
empty patterns, overlapping placements, and an empty start. A condition that
matches every possible neighbour count is reported as information.

5. EXTRA FEATURE: QUICK FIXES

The quick fixes are implemented in
GoLMeta/gol.tasks.ui/src/gol/tasks/ui/quickfix/GoLDSLQuickfixProvider.xtend.
Use Ctrl+1 on a diagnostic to adjust an invalid rotation, enlarge the grid to
fit an out-of-bounds placement, or shrink an oversized grid to the 140 x 80
maximum.

6. EXAMPLE MODELS

The runtime project's models directory is
runtime-EclipseXtext/short.life/models/. It currently contains conway.tdsl, a
valid Conway example that demonstrates reusable patterns, fills, rotations,
flips, and individual cells. The tracked models directory does not currently
contain separate models demonstrating the validation diagnostics. The
assignment asks for examples that trigger all implemented validation checks;
add those demonstration models before submitting the runtime workspace.

7. HOW TO RUN

1. Open GoLMeta as the meta workspace in the provided Eclipse/Xtext installation.
2. Run GoLMeta/gol.tasks/src/gol/tasks/GenerateGoLDSL.mwe2 as an MWE2 Workflow
   if the Xtext language artifacts need to be regenerated.
3. Launch the runtime Eclipse application from the meta workspace.
4. In the runtime Eclipse instance, open the short.life project and edit or
   create a .tdsl model in its models directory.
5. Save the model and allow the project to build. The generated
   src-gen/GameOfLife/RulesOfLife.java is then used by short.life.
6. Run GameOfLife as a Java Application. Use Game > Reset to restore the
   model's initial cells, then Game > Play to start the simulation.

For submission, clean and export the meta and runtime workspaces as separate
archives, and include this readme.txt, following the detailed Canvas
instructions.
