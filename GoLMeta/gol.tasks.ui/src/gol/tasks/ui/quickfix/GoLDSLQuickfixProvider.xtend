package gol.tasks.ui.quickfix

import gol.tasks.goLDSL.Game
import gol.tasks.goLDSL.Grid
import gol.tasks.validation.GoLDSLValidator
import org.eclipse.xtext.EcoreUtil2
import org.eclipse.xtext.ui.editor.quickfix.DefaultQuickfixProvider
import org.eclipse.xtext.ui.editor.quickfix.Fix
import org.eclipse.xtext.ui.editor.quickfix.IssueResolutionAcceptor
import org.eclipse.xtext.validation.Issue

class GoLDSLQuickfixProvider extends DefaultQuickfixProvider {

	// replaces the bad rotation with the nearest valid one (passed as issue data)
	@Fix(GoLDSLValidator.INVALID_ROTATION)
	def fixRotation(Issue issue, IssueResolutionAcceptor acceptor) {
		val nearest = issue.data.head
		acceptor.accept(issue, 'Change rotation to ' + nearest, 'Use the nearest valid rotation.', null) [ element, context |
			context.xtextDocument.replace(issue.offset, issue.length, nearest)
		]
	}

	// enlarges the grid so the placement fits (width/height passed as issue data)
	@Fix(GoLDSLValidator.OUTSIDE_GRID)
	def enlargeGrid(Issue issue, IssueResolutionAcceptor acceptor) {
		val w = Integer.parseInt(issue.data.get(0))
		val h = Integer.parseInt(issue.data.get(1))
		acceptor.accept(issue, 'Enlarge grid to ' + w + ' x ' + h, 'Make the grid big enough for this placement.', null) [ element, context |
			val grid = EcoreUtil2.getContainerOfType(element, Game).grid
			grid.width = Math.max(grid.width, w)
			grid.height = Math.max(grid.height, h)
		]
	}

	// shrinks an oversized grid to the maximum that fits on screen
	@Fix(GoLDSLValidator.GRID_TOO_LARGE)
	def shrinkGrid(Issue issue, IssueResolutionAcceptor acceptor) {
		acceptor.accept(issue, 'Shrink grid to maximum size', 'Limit the grid to the screen-friendly maximum.', null) [ element, context |
			val grid = element as Grid
			grid.width = Math.min(grid.width, GoLDSLValidator.MAX_WIDTH)
			grid.height = Math.min(grid.height, GoLDSLValidator.MAX_HEIGHT)
		]
	}
}