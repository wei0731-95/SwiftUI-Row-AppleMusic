import SwiftUI

/// 首頁：最佳推薦、熱門歌曲、各歌手的專輯
struct HomeView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library

    /// 每位歌手最新的專輯當「最佳推薦」
    private var featured: [Album] {
        MusicData.artists.compactMap(\.albums.first)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 30) {
                    featuredSection
                    hotSongsSection
                    ForEach(MusicData.artists) { artist in
                        artistSection(artist)
                    }
                }
                .padding(.vertical, 8)
            }
            .navigationTitle("首頁")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
            .musicDestinations()
        }
    }

    // MARK: 最佳推薦（大卡片）

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "最佳推薦")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(featured) { album in
                        NavigationLink(value: album) {
                            FeaturedCard(album: album)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    // MARK: 熱門歌曲（4 列橫向捲動的 row）

    private var hotSongsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(title: "熱門歌曲")
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHGrid(rows: Array(repeating: GridItem(.fixed(56), spacing: 8), count: 4),
                          spacing: 16) {
                    ForEach(Array(MusicData.hotSongs.enumerated()), id: \.element.id) { index, song in
                        CompactSongRow(
                            song: song,
                            isPlaying: player.isCurrent(song),
                            isFavorite: library.isFavorite(song),
                            showsDivider: index % 4 != 3
                        )
                        .containerRelativeFrame(.horizontal) { w, _ in w - 56 }
                        .onTapGesture { player.play(song, in: MusicData.hotSongs) }
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }

    // MARK: 歌手專輯

    private func artistSection(_ artist: Artist) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                ArtworkView(name: artist.cover, size: 36, cornerRadius: 18)
                Text(artist.name)
                    .font(.title2.bold())
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(artist.albums) { album in
                        NavigationLink(value: album) {
                            AlbumCard(album: album)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, 20)
            }
            .scrollTargetBehavior(.viewAligned)
        }
    }
}

struct SectionTitle: View {
    let title: String

    var body: some View {
        HStack(spacing: 4) {
            Text(title).font(.title2.bold())
            Image(systemName: "chevron.right")
                .font(.headline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
    }
}

/// 最佳推薦的大卡片：封面延伸成背景色
struct FeaturedCard: View {
    let album: Album

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("最新專輯")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            ZStack(alignment: .bottomLeading) {
                Image(album.cover)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 300, height: 300)
                    .clipped()

                LinearGradient(colors: [.clear, .black.opacity(0.75)],
                               startPoint: .center, endPoint: .bottom)

                VStack(alignment: .leading, spacing: 2) {
                    Text(album.title)
                        .font(.title3.bold())
                    Text("\(album.artist) · \(album.summaryText)")
                        .font(.subheadline)
                        .opacity(0.85)
                }
                .foregroundStyle(.white)
                .padding(16)
            }
            .frame(width: 300, height: 300)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        }
    }
}

#Preview {
    HomeView()
        .environment(PlayerModel())
        .environment(MusicLibrary())
}
