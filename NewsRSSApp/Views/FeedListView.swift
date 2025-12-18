import SwiftUI

struct FeedListView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var selectedArticle: Article?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.articles.isEmpty {
                    ProgressView("正在加载 RSS...")
                } else if let message = viewModel.errorMessage, viewModel.articles.isEmpty {
                    VStack(spacing: 12) {
                        Text("加载失败")
                            .font(.headline)
                        Text(message)
                            .foregroundStyle(.secondary)
                        Button("重试") {
                            Task { await viewModel.loadFeed() }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                } else {
                    List(viewModel.articles) { article in
                        Button {
                            selectedArticle = article
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(article.title)
                                    .font(.headline)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)

                                if !article.summary.isEmpty {
                                    Text(article.summary)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(3)
                                }

                                HStack(spacing: 8) {
                                    if let source = article.source {
                                        Text(source)
                                    }
                                    if let date = article.pubDate {
                                        Text(date, style: .date)
                                    }
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("RSS 新闻")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Button {
                            Task { await viewModel.loadFeed() }
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                }
            }
            .task {
                await viewModel.loadFeed()
            }
            .sheet(item: $selectedArticle) { article in
                ArticleDetailView(article: article)
            }
        }
    }
}

struct FeedListView_Previews: PreviewProvider {
    static var previews: some View {
        FeedListView()
    }
}


