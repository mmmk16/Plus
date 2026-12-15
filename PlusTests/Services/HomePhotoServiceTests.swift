import Foundation
import Testing
@testable import Plus

@MainActor
struct HomePhotoServiceTests {
    private let service = HomePhotoService(
        directory: FileManager.default.temporaryDirectory.appending(path: "home-photo-tests-\(UUID().uuidString)")
    )

    @Test func 最初は写真がない() throws {
        #expect(try service.loadImageData() == nil)
    }

    @Test func 保存した写真を読み出せる() async throws {
        let saved = try await service.save(TestImage.jpegData(width: 300, height: 200))
        #expect(try service.loadImageData() == saved)
        #expect(TestImage.longSide(of: saved) == 300)
    }

    @Test func 大きい写真は長辺2048ピクセルまで縮小される() async throws {
        let saved = try await service.save(TestImage.jpegData(width: 4000, height: 3000))
        #expect(TestImage.longSide(of: saved) == 2048)
    }

    @Test func 縦長の大きい写真も長辺で縮小される() async throws {
        let saved = try await service.save(TestImage.jpegData(width: 1500, height: 4000))
        #expect(TestImage.longSide(of: saved) == 2048)
    }

    @Test func もう一度保存すると置き換わる() async throws {
        _ = try await service.save(TestImage.jpegData(width: 300, height: 200))
        let second = try await service.save(TestImage.jpegData(width: 120, height: 500))
        #expect(try service.loadImageData() == second)
        #expect(TestImage.longSide(of: second) == 500)
    }

    @Test func 削除すると写真がなくなる() async throws {
        _ = try await service.save(TestImage.jpegData(width: 300, height: 200))
        try service.remove()
        #expect(try service.loadImageData() == nil)
    }

    @Test func 写真がない状態で削除してもエラーにならない() throws {
        try service.remove()
    }

    @Test func 画像でないデータは保存できず元の写真は変わらない() async throws {
        let saved = try await service.save(TestImage.jpegData(width: 300, height: 200))
        await #expect(throws: HomePhotoError.invalidImage) {
            _ = try await service.save(Data("これは画像ではない".utf8))
        }
        #expect(try service.loadImageData() == saved)
    }
}
