import SwiftUI

/// 歌曲詳細資訊頁
struct SongDetailView: View {
    let song: Song
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library

    private var album: Album? { song.album }

    private var infoItems: [(String, String)] {
        [
            ("歌手", song.artist),
            ("專輯", song.albumTitle),
            ("曲目", "第 \(song.trackNumber) 首，共 \(album?.songs.count ?? 0) 首"),
            ("長度", song.durationText),
            ("類型", album?.genre ?? ""),
            ("發行日期", album?.releaseDateText ?? ""),
            ("版權", album?.copyright ?? ""),
        ]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ArtworkView(name: song.cover, size: 280, cornerRadius: 12)
                    .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
                    .padding(.top, 16)
                    .padding(.bottom, 22)

                Text(song.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                Text(song.artist)
                    .font(.title3)
                    .foregroundStyle(Color.musicRed)
                    .padding(.top, 2)

                HStack(spacing: 14) {
                    PillButton(title: player.isCurrent(song) && player.isPlaying ? "暫停" : "試聽",
                               systemImage: player.isCurrent(song) && player.isPlaying ? "pause.fill" : "play.fill") {
                        if player.isCurrent(song) {
                            player.togglePlay()
                        } else {
                            player.play(song, in: album?.songs)
                        }
                    }
                    PillButton(title: library.isFavorite(song) ? "已喜愛" : "喜愛",
                               systemImage: library.isFavorite(song) ? "star.fill" : "star") {
                        library.toggleFavorite(song)
                    }
                }
                .padding(.top, 20)

                // 資訊列表：ForEach 產生 InfoRow
                VStack(spacing: 0) {
                    ForEach(Array(infoItems.enumerated()), id: \.offset) { index, item in
                        InfoRow(title: item.0, value: item.1,
                                showsDivider: index < infoItems.count - 1)
                    }
                }
                .padding(.horizontal, 16)
                .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 14))
                .padding(.top, 24)

                if let album {
                    NavigationLink(value: album) {
                        HStack(spacing: 12) {
                            ArtworkView(name: album.cover, size: 44, cornerRadius: 6)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("前往專輯").font(.subheadline).foregroundStyle(.secondary)
                                Text(album.title).foregroundStyle(.primary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                        }
                        .padding(12)
                        .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background {
            // 用封面模糊當背景，營造音樂 App 的氛圍
            Image(song.cover)
                .resizable()
                .scaledToFill()
                .blur(radius: 60)
                .opacity(0.35)
                .ignoresSafeArea()
        }
        .navigationTitle(song.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    var showsDivider = true

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(title).foregroundStyle(.secondary)
                Spacer(minLength: 16)
                Text(value).multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 12)
            if showsDivider { Divider() }
        }
    }
}

#Preview {
    NavigationStack {
        SongDetailView(song: MusicData.albums[4].songs[2])
            .musicDestinations()
    }
    .environment(PlayerModel())
    .environment(MusicLibrary())
}
