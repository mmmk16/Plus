@testable import Plus

/// 鳴らした効果音を順に記録するテスト用のサービス。
@MainActor
final class MockSoundEffectService: SoundEffectServiceProtocol {
    private(set) var played: [SoundEffect] = []

    func play(_ effect: SoundEffect) {
        played.append(effect)
    }
}
