import UIKit

/// テスト用の画像データを作る。
enum TestImage {
    /// 指定したピクセル数の、単色の JPEG データを返す。
    @MainActor
    static func jpegData(width: Int, height: Int) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let size = CGSize(width: width, height: height)
        return UIGraphicsImageRenderer(size: size, format: format).jpegData(withCompressionQuality: 0.8) { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// 画像データの長辺のピクセル数を返す。
    static func longSide(of data: Data) -> Int? {
        guard let image = UIImage(data: data)?.cgImage else { return nil }
        return max(image.width, image.height)
    }
}
