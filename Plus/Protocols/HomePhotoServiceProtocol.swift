import Foundation

/// ホームの写真パネルに出す写真の保存と読み出しのインターフェース。
nonisolated protocol HomePhotoServiceProtocol: Sendable {
    /// 保存されている写真のデータを返す。設定していなければ `nil`。
    func loadImageData() throws -> Data?
    /// 写真を縮小して保存し、保存したデータを返す。メインスレッドの外で動く。
    @concurrent
    func save(_ data: Data) async throws -> Data
    /// 保存されている写真を消す。写真がなければ何もしない。
    func remove() throws
}
