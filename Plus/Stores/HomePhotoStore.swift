import Observation
import SwiftUI

/// ホームの写真パネルに出す写真を保持し、設定画面とホームで共有する。
@MainActor @Observable
final class HomePhotoStore {
    private let service: any HomePhotoServiceProtocol

    /// ホームに出す写真。設定していなければ `nil`。
    private(set) var image: UIImage?
    /// 読み込み・保存・削除に失敗したときの、利用者向けの説明。
    private(set) var errorMessage: String?

    /// プレビュー用の Store。写真は一時フォルダに置く。
    static let preview = HomePhotoStore(service: HomePhotoService(
        directory: .temporaryDirectory.appending(path: "preview-home-photo")
    ))

    init(service: any HomePhotoServiceProtocol) {
        self.service = service
        do {
            image = try service.loadImageData().flatMap(UIImage.init(data:))
        } catch {
            errorMessage = "ホームの写真を読み込めませんでした"
        }
    }

    /// 写真のデータを保存し、表示に反映する。
    func setImage(from data: Data) async {
        do {
            let saved = try await service.save(data)
            guard let image = UIImage(data: saved) else { throw HomePhotoError.invalidImage }
            self.image = image
            errorMessage = nil
        } catch {
            errorMessage = "写真を設定できませんでした"
        }
    }

    /// 写真を消し、ホームの写真パネルをなくす。
    func remove() {
        do {
            try service.remove()
            image = nil
            errorMessage = nil
        } catch {
            errorMessage = "写真を外せませんでした"
        }
    }
}

extension EnvironmentValues {
    /// ホームの写真の Store。既定値はプレビュー用。
    @Entry var homePhotoStore = HomePhotoStore.preview
}
