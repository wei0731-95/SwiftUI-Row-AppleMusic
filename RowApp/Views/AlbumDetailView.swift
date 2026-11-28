import SwiftUI

/// 模仿音樂 App 的專輯頁：ScrollView + VStack + ForEach(SongRow)
struct AlbumDetailView: View {
    let album: Album
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library
    @State private var detailSong: Song?
    @State private var isAdded = false

    private var moreAlbums: [Album] {
        MusicData.albums.filter { $0.artist == album.artist && $0.id != album.id }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                    .padding(.bottom, 24)

                // 歌曲列表：ForEach 產生多個 SongRow
                VStack(spacing: 0) {
                    Divider().padding(.leading, 36)
                    ForEach(album.songs) { song in
                        SongRow(
                            song: song,
                            albumArtist: album.artist,
                            isPlaying: player.isCurrent(song),
                            isFavorite: library.isFavorite(song),
                            showsDivider: song.id != album.songs.last?.id,
                            onToggleFavorite: { library.toggleFavorite(song) },
                            onShowDetail: { detailSong = song }
                        )
                        .onTapGesture { player.play(song, in: album.songs) }
                    }
                }
                .padding(.horizontal, 20)

                footer

                if !moreAlbums.isEmpty {
                    moreSection
                }
            }
            .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    withAnimation { isAdded.toggle() }
                } label: {
                    Image(systemName: isAdded ? "checkmark" : "plus")
                        .contentTransition(.symbolEffect(.replace))
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button("隨機播放", systemImage: "shuffle") { player.shuffle(album.songs) }
                    Button("全部加入喜愛", systemImage: "star") {
                        album.songs.forEach { library.favorites.insert($0.id) }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                }
            }
        }
        .navigationDestination(item: $detailSong) { song in
            SongDetailView(song: song)
        }
    }

    // 封面、專輯名、歌手、類型、播放按鈕
    private var header: some View {
        VStack(spacing: 0) {
            ArtworkView(name: album.cover, size: 264, cornerRadius: 10)
                .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                .padding(.top, 12)
                .padding(.bottom, 18)

            Text(album.title)
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            Text(album.artist)
                .font(.title3)
                .foregroundStyle(Color.musicRed)
                .padding(.top, 2)
            HStack(spacing: 4) {
                Text("\(album.genre) · \(album.year) ·")
                Image(systemName: "waveform")
                Text("無損音訊")
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.top, 6)

            HStack(spacing: 14) {
                PillButton(title: "播放", systemImage: "play.fill") {
                    player.play(album.songs[0], in: album.songs)
                }
                PillButton(title: "隨機播放", systemImage: "shuffle") {
                    player.shuffle(album.songs)
                }
            }
            .padding(.top, 18)
            .padding(.horizontal, 20)
        }
        .padding(.horizontal, 20)
    }

    // 發行日期、歌曲數量、版權
    private var footer: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(album.releaseDateText)
            Text(album.summaryText)
            Text(album.copyright)
        }
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.top, 18)
    }

    private var moreSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Text("更多 \(album.artist) 作品")
                .font(.title3.bold())
                .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(moreAlbums) { other in
                        NavigationLink(value: other) {
                            AlbumCard(album: other, size: 150)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
        .padding(.top, 28)
    }
}

/// 灰底紅字的膠囊按鈕（播放／隨機播放）
struct PillButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .foregroundStyle(Color.musicRed)
                .background(Color(.secondarySystemFill), in: .rect(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        AlbumDetailView(album: MusicData.albums[4])
            .musicDestinations()
    }
    .environment(PlayerModel())
    .environment(MusicLibrary())
}
