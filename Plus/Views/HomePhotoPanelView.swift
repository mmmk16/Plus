import SwiftUI

/// ホームの一番上に出す写真パネル。4:3 の横長の枠に、写真を中央合わせで切り抜いて出す。
struct HomePhotoPanelView: View {
    let image: UIImage

    var body: some View {
        Color.clear
            .aspectRatio(4 / 3, contentMode: .fit)
            .overlay {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
            .clipped()
            .accessibilityElement()
            .accessibilityLabel("ホームの写真")
            .accessibilityAddTraits(.isImage)
    }
}

#Preview {
    let size = CGSize(width: 600, height: 900)
    let image = UIGraphicsImageRenderer(size: size).image { context in
        UIColor.systemTeal.setFill()
        context.fill(CGRect(origin: .zero, size: size))
        UIColor.systemYellow.setFill()
        context.cgContext.fillEllipse(in: CGRect(x: 200, y: 350, width: 200, height: 200))
    }
    return List {
        Section {
            HomePhotoPanelView(image: image)
                .listRowInsets(EdgeInsets())
        }
    }
}
