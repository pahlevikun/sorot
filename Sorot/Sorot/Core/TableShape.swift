import CoreGraphics
import Foundation

struct TextObservation: Equatable {
    var text: String
    var box: CGRect
}

enum TableShape {
    private static let rowBand: CGFloat = 0.012
    private static let columnMerge: CGFloat = 0.02

    static func table(from observations: [TextObservation]) -> [[String]] {
        guard !observations.isEmpty else { return [] }

        var rowBuckets: [[TextObservation]] = []
        let sortedByY = observations.sorted { midY($0) > midY($1) }

        for observation in sortedByY {
            if let index = rowBuckets.firstIndex(where: { rowsOverlap($0[0], observation) }) {
                rowBuckets[index].append(observation)
            } else {
                rowBuckets.append([observation])
            }
        }

        let columnCenters = clusterColumns(observations)
        let width = columnCenters.count

        return rowBuckets.map { row in
            var cells = Array(repeating: "", count: width)
            for observation in row {
                let column = nearestColumn(observation, centers: columnCenters)
                if column < width {
                    cells[column] = observation.text
                }
            }
            return cells
        }
    }

    static func tsv(_ rows: [[String]]) -> String {
        rows.map { $0.joined(separator: "\t") }.joined(separator: "\n")
    }

    static func csv(_ rows: [[String]]) -> String {
        rows.map { row in
            row.map { cell in
                if cell.contains(",") || cell.contains("\"") {
                    return "\"\(cell.replacingOccurrences(of: "\"", with: "\"\""))\""
                }
                return cell
            }.joined(separator: ",")
        }.joined(separator: "\n")
    }

    private static func midY(_ observation: TextObservation) -> CGFloat {
        observation.box.midY
    }

    private static func rowsOverlap(_ lhs: TextObservation, _ rhs: TextObservation) -> Bool {
        abs(midY(lhs) - midY(rhs)) < rowBand
    }

    private static func clusterColumns(_ observations: [TextObservation]) -> [CGFloat] {
        let positions = observations.map { $0.box.minX }.sorted()
        var clusters: [CGFloat] = []
        for position in positions {
            if let last = clusters.last, abs(position - last) <= columnMerge {
                clusters[clusters.count - 1] = (last + position) / 2
            } else {
                clusters.append(position)
            }
        }
        return clusters
    }

    private static func nearestColumn(_ observation: TextObservation, centers: [CGFloat]) -> Int {
        let position = observation.box.minX
        var best = 0
        var bestDistance = CGFloat.greatestFiniteMagnitude
        for (index, center) in centers.enumerated() {
            let distance = abs(position - center)
            if distance < bestDistance {
                bestDistance = distance
                best = index
            }
        }
        return best
    }
}
