## Swift RSS 新闻 App Demo

这是一个使用 **SwiftUI** 编写的基础新闻浏览 App 框架，支持通过 **RSS** 源加载新闻列表，并在内嵌浏览器中查看详情。

### 目录结构

- **NewsRSSApp/NewsRSSApp.swift**：应用入口，`@main` 的 SwiftUI `App`。
- **NewsRSSApp/Models/Article.swift**：新闻数据模型。
- **NewsRSSApp/Services/RSSFeedService.swift**：负责网络请求与 RSS(XML) 解析的服务。
- **NewsRSSApp/ViewModels/FeedViewModel.swift**：业务逻辑与状态管理（加载、错误、列表数据）。
- **NewsRSSApp/Views/FeedListView.swift**：RSS 新闻列表页。
- **NewsRSSApp/Views/ArticleDetailView.swift**：新闻详情页，使用 `SFSafariViewController` 打开原文链接。

### 使用方式（在 Xcode 中）

1. 在 Xcode 中新建一个 **iOS App (SwiftUI)** 工程，项目名可以叫 `NewsRSSApp`。
2. 将本仓库中的 `NewsRSSApp` 目录整体拷贝到你的 Xcode 工程目录下。
3. 在 Xcode 中把这些 Swift 文件添加到工程（Add Files to “YourProject”）。
4. 确保 `@main` 的入口使用这里的 `NewsRSSApp`（如有重复的 `App` 结构体可以删掉原来的）。
5. 运行到模拟器或真机。

默认使用的示例 RSS 地址是 Apple Newsroom：

- 在 `FeedViewModel` 中的 `feedURLString` 可以替换成你自己的 RSS 地址。

### 后续可以扩展的方向

- **多 RSS 源管理**：支持添加/删除多个 RSS 源，并在 Tab 或菜单中切换。
- **离线缓存**：将已加载的文章缓存到本地（例如使用 Core Data 或 SQLite）。
- **搜索与分类**：按关键词搜索新闻、按分类/来源筛选。
- **通知/定时刷新**：后台定时刷新最新新闻，提供本地推送提醒。

本项目目前是一个“干净的基础框架”，方便你在此之上继续迭代 UI、功能和架构。
