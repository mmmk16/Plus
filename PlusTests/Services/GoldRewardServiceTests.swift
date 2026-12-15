import Testing
@testable import Plus

struct GoldRewardServiceTests {
    private let service = GoldRewardService()

    @Test(arguments: [
        (8, 10, 8),
        (10, 10, 15),
        (0, 10, 0),
        (3, 3, 8),
        (0, 0, 0),
    ])
    func 正解1問につき1で全問正解ならさらに5もらえる(correct: Int, problems: Int, gold: Int) {
        #expect(service.reward(correctCount: correct, problemCount: problems) == gold)
    }
}
