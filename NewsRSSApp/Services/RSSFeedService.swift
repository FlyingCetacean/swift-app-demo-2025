import Foundation

enum RSSFeedError: Error {
    case invalidResponse
    case network(Error)
    case parsing(Error)
}

protocol RSSFeedServiceType {
    func loadFeed(from url: URL) async throws -> [Article]
}

final class RSSFeedService: NSObject, RSSFeedServiceType {
    private var currentItems: [Article] = []
    private var currentTitle: String = ""
    private var currentDescription: String = ""
    private var currentLink: String = ""
    private var currentPubDate: String = ""
    private var currentElement: String = ""
    private var sourceTitle: String = ""

    private var parsingError: Error?

    func loadFeed(from url: URL) async throws -> [Article] {
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                throw RSSFeedError.invalidResponse
            }
            return try parse(data: data)
        } catch {
            throw RSSFeedError.network(error)
        }
    }

    private func parse(data: Data) throws -> [Article] {
        currentItems = []
        currentTitle = ""
        currentDescription = ""
        currentLink = ""
        currentPubDate = ""
        currentElement = ""
        sourceTitle = ""
        parsingError = nil

        let parser = XMLParser(data: data)
        parser.delegate = self

        let success = parser.parse()
        if let error = parsingError {
            throw RSSFeedError.parsing(error)
        }
        if !success {
            throw RSSFeedError.parsing(parser.parserError ?? NSError(domain: "RSSParser", code: -1))
        }

        return currentItems
    }
}

extension RSSFeedService: XMLParserDelegate {
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes attributeDict: [String : String] = [:]) {
        currentElement = elementName

        if elementName == "item" {
            currentTitle = ""
            currentDescription = ""
            currentLink = ""
            currentPubDate = ""
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        switch currentElement {
        case "title":
            if sourceTitle.isEmpty {
                sourceTitle += trimmed
            } else {
                currentTitle += trimmed
            }
        case "description":
            currentDescription += trimmed
        case "link":
            currentLink += trimmed
        case "pubDate":
            currentPubDate += trimmed
        default:
            break
        }
    }

    func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
        if elementName == "item" {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
            let date = formatter.date(from: currentPubDate)

            let article = Article(
                title: currentTitle.isEmpty ? "无标题" : currentTitle,
                summary: currentDescription,
                link: URL(string: currentLink),
                pubDate: date,
                source: sourceTitle.isEmpty ? nil : sourceTitle
            )
            currentItems.append(article)
        }
    }

    func parser(_ parser: XMLParser, parseErrorOccurred parseError: Error) {
        parsingError = parseError
    }
}


