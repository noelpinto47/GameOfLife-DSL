package gol.tasks.util

import org.eclipse.xtend.lib.annotations.Data

/**
 * A position on the board: x is the column and y is the row, (0, 0) is the top-left cell.
 */
@Data
class Cell {
	int x
	int y

	def String label() '''(«x», «y»)'''
}
