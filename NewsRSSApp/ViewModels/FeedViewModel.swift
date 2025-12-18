import Foundation

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var articles: [Article] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service: RSSFeedServiceType

    // 默认 RSS 地址：你可以根据需要修改
    @Published var feedURLString: String = "https://www.apple.com/newsroom/rss-feed.rss"

    init(service: RSSFeedServiceType = RSSFeedService()) {
        self.service = service
    }

    func loadFeed() async {
        guard let url = URL(string: feedURLString) else {
            errorMessage = "RSS 地址无效"
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            let result = try await service.loadFeed(from: url)
            self.articles = result
        } catch {
            if let rssError = error as? RSSFeedError {
                switch rssError {
                case .invalidResponse:
                    errorMessage = "服务器返回无效响应"
                case .network(let underlying):
                    errorMessage = "网络错误：\(underlying.localizedDescription)"
                case .parsing:
                    errorMessage = "解析 RSS 出错"
                }
            } else {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}


