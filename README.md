# #251 設計 SwiftUI row — 模仿 Apple Music 專輯／歌曲表格頁面

主題：周興哲、周杰倫、林俊傑，共 9 張專輯、99 首歌。歌曲資料與封面來自 iTunes Search API，點歌曲會播放 iTunes 提供的 30 秒試聽。

<p>
  <img src="screenshots/01_home.png" width="200">
  <img src="screenshots/02_album.png" width="200">
  <img src="screenshots/03_library.png" width="200">
</p>
<p>
  <img src="screenshots/04_detail.png" width="200">
  <img src="screenshots/05_search.png" width="200">
  <img src="screenshots/06_now_playing.png" width="200">
</p>

開啟 `RowApp.xcodeproj`，選 iPhone 模擬器執行（需要 Xcode 26 以上，iOS 26 以上）。

## 作業要求對照

| 要求 | 做法 | 檔案 |
|---|---|---|
| 基本版：用 SwiftUI 設計 row | 專輯頁的歌曲 row：曲序／播放中動畫、歌名、合唱歌手、喜愛星號、⋯ 選單 | `Views/Rows.swift` `SongRow` |
| 基本版：用 VStack 顯示多個 row | 專輯頁用 `VStack` 排列所有歌曲 row | `Views/AlbumDetailView.swift` |
| 進階版 1：row 定義成獨立型別 | `SongRow`、`CompactSongRow`、`AlbumCard`、`AlbumRow`、`InfoRow`、`FeaturedCard`、`ArtistTile` 都是獨立的 View | `Views/Rows.swift` 等 |
| 進階版 1：ScrollView 上下捲動 | 首頁、專輯頁、詳細頁都用 `ScrollView`；首頁另有橫向 `ScrollView` | `HomeView` `AlbumDetailView` |
| 進階版 2：ForEach 顯示多筆資料 | 用 `struct Song`／`Album`／`Artist` 存資料，再用 `ForEach` 產生 row | `Models/Models.swift` `Models/MusicData.swift` |

## 加分功能

- **點 row 進入詳細頁**：`NavigationStack` 搭配 `NavigationLink(value:)` 與 `navigationDestination`，可從首頁進專輯頁，從資料庫進歌曲詳細頁
- **Section 分組**：資料庫的歌曲依歌手分成 3 個 Section，標題會顯示歌曲數量
- **搜尋列**：資料庫和搜尋分頁都用 `.searchable`，可以依歌名、專輯或歌手篩選
- **滑動動作**：向左滑可刪除歌曲，向右滑可加入喜愛或播放；右上角選單可以復原被刪除的歌曲
- **仿 iOS 26 音樂 App**：使用 Liquid Glass Tab Bar（往下捲動時會縮小）、`tabViewBottomAccessory` 迷你播放器、全螢幕播放畫面，以及紅色主題色
- **真的能播放**：用 `AVPlayer` 播放 iTunes 的 30 秒試聽，支援上一首、下一首、暫停和拖曳進度條
- **Preview**：每個 View 都有 `#Preview`
