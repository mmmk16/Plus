import AVFoundation

/// 同梱の効果音を鳴らす。
///
/// 鳴っている間はプレイヤーを保持する必要があるので、読み込み済みのプレイヤーを持つ。学習の状態は持たない。
final class SoundEffectService: SoundEffectServiceProtocol {
    private let players: [SoundEffect: AVAudioPlayer]

    /// 音を読み込んでおく。読み込めない音は、鳴らさないだけにする。
    init(bundle: Bundle = .main) {
        // 消音モードでも鳴らす。ほかのアプリの音は止めずに重ねる。
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        var players: [SoundEffect: AVAudioPlayer] = [:]
        for effect in SoundEffect.allCases {
            guard let url = bundle.url(forResource: effect.fileName, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.prepareToPlay()
            players[effect] = player
        }
        self.players = players
    }

    func play(_ effect: SoundEffect) {
        guard let player = players[effect] else { return }
        player.currentTime = 0
        player.play()
    }
}
