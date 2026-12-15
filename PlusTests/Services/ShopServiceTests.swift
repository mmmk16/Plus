import Testing
@testable import Plus

struct ShopServiceTests {
    @Test func EXPブーストは30ゴールドで買える() {
        #expect(ShopService().price(of: .expBoost) == 30)
    }
}
