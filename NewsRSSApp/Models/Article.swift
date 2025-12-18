import Foundation

struct Article: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let summary: String
    let link: URL?
    let pubDate: Date?
    let source: String?
}


