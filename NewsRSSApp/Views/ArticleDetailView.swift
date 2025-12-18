import SwiftUI
import SafariServices

struct ArticleDetailView: View {
    let article: Article
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if let url = article.link {
                    SafariWebView(url: url)
                        .edgesIgnoringSafeArea(.bottom)
                } else {
                    VStack(spacing: 16) {
                        Text(article.title)
                            .font(.title2.bold())
                            .multilineTextAlignment(.leading)

                        if !article.summary.isEmpty {
                            Text(article.summary)
                                .font(.body)
                        } else {
                            Text("该文章没有提供摘要或链接。")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(article.source ?? "详情")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }
}

// 使用 UIKit 的 SFSafariViewController 嵌入网页
struct SafariWebView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}


