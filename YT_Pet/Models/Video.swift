import UIKit

struct Video {
    var id: String
    var title: String
    var subtitle: String?
    var thumbnailImage: UIImage
    var videoURL: String
    var authorID: String
    var isShort: Bool
    var date: Date
    var views: Int
    var likes: Int
    var dislikes: Int
    var comments: [Comment]
    var categories: [Category]

    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        thumbnailImage: UIImage,
        isShort: Bool,
        authorID: String,
        videoURL: String,
        viewsCount: Int = 0,
        category: [Category]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.thumbnailImage = thumbnailImage
        self.videoURL = videoURL
        self.isShort = isShort
        self.authorID = authorID
        self.date = Date()
        self.views = 0
        self.likes = 0
        self.dislikes = 0
        self.comments = []
        self.views = viewsCount
        self.categories = category
    }
}


