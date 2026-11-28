import SwiftUI

/// 搜尋分頁：沒輸入時顯示歌手卡片，輸入後顯示專輯與歌曲結果
struct SearchView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library
    @State private var query = ""

    private var albumResults: [Album] {
        MusicData.albums.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.artist.localizedCaseInsensitiveContains(query)
        }
    }

    private var songResults: [Song] {
        MusicData.allSongs.filter {
            $0.title.localizedCaseInsensitiveContains(query) || $0.artist.localizedCaseInsensitiveContains(query)
        }
    }

    private let cardColors: [Color] = [.indigo, .orange, .teal]

    var body: some View {
        NavigationStack {
            Group {
                if query.isEmpty {
                    browse
                } else {
                    results
                }
            }
            .navigationTitle("搜尋")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "藝人、歌曲、專輯")
            .musicDestinations()
        }
    }

    private var browse: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("瀏覽歌手")
                    .font(.title2.bold())
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                    ForEach(Array(MusicData.artists.enumerated()), id: \.element.id) { index, artist in
                        Button { query = artist.name } label: {
                            ArtistTile(artist: artist, color: cardColors[index % cardColors.count])
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(20)
        }
    }

    private var results: some View {
        List {
            if !albumResults.isEmpty {
                Section("專輯") {
                    ForEach(albumResults) { album in
                        NavigationLink(value: album) { AlbumRow(album: album) }
                    }
                }
            }
            if !songResults.isEmpty {
                Section("歌曲") {
                    ForEach(songResults) { song in
                        CompactSongRow(
                            song: song,
                            subtitle: "歌曲 · \(song.artist)",
                            isPlaying: player.isCurrent(song),
                            isFavorite: library.isFavorite(song),
                            showsDivider: false
                        )
                        .onTapGesture { player.play(song, in: songResults) }
                    }
                }
            }
        }
        .listStyle(.plain)
        .overlay {
            if albumResults.isEmpty && songResults.isEmpty {
                ContentUnavailableView.search(text: query)
            }
        }
    }
}

/// 搜尋頁的歌手卡片：色塊＋斜放的封面
struct ArtistTile: View {
    let artist: Artist
    let color: Color

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color.gradient)
            Text(artist.name)
                .font(.headline)
                .foregroundStyle(.white)
                .padding(12)
            ArtworkView(name: artist.cover, size: 70, cornerRadius: 6)
                .rotationEffect(.degrees(22))
                .shadow(radius: 4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: 14, y: 8)
        }
        .frame(height: 110)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    SearchView()
        .environment(PlayerModel())
        .environment(MusicLibrary())
}
