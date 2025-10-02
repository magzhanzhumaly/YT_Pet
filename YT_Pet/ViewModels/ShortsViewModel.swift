import Foundation
import Combine

final class ShortsViewModel {
    @Published var video: Video
    init(video: Video) { self.video = video }
}
