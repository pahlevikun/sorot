import Foundation

enum TableTools {
    static func tsv(from observations: [TextObservation]) -> String {
        TableShape.tsv(TableShape.table(from: observations))
    }

    static func csv(from observations: [TextObservation]) -> String {
        TableShape.csv(TableShape.table(from: observations))
    }
}
