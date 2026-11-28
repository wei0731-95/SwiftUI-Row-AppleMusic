import AVFoundation
import SwiftUI

/// 播放 iTunes 30 秒試聽的播放器
@MainActor
@Observable
final class PlayerModel {
    private(set) var current: Song?
    private(set) var isPlaying = false
    /// 目前播放秒數
    var progress: Double = 0
    /// 試聽長度（秒）
    private(set) var length: Double = 30
    var showNowPlaying = false

    @ObservationIgnored private var queue: [Song] = []
    @ObservationIgnored private let player = AVPlayer()
    @ObservationIgnored private var timeObserver: Any?
    @ObservationIgnored private var endObserver: NSObjectProtocol?

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback)

        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.25, preferredTimescale: 600), queue: .main
        ) { [weak self] time in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.progress = time.seconds
                if let d = self.player.currentItem?.duration.seconds, d.isFinite, d > 0 {
                    self.length = d
                }
            }
        }

        endObserver = NotificationCenter.default.addObserver(
            forName: AVPlayerItem.didPlayToEndTimeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.next() }
        }
    }

    /// 播放某首歌，並把同一組歌曲當成播放佇列
    func play(_ song: Song, in queue: [Song]? = nil) {
        if let queue { self.queue = queue }
        if !self.queue.contains(song) { self.queue = [song] }
        current = song
        progress = 0
        length = 30
        guard let url = URL(string: song.previewURL) else { return }
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        player.play()
        isPlaying = true
    }

    func shuffle(_ songs: [Song]) {
        let shuffled = songs.shuffled()
        guard let first = shuffled.first else { return }
        play(first, in: shuffled)
    }

    func togglePlay() {
        guard current != nil else { return }
        if isPlaying { player.pause() } else { player.play() }
        isPlaying.toggle()
    }

    func next() {
        guard let current, let i = queue.firstIndex(of: current) else { return }
        if i + 1 < queue.count {
            play(queue[i + 1])
        } else {
            player.pause()
            player.seek(to: .zero)
            isPlaying = false
            progress = 0
        }
    }

    func previous() {
        guard let current, let i = queue.firstIndex(of: current) else { return }
        if progress > 3 || i == 0 {
            seek(to: 0)
        } else {
            play(queue[i - 1])
        }
    }

    func seek(to seconds: Double) {
        progress = seconds
        player.seek(to: CMTime(seconds: seconds, preferredTimescale: 600))
    }

    func isCurrent(_ song: Song) -> Bool { current?.id == song.id }
}
