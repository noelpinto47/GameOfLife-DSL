package gol.tasks.util

import java.util.LinkedHashSet
import java.util.List
import java.util.Set
import java.util.TreeSet
import gol.tasks.goLDSL.Cells
import gol.tasks.goLDSL.Condition
import gol.tasks.goLDSL.Fill
import gol.tasks.goLDSL.Game
import gol.tasks.goLDSL.Grid
import gol.tasks.goLDSL.Pattern
import gol.tasks.goLDSL.PatternPlacement
import gol.tasks.goLDSL.Rule
import gol.tasks.goLDSL.RuleKind
import gol.tasks.goLDSL.RuleSet

/**
 * The meaning of a Game of Life model, shared by the validator, the generator and the quick fixes.
 * Use it with "import static extension org.gol.util.GameOfLifeExtensions.*".
 */
class GoLDSLExtensions {
	
	public static val GRID_WIDTH = 40
	public static val GRID_HEIGHT = 30
	public static val CELL_SIZE = 10

	/** A cell has at most 8 neighbours. */
	public static val MAX_NEIGHBOURS = 8

	/** Characters that draw a live cell in a pattern. */
	public static val ALIVE_CHARACTERS = 'O#*'

	/** Characters that draw a dead cell in a pattern. */
	public static val DEAD_CHARACTERS = '.- '

	/** Rotations a pattern can have, in degrees clockwise. */
	public static val VALID_ROTATIONS = #[0, 90, 180, 270]

	// rules

	/** Whether the condition holds for a cell with {@code n} live neighbours. */
	def static boolean holdsFor(Condition condition, int n) {
		val count = condition.count
		switch condition.operator {
			case LESS: n < count
			case AT_MOST: n <= count
			case EQUAL: n == count
			case NOT_EQUAL: n != count
			case AT_LEAST: n >= count
			case GREATER: n > count
			default: false
		}
	}

	/** The neighbour counts (0 to 8) for which the condition holds, in ascending order. */
	def static Set<Integer> matchingCounts(Condition condition) {
		new TreeSet((0 .. MAX_NEIGHBOURS).filter[condition.holdsFor(it)].toList)
	}

	/** The neighbour counts for which at least one condition of the rule holds. */
	def static Set<Integer> matchingCounts(Rule rule) {
		new TreeSet(rule.conditions.flatMap[matchingCounts].toList)
	}

	/** The neighbour counts for which at least one rule of the given kind applies. */
	def static Set<Integer> countsFor(RuleSet ruleSet, RuleKind kind) {
		new TreeSet(ruleSet.rulesOf(kind).flatMap[matchingCounts].toList)
	}

	def static Iterable<Rule> rulesOf(RuleSet ruleSet, RuleKind kind) {
		ruleSet.rules.filter[it.kind == kind]
	}

	/** Whether a dead cell with {@code n} live neighbours comes alive. */
	def static boolean isBorn(RuleSet ruleSet, int n) {
		ruleSet.countsFor(RuleKind.BORN).contains(n)
	}

	/**
	 * Whether a live cell with {@code n} live neighbours stays alive: a matching 'die' rule always kills it;
	 * otherwise it must match a 'survive' rule, unless the model has no 'survive' rules at all.
	 */
	def static boolean survives(RuleSet ruleSet, int n) {
		if (ruleSet.countsFor(RuleKind.DIE).contains(n))
			return false
		ruleSet.rulesOf(RuleKind.SURVIVE).empty || ruleSet.countsFor(RuleKind.SURVIVE).contains(n)
	}

	/** "3", "2 or 3", "0, 1 or 4" */
	def static String describe(Iterable<Integer> counts) {
		val list = counts.toList
		if (list.size <= 1)
			list.join
		else
			list.take(list.size - 1).join(', ') + ' or ' + list.last
	}

	// patterns

	def static boolean isAliveCharacter(char c) {
		ALIVE_CHARACTERS.indexOf(c) >= 0
	}

	def static boolean isDeadCharacter(char c) {
		DEAD_CHARACTERS.indexOf(c) >= 0
	}

	def static int width(Pattern pattern) {
		pattern.rows.map[length].fold(0)[a, b|Math.max(a, b)]
	}

	def static int height(Pattern pattern) {
		pattern.rows.size
	}

	/** The live cells of a pattern, relative to its top-left corner. */
	def static List<Cell> patternCells(Pattern pattern) {
		val cells = newArrayList
		pattern.rows.forEach [ row, y |
			for (x : 0 ..< row.length)
				if (row.charAt(x).isAliveCharacter)
					cells += new Cell(x, y)
		]
		cells
	}

	// placements

	/** The live cells a placement sets on the board. */
	def static dispatch List<Cell> liveCells(Cells cells) {
		cells.cells.map[new Cell(x, y)].toList
	}

	def static dispatch List<Cell> liveCells(Fill fill) {
		val result = newArrayList
		if (fill.from === null || fill.to === null)
			return result
		for (y : Math.min(fill.from.y, fill.to.y) .. Math.max(fill.from.y, fill.to.y))
			for (x : Math.min(fill.from.x, fill.to.x) .. Math.max(fill.from.x, fill.to.x))
				result += new Cell(x, y)
		result
	}

	def static dispatch List<Cell> liveCells(PatternPlacement placement) {
		val pattern = placement.pattern
		if (pattern === null || pattern.eIsProxy || placement.position === null)
			return emptyList
		pattern.patternCells
			.map[placement.transform(it)]
			.map[new Cell(placement.position.x + x, placement.position.y + y)]
			.toList
	}

	/**
	 * Mirrors a pattern cell left-to-right (if 'flipped') and then rotates it clockwise,
	 * keeping the top-left corner of the pattern's bounding box at (0, 0).
	 */
	def static Cell transform(PatternPlacement placement, Cell cell) {
		val width = placement.pattern.width
		val height = placement.pattern.height
		val x = if (placement.flipped) width - 1 - cell.x else cell.x
		val y = cell.y
		switch placement.rotation {
			case 90: new Cell(height - 1 - y, x)
			case 180: new Cell(width - 1 - x, height - 1 - y)
			case 270: new Cell(y, width - 1 - x)
			default: new Cell(x, y)
		}
	}

	// board

	def static boolean contains(Grid grid, Cell cell) {
		cell.x >= 0 && cell.x < grid.width && cell.y >= 0 && cell.y < grid.height
	}

	/** All cells that are alive at the start, in the order they are placed. */
	def static Set<Cell> initialCells(Game game) {
		val cells = new LinkedHashSet<Cell>
		game.start?.placements?.forEach[cells += liveCells]
		cells
	}

	/** The live cells of the initial grid that lie on the board. */
	def static Set<Cell> initialCellsOnBoard(Game game) {
		new LinkedHashSet(game.initialCells.filter[game.grid.contains(it)].toList)
	}

	/** The initial grid as text: one string per row, 'O' for alive and '.' for dead. */
	def static List<String> initialRows(Game game) {
		val alive = game.initialCellsOnBoard
		return (0 ..< game.grid.height).map [ y |
			(0 ..< game.grid.width).map[x|if (alive.contains(new Cell(x, y))) 'O' else '.'].join
		].toList
	}

	/** Width and height the grid needs so that every initial live cell fits on it. */
	def static Cell requiredGridSize(Game game) {
		val cells = game.initialCells
		new Cell(
			Math.max(game.grid.width, cells.map[x + 1].fold(0)[a, b|Math.max(a, b)]),
			Math.max(game.grid.height, cells.map[y + 1].fold(0)[a, b|Math.max(a, b)])
		)
	}
}
