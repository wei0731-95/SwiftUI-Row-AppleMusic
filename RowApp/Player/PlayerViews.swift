import SwiftUI

/// Tab bar 上方的迷你播放器
struct MiniPlayerView: View {
    @Environment(PlayerModel.self) private var player

    var body: some View {
        HStack(spacing: 10) {
            if let song = player.current {
                ArtworkView(name: song.cover, size: 32, cornerRadius: 6)
                VStack(alignment: .leading, spacing: 0) {
                    Text(song.title).font(.subheadline.weight(.medium)).lineLimit(1)
                    Text(song.artist).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(.tertiarySystemFill))
                    .frame(width: 32, height: 32)
                    .overlay { Image(systemName: "music.note").foregroundStyle(.secondary) }
                Text("未在播放").font(.subheadline).lineLimit(1)
            }
            Spacer()
            Button(action: player.togglePlay) {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 32, height: 32)
            }
            Button(action: player.next) {
                Image(systemName: "forward.fill")
                    .font(.title3)
                    .frame(width: 32, height: 32)
            }
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 12)
        .contentShape(Rectangle())
        .onTapGesture {
            if player.current != nil { player.showNowPlaying = true }
        }
    }
}

/// 全螢幕的正在播放畫面
struct NowPlayingView: View {
    @Environment(PlayerModel.self) private var player
    @Environment(MusicLibrary.self) private var library
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var player = player
        if let song = player.current {
            VStack(spacing: 0) {
                Capsule()
                    .fill(.white.opacity(0.4))
                    .frame(width: 40, height: 5)
                    .padding(.top, 10)

                Spacer()

                Image(song.cover)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: .black.opacity(0.4), radius: 24, y: 12)
                    .scaleEffect(player.isPlaying ? 1 : 0.8)
                    .animation(.spring(response: 0.45, dampingFraction: 0.7), value: player.isPlaying)
                    .padding(.horizontal, 30)

                Spacer()

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(song.title).font(.title3.bold()).lineLimit(1)
                        Text(song.artist).font(.title3).opacity(0.7).lineLimit(1)
                    }
                    Spacer()
                    Button {
                        library.toggleFavorite(song)
                    } label: {
                        Image(systemName: library.isFavorite(song) ? "star.fill" : "star")
                            .font(.title3)
                            .frame(width: 36, height: 36)
                            .background(.white.opacity(0.15), in: .circle)
                    }
                }

                VStack(spacing: 4) {
                    Slider(value: $player.progress, in: 0...max(player.length, 1)) { editing in
                        if !editing { player.seek(to: player.progress) }
                    }
                    .tint(.white)
                    HStack {
                        Text(timeText(player.progress))
                        Spacer()
                        Text("試聽")
                        Spacer()
                        Text("-" + timeText(max(player.length - player.progress, 0)))
                    }
                    .font(.caption.monospacedDigit())
                    .opacity(0.6)
                }
                .padding(.top, 20)

                HStack(spacing: 50) {
                    Button(action: player.previous) {
                        Image(systemName: "backward.fill").font(.largeTitle)
                    }
                    Button(action: player.togglePlay) {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 50))
                            .contentTransition(.symbolEffect(.replace))
                            .frame(width: 60)
                    }
                    Button(action: player.next) {
                        Image(systemName: "forward.fill").font(.largeTitle)
                    }
                }
                .padding(.vertical, 30)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 28)
            .background {
                ZStack {
                    Image(song.cover)
                        .resizable()
                        .scaledToFill()
                        .blur(radius: 80)
                        .scaleEffect(1.5)
                    Color.black.opacity(0.35)
                }
                .ignoresSafeArea()
            }
        } else {
            ContentUnavailableView("未在播放", systemImage: "music.note")
        }
    }

    private func timeText(_ seconds: Double) -> String {
        let s = Int(seconds.rounded())
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
