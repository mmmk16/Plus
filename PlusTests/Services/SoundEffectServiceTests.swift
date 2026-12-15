import AVFoundation
import Testing
@testable import Plus

@MainActor
struct SoundEffectServiceTests {
    @Test(arguments: SoundEffect.allCases)
    func 同梱の音を読み込めて長さが短い(effect: SoundEffect) throws {
        let url = try #require(Bundle.main.url(forResource: effect.fileName, withExtension: "wav"))
        let player = try AVAudioPlayer(contentsOf: url)
        #expect((0.1...1.5).contains(player.duration))
    }

    @Test func レベルアップの音がある() {
        #expect(SoundEffect.allCases.map(\.fileName).contains("levelUp"))
    }

    @Test func 続けて鳴らしても落ちない() {
        let service = SoundEffectService()
        service.play(.correct)
        service.play(.correct)
        service.play(.incorrect)
    }

    @Test func 音のファイルがなくても落ちない() {
        let service = SoundEffectService(bundle: Bundle(for: MockSoundEffectService.self))
        service.play(.correct)
    }
}
