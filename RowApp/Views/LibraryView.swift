import SwiftUI

/// 資料庫的歌曲頁：List + Section 依歌手分組，可搜尋、左右滑動、點進詳細頁
struct LibraryView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library
    @State private var query = ""
    @State private var onlyFavorites = false

    private func filtered(_ songs: [Song]) -> [Song] {
        songs.filter { song in
            (!onlyFavorites || library.isFavorite(song)) &&
            (query.isEmpty
             || song.title.localizedCaseInsensitiveContains(query)
             || song.albumTitle.localizedCaseInsensitiveContains(query)
             || song.artist.localizedCaseInsensitiveContains(query))
        }
    }

    private var visibleSongs: [Song] { filtered(library.songs) }

    var body: some View {
        NavigationStack {
            List {
                if !visibleSongs.isEmpty {
                    HStack(spacing: 14) {
                        PillButton(title: "播放", systemImage: "play.fill") {
                            player.play(visibleSongs[0], in: visibleSongs)
                        }
                        PillButton(title: "隨機播放", systemImage: "shuffle") {
                            player.shuffle(visibleSongs)
                        }
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 12, trailing: 20))
                }

                ForEach(MusicData.artistNames, id: \.self) { name in
                    let songs = filtered(library.songs(by: name))
                    if !songs.isEmpty {
                        Section {
                            ForEach(songs) { song in
                                row(for: song)
                            }
                        } header: {
                            HStack {
                                Text(name)
                                Spacer()
                                Text("\(songs.count) 首")
                                    .foregroundStyle(.secondary)
                            }
                            .font(.headline)
                        }
                    }
                }
            }
            .listStyle(.plain)
            .navigationTitle("歌曲")
            .searchable(text: $query, prompt: "在資料庫中尋找")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Toggle("只顯示喜愛的歌曲", systemImage: "star", isOn: $onlyFavorites)
                        Button("復原已刪除的歌曲", systemImage: "arrow.counterclockwise") {
                            withAnimation { library.reset() }
                        }
                    } label: {
                        Image(systemName: onlyFavorites ? "line.3.horizontal.decrease.circle.fill"
                                                         : "line.3.horizontal.decrease")
                    }
                }
            }
            .overlay {
                if visibleSongs.isEmpty {
                    if !query.isEmpty {
                        ContentUnavailableView.search(text: query)
                    } else {
                        ContentUnavailableView {
                            Label(onlyFavorites ? "沒有喜愛的歌曲" : "資料庫是空的",
                                  systemImage: onlyFavorites ? "star" : "music.note")
                        } description: {
                            Text(onlyFavorites ? "在歌曲上向右滑即可加入喜愛。" : "所有歌曲都被刪除了。")
                        } actions: {
                            if !onlyFavorites {
                                Button("復原歌曲") { withAnimation { library.reset() } }
                            }
                        }
                    }
                }
            }
            .musicDestinations()
        }
    }

    private func row(for song: Song) -> some View {
        // 用隱藏的 NavigationLink 點進詳細頁，避免出現系統箭頭，看起來更像原版
        ZStack {
            NavigationLink(value: song) { EmptyView() }
                .opacity(0)
            CompactSongRow(
                song: song,
                subtitle: "\(song.artist) · \(song.albumTitle)",
                isPlaying: player.isCurrent(song),
                isFavorite: library.isFavorite(song),
                showsDivider: false
            )
        }
        .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 4, trailing: 20))
        .alignmentGuide(.listRowSeparatorLeading) { _ in 60 }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation { library.delete(song) }
            } label: {
                Label("刪除", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                library.toggleFavorite(song)
            } label: {
                Label(library.isFavorite(song) ? "取消喜愛" : "喜愛",
                      systemImage: library.isFavorite(song) ? "star.slash" : "star.fill")
            }
            .tint(Color.musicRed)

            Button {
                player.play(song, in: library.songs)
            } label: {
                Label("播放", systemImage: "play.fill")
            }
            .tint(.indigo)
        }
        .contextMenu {
            Button("播放", systemImage: "play.fill") { player.play(song, in: library.songs) }
            Button(library.isFavorite(song) ? "取消喜愛" : "喜愛", systemImage: "star") {
                library.toggleFavorite(song)
            }
            Button("從資料庫刪除", systemImage: "trash", role: .destructive) {
                withAnimation { library.delete(song) }
            }
        }
    }
}

#Preview {
    LibraryView()
        .environment(PlayerModel())
        .environment(MusicLibrary())
}
