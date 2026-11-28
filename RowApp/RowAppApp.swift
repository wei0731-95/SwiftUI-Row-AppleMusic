import SwiftUI

@main
struct RowAppApp: App {
    @State private var player = PlayerModel()
    @State private var library = MusicLibrary()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(player)
                .environment(library)
        }
    }
}

enum AppTab: Hashable {
    case home, library, search
}

struct ContentView: View {
    @Environment(PlayerModel.self) private var player
    @State private var tab: AppTab = .home

    var body: some View {
        @Bindable var player = player
        TabView(selection: $tab) {
            Tab("首頁", systemImage: "house.fill", value: .home) {
                HomeView()
            }
            Tab("資料庫", systemImage: "square.stack.fill", value: .library) {
                LibraryView()
            }
            Tab("搜尋", systemImage: "magnifyingglass", value: .search, role: .search) {
                SearchView()
            }
        }
        .tint(Color.musicRed)
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory {
            MiniPlayerView()
        }
        .sheet(isPresented: $player.showNowPlaying) {
            NowPlayingView()
        }
    }
}

extension View {
    /// 每個 NavigationStack 共用的頁面跳轉：專輯頁、歌曲詳細頁
    func musicDestinations() -> some View {
        self
            .navigationDestination(for: Album.self) { AlbumDetailView(album: $0) }
            .navigationDestination(for: Song.self) { SongDetailView(song: $0) }
    }
}

#Preview {
    ContentView()
        .environment(PlayerModel())
        .environment(MusicLibrary())
}
