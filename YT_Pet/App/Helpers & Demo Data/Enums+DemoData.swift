enum Category {
    case all, mixes, music, graphic, movies, letsPlays
    
    static let allCases: [Category] = [.all, .mixes, .music, .graphic, .movies, .letsPlays]
    
    var title: String {
        switch self {
            
        case .all:
            "All"
        case .mixes:
            "Mixes"
        case .music:
            "Music"
        case .graphic:
            "Graphic"
        case .movies:
            "Movies"
        case .letsPlays:
            "Let's Plays"
        }
    }
}

let defaultUsers: [User] = [
    .init(
        id: "author1",
        name: "Author 1",
        email: "author1@gmail.com",
        profileImage: nil,
        videoIDs: [
            "video1",
            "short1"
        ]
    ),
    .init(
        id: "author2",
        name: "Author 2",
        email: "author2@gmail.com",
        profileImage: nil,
        videoIDs: [
            "video2",
            "short2"
        ]
    ),
    .init(
        id: "author3",
        name: "Author 3",
        email: "author3@gmail.com",
        profileImage: nil,
        videoIDs: [
            "video3",
            "short3"
        ]
    ),
    .init(
        id: "author4",
        name: "Author 4",
        email: "author4@gmail.com",
        profileImage: nil,
        videoIDs: [
            "video4",
            "short4"
        ]
    ),
]

let defaultVideos: [Video] = [
    // default videos
    .init(
        id: "video1",
        title: "This is video 1",
        thumbnailImage: .video1Thumbnail,
        isShort: false,
        authorID: "author1",
        videoURL: "video1.mp4",
        viewsCount: 120020243,
        category: [.mixes, .graphic]
    ),
    .init(
        id: "video2",
        title: "This is video 2",
        thumbnailImage: .video2Thumbnail,
        isShort: false,
        authorID: "author2",
        videoURL: "video2.mp4",
        viewsCount: 123,
        category: [.graphic]
    ),
    .init(
        id: "video3",
        title: "This is video 3",
        thumbnailImage: .video3Thumbnail,
        isShort: false,
        authorID: "author3",
        videoURL: "video3.mp4",
        viewsCount: 432542,
        category: [.letsPlays]
    ),
    .init(
        id: "video4",
        title: "This is video 4",
        thumbnailImage: .video4Thumbnail,
        isShort: false,
        authorID: "author4",
        videoURL: "video4.mp4",
        category: [.movies]
    ),
    
    
    // default shorts
    
    .init(
        id: "short1",
        title: "This is short 1",
        thumbnailImage: .short1Thumbnail,
        isShort: true,
        authorID: "author1",
        videoURL: "short1.mp4",
        category: [.music]
    ),
    .init(
        id: "short2",
        title: "this is short 2",
        thumbnailImage: .short2Thumbnail,
        isShort: true,
        authorID: "author2",
        videoURL: "short2.mp4",
        category: [.letsPlays]
    ),
    .init(
        id: "short3",
        title: "this is short 3",
        thumbnailImage: .short3Thumbnail,
        isShort: true,
        authorID: "author3",
        videoURL: "short3.mp4",
        category: [.music]
    ),
    .init(
        id: "short4",
        title: "this is short 4",
        thumbnailImage: .short4Thumbnail,
        isShort: true,
        authorID: "author4",
        videoURL: "short4.mp4",
        category: [.mixes]
    ),
]
