import Foundation
import ImageIO
import UniformTypeIdentifiers

/// ホームの写真の保存で起きるエラー。
nonisolated enum HomePhotoError: Error {
    /// 渡されたデータを画像として扱えなかった。
    case invalidImage
}

/// ホームの写真パネルに出す写真を、アプリ内のファイル1枚として保存する。
nonisolated struct HomePhotoService: HomePhotoServiceProtocol {
    /// 保存する写真の長辺の上限(ピクセル)。
    static let maxPixelSize = 2048

    private let directory: URL

    /// - Parameter directory: 写真を置くフォルダ。テストでは一時フォルダを渡す。
    init(directory: URL = .applicationSupportDirectory) {
        self.directory = directory
    }

    private var fileURL: URL {
        directory.appending(path: "home-photo.jpg")
    }

    func loadImageData() throws -> Data? {
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else { return nil }
        return try Data(contentsOf: fileURL)
    }

    @concurrent
    func save(_ data: Data) async throws -> Data {
        let resized = try resizedJPEGData(from: data)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try resized.write(to: fileURL, options: .atomic)
        return resized
    }

    func remove() throws {
        guard FileManager.default.fileExists(atPath: fileURL.path(percentEncoded: false)) else { return }
        try FileManager.default.removeItem(at: fileURL)
    }

    /// 写真の向きを反映し、長辺を上限までに縮めた JPEG データを作る。小さい写真は拡大しない。
    private func resizedJPEGData(from data: Data) throws -> Data {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Self.maxPixelSize,
        ]
        let output = NSMutableData()
        guard
            let source = CGImageSourceCreateWithData(data as CFData, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary),
            let destination = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil)
        else {
            throw HomePhotoError.invalidImage
        }
        let properties = [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary
        CGImageDestinationAddImage(destination, image, properties)
        guard CGImageDestinationFinalize(destination) else {
            throw HomePhotoError.invalidImage
        }
        return output as Data
    }
}
