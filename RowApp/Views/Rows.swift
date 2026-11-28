import SwiftUI

// MARK: - 封面圖

struct ArtworkView: View {
    let name: String
    var size: CGFloat
    var cornerRadius: CGFloat = 8

    var body: some View {
        Image(name)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(.primary.opacity(0.08), lineWidth: 0.5)
            }
    }
}

// MARK: - 專輯頁的歌曲 row（曲序｜歌名｜⋯）

struct SongRow: View {
    let song: Song
    /// 專輯歌手；歌曲歌手不同（合唱）時才在歌名下方顯示
    var albumArtist: String = ""
    var isPlaying = false
    var isFavorite = false
    var showsDivider = true
    var onToggleFavorite: (() -> Void)? = nil
    var onShowDetail: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Group {
                    if isPlaying {
                        Image(systemName: "waveform")
                            .symbolEffect(.variableColor.iterative, options: .repeating)
                            .foregroundStyle(Color.musicRed)
                    } else {
                        Text("\(song.trackNumber)")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.body.monospacedDigit())
                .frame(width: 22)

                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .foregroundStyle(isPlaying ? Color.musicRed : .primary)
                        .lineLimit(1)
                    if !albumArtist.isEmpty && song.artist != albumArtist {
                        Text(song.artist)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 8)

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.musicRed)
                }

                Menu {
                    Button(isFavorite ? "取消喜愛" : "喜愛",
                           systemImage: isFavorite ? "star.slash" : "star") {
                        onToggleFavorite?()
                    }
                    Button("歌曲詳細資訊", systemImage: "info.circle") {
                        onShowDetail?()
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(.primary)
                        .frame(width: 30, height: 30)
                        .contentShape(Rectangle())
                }
                .tint(.primary)
            }
            .padding(.vertical, 10)

            if showsDivider {
                Divider().padding(.leading, 36)
            }
        }
        .contentShape(Rectangle())
    }
}

// MARK: - 有封面的歌曲 row（封面｜歌名／歌手｜⋯）

struct CompactSongRow: View {
    let song: Song
    var subtitle: String? = nil
    var isPlaying = false
    var isFavorite = false
    var showsDivider = true

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(name: song.cover, size: 48, cornerRadius: 6)
                .overlay {
                    if isPlaying {
                        RoundedRectangle(cornerRadius: 6).fill(.black.opacity(0.35))
                        Image(systemName: "waveform")
                            .symbolEffect(.variableColor.iterative, options: .repeating)
                            .foregroundStyle(.white)
                    }
                }

            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(song.title)
                        .foregroundStyle(isPlaying ? Color.musicRed : .primary)
                        .lineLimit(1)
                    Text(subtitle ?? song.artist)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                if isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.musicRed)
                }
                Image(systemName: "ellipsis")
                    .foregroundStyle(.secondary)
            }
            .frame(maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                if showsDivider {
                    Divider().offset(y: 4)
                }
            }
        }
        .frame(height: 56)
        .contentShape(Rectangle())
    }
}

// MARK: - 專輯卡片（封面＋專輯名＋年份）

struct AlbumCard: View {
    let album: Album
    var size: CGFloat = 160
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ArtworkView(name: album.cover, size: size, cornerRadius: 10)
                .shadow(color: .black.opacity(0.12), radius: 6, y: 3)
                .padding(.bottom, 4)
            Text(album.title)
                .font(.subheadline)
                .foregroundStyle(.primary)
                .lineLimit(1)
            Text(subtitle ?? album.year)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(width: size, alignment: .leading)
    }
}

// MARK: - 搜尋結果的專輯 row

struct AlbumRow: View {
    let album: Album

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(name: album.cover, size: 56, cornerRadius: 6)
            VStack(alignment: .leading, spacing: 2) {
                Text(album.title).lineLimit(1)
                Text("專輯 · \(album.artist)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Previews

#Preview("SongRow") {
    let album = MusicData.albums[4]
    return ScrollView {
        VStack(spacing: 0) {
            ForEach(album.songs) { song in
                SongRow(song: song, albumArtist: album.artist,
                        isPlaying: song.trackNumber == 3,
                        isFavorite: song.trackNumber == 5)
            }
        }
        .padding(.horizontal, 20)
    }
}

#Preview("CompactSongRow") {
    VStack(spacing: 0) {
        ForEach(MusicData.hotSongs.prefix(4)) { song in
            CompactSongRow(song: song, isPlaying: song.title == "晴天")
        }
    }
    .padding()
}

#Preview("AlbumCard") {
    ScrollView(.horizontal) {
        HStack {
            ForEach(MusicData.albums) { AlbumCard(album: $0) }
        }
        .padding()
    }
}
