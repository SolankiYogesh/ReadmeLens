import SwiftUI

/// A GFM table.
///
/// Laid out by `TableLayout` so columns size to their content, and wrapped in a
/// horizontal ScrollView so a wide table scrolls itself instead of forcing the
/// whole document to scroll sideways.
struct MarkdownTableView: View {
    let model: TableModel
    @Environment(\.theme) private var theme
    @Environment(\.isPrinting) private var isPrinting
    @Environment(\.typography) private var typography

    /// Width of the space the table sits in, not of the table itself: inside a
    /// horizontal ScrollView the content is proposed no width at all, so this
    /// is the only way to know how much room there is to stretch into.
    @State private var viewportWidth: CGFloat = 0

    private var columnCount: Int {
        max(model.header.count, model.rows.map(\.count).max() ?? 0)
    }

    /// Header first, then the body rows — the order the layout walks cells in.
    private var allRows: [[InlineText]] {
        (model.hasHeader ? [model.header] : []) + model.rows
    }

    var body: some View {
        Group {
            if isPrinting {
                table
            } else {
                ScrollView(.horizontal, showsIndicators: false) { table }
            }
        }
        .background(
            GeometryReader { proxy in
                Color.clear.preference(key: TableViewportWidthKey.self, value: proxy.size.width)
            }
        )
        .onPreferenceChange(TableViewportWidthKey.self) { width in
            viewportWidth = width
        }
    }

    private var table: some View {
        TableLayout(
            columnCount: columnCount,
            maxCellWidth: maxCellWidth,
            available: viewportWidth,
            canShrink: isPrinting
        ) {
            ForEach(Array(allRows.enumerated()), id: \.offset) { rowIndex, row in
                ForEach(0..<columnCount, id: \.self) { column in
                    cell(text(row, column), row: rowIndex, column: column)
                }
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(theme.border, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func text(_ cells: [InlineText], _ column: Int) -> InlineText {
        column < cells.count ? cells[column] : .empty
    }

    private func alignment(_ column: Int) -> Alignment {
        guard column < model.alignments.count else { return .topLeading }
        switch model.alignments[column] {
        case .center:   return .top
        case .trailing: return .topTrailing
        case .leading:  return .topLeading
        }
    }

    /// Widest a single column may get before its text starts wrapping.
    ///
    /// The horizontal ScrollView proposes unbounded width, so without a cap a
    /// cell holding a paragraph lays out as one very long line — which makes
    /// the table both unreadable and expensive, since every cell is measured to
    /// negotiate column widths. Capping is what GitHub does too.
    private var maxCellWidth: CGFloat { typography.body * 26 }

    private func cell(_ inline: InlineText, row: Int, column: Int) -> some View {
        let isHeader = model.hasHeader && row == 0
        let bodyRow = model.hasHeader ? row - 1 : row
        let background: Color = isHeader
            ? theme.tableHeaderBg
            : (bodyRow.isMultiple(of: 2) ? .clear : theme.tableStripe)

        return StyledText(
            inline: inline,
            size: typography.body * 0.95,
            weight: isHeader ? .semibold : .regular
        )
        .padding(.horizontal, 13)
        .padding(.vertical, 8)
        // The layout hands every cell in a row the row's full height, so the
        // stripe and the rule below fill it even where the text is short.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment(column))
        .background(background)
        .overlay(alignment: .top) {
            if row > 0 { theme.border.frame(height: 1) }
        }
    }
}

private struct TableViewportWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Places table cells in a grid of content-sized columns.
///
/// SwiftUI's `Grid` cannot do this correctly for wrapping text: it settles a
/// column's width *after* asking cells how tall they are, so a cell that ends
/// up narrower than it was measured at needs more lines than the row was given
/// and spills over the rows below it. Measuring here — natural widths first,
/// then heights at the width each cell will actually be placed at — is what
/// keeps the text from overlapping.
private struct TableLayout: Layout {
    let columnCount: Int
    let maxCellWidth: CGFloat
    /// Room the table has to stretch into; 0 when it is not known yet.
    let available: CGFloat
    /// Print has no scroll view to overflow into, so columns shrink to the page.
    let canShrink: Bool

    struct Cache {
        var available: CGFloat?
        var widths: [CGFloat] = []
        var heights: [CGFloat] = []
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    func updateCache(_ cache: inout Cache, subviews: Subviews) { cache = Cache() }

    func sizeThatFits(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache
    ) -> CGSize {
        let metrics = metrics(proposal: proposal, subviews: subviews, cache: &cache)
        return CGSize(
            width: metrics.widths.reduce(0, +),
            height: metrics.heights.reduce(0, +)
        )
    }

    func placeSubviews(
        in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache
    ) {
        let metrics = metrics(proposal: proposal, subviews: subviews, cache: &cache)
        var y = bounds.minY

        for row in 0..<metrics.heights.count {
            var x = bounds.minX
            for column in 0..<columnCount {
                let index = row * columnCount + column
                guard index < subviews.count else { break }
                subviews[index].place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(
                        width: metrics.widths[column], height: metrics.heights[row]
                    )
                )
                x += metrics.widths[column]
            }
            y += metrics.heights[row]
        }
    }

    private func metrics(
        proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache
    ) -> (widths: [CGFloat], heights: [CGFloat]) {
        let room = room(for: proposal)
        if cache.available == room { return (cache.widths, cache.heights) }

        let widths = columnWidths(subviews: subviews, room: room)
        let rowCount = (subviews.count + columnCount - 1) / max(1, columnCount)
        var heights = [CGFloat](repeating: 0, count: rowCount)
        for (index, subview) in subviews.enumerated() {
            let row = index / columnCount
            let column = index % columnCount
            let size = subview.sizeThatFits(
                ProposedViewSize(width: widths[column], height: nil)
            )
            heights[row] = max(heights[row], size.height)
        }

        cache.available = room
        cache.widths = widths
        cache.heights = heights
        return (widths, heights)
    }

    private func room(for proposal: ProposedViewSize) -> CGFloat {
        if available > 0 { return available }
        guard let width = proposal.width, width.isFinite, width > 0 else { return 0 }
        return width
    }

    private func columnWidths(subviews: Subviews, room: CGFloat) -> [CGFloat] {
        guard columnCount > 0 else { return [] }

        // Natural width is what the cell wants on one unwrapped line, capped so
        // one prose-heavy column cannot run away with the whole table.
        var widths = [CGFloat](repeating: 0, count: columnCount)
        for (index, subview) in subviews.enumerated() {
            let column = index % columnCount
            let natural = subview.sizeThatFits(.unspecified).width
            widths[column] = max(widths[column], min(natural, maxCellWidth))
        }

        let total = widths.reduce(0, +)
        guard room > 0, total > 0 else { return widths }
        // Grow into spare room, and shrink only where there is nowhere to
        // scroll — otherwise a wide table keeps its widths and scrolls.
        if total < room || canShrink {
            let scale = room / total
            widths = widths.map { $0 * scale }
        }
        return widths
    }
}
