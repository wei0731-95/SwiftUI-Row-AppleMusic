import SwiftUI

// MARK: - 資料型別

/// 一首歌
struct Song: Identifiable, Hashable {
    let id: Int
    let trackNumber: Int
    let title: String
    let artist: String
    /// 歌曲長度（秒）
    let duration: Int
    /// iTunes 提供的 30 秒試聽網址
    let previewURL: String
    let albumID: Int
    let albumTitle: String
    /// 專輯封面圖片名稱（Assets）
    let cover: String

    /// 例如 4:29
    var durationText: String {
        String(format: "%d:%02d", duration / 60, duration % 60)
    }

    var album: Album? { MusicData.album(id: albumID) }
}

/// 一張專輯
struct Album: Identifiable, Hashable {
    let id: Int
    let title: String
    let artist: String
    let cover: String
    let genre: String
    /// yyyy-MM-dd
    let releaseDate: String
    let copyright: String
    let songs: [Song]

    var year: String { String(releaseDate.prefix(4)) }

    /// 例如 2003年7月31日
    var releaseDateText: String {
        let parts = releaseDate.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return releaseDate }
        return "\(parts[0])年\(parts[1])月\(parts[2])日"
    }

    var totalMinutes: Int { songs.reduce(0) { $0 + $1.duration } / 60 }

    /// 例如 11 首歌曲，48 分鐘
    var summaryText: String { "\(songs.count) 首歌曲，\(totalMinutes) 分鐘" }
}

/// 歌手
struct Artist: Identifiable, Hashable {
    let name: String
    let albums: [Album]
    var id: String { name }
    /// 用最新一張專輯當歌手代表圖
    var cover: String { albums.max { $0.releaseDate < $1.releaseDate }?.cover ?? "" }
    var songCount: Int { albums.reduce(0) { $0 + $1.songs.count } }
}

extension MusicData {
    static let artistNames = ["周興哲", "周杰倫", "林俊傑"]

    static let artists: [Artist] = artistNames.map { name in
        Artist(name: name, albums: albums.filter { $0.artist == name }
            .sorted { $0.releaseDate > $1.releaseDate })
    }

    static let allSongs: [Song] = albums.flatMap(\.songs)

    private static let albumsByID = Dictionary(uniqueKeysWithValues: albums.map { ($0.id, $0) })

    static func album(id: Int) -> Album? { albumsByID[id] }

    /// 每位歌手挑幾首代表作，做成「熱門歌曲」
    static let hotSongs: [Song] = {
        let titles = ["晴天", "七里香", "江南", "可惜沒如果", "以後別做朋友", "如果雨之後",
                      "簡單愛", "曹操", "學著愛", "東風破", "黑鍵", "幾乎是愛情"]
        return titles.compactMap { t in allSongs.first { $0.title == t } }
    }()
}

extension Color {
    /// 音樂 App 的招牌紅
    static let musicRed = Color(red: 0.98, green: 0.176, blue: 0.282)
}

// MARK: - 資料庫狀態（刪除、喜愛）

@Observable
final class MusicLibrary {
    var songs: [Song] = MusicData.allSongs
    var favorites: Set<Int> = []

    func isFavorite(_ song: Song) -> Bool { favorites.contains(song.id) }

    func toggleFavorite(_ song: Song) {
        if favorites.contains(song.id) {
            favorites.remove(song.id)
        } else {
            favorites.insert(song.id)
        }
    }

    func delete(_ song: Song) {
        songs.removeAll { $0.id == song.id }
        favorites.remove(song.id)
    }

    /// 依專輯歌手分組
    func songs(by artist: String) -> [Song] {
        songs.filter { $0.album?.artist == artist }
    }

    func reset() {
        songs = MusicData.allSongs
    }
}
