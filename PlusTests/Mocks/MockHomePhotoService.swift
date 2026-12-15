import Foundation
@testable import Plus

/// 写真をメモリ上に持つテスト用のサービス。`shouldFail` で失敗させられる。
final class MockHomePhotoService: HomePhotoServiceProtocol, @unchecked Sendable {
    struct Failure: Error {}

    var imageData: Data?
    var shouldFail = false

    init(imageData: Data? = nil) {
        self.imageData = imageData
    }

    func loadImageData() throws -> Data? {
        if shouldFail { throw Failure() }
        return imageData
    }

    @concurrent
    func save(_ data: Data) async throws -> Data {
        if shouldFail { throw Failure() }
        imageData = data
        return data
    }

    func remove() throws {
        if shouldFail { throw Failure() }
        imageData = nil
    }
}
