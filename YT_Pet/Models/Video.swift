import Foundation

struct Video {
    var id: UUID
    var title: String
    var subtitle: String?
    var video: Data
    var views: Int
    var likes: Int
    var dislikes: Int
    var comments: [Comment]
}

struct Comment {
    var id: UUID
    var videoId: UUID
    var author: String
    var content: String
    var likesCount: Int
    var dislikesCount: Int
}

