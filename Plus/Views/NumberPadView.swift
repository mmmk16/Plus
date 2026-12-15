import SwiftUI

/// 答えを入力するための数字キー。押された内容をクロージャで伝える。
struct NumberPadView: View {
    let onDigit: (Int) -> Void
    let onDelete: () -> Void

    var body: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            ForEach(0..<3) { row in
                GridRow {
                    ForEach(1...3, id: \.self) { column in
                        digitButton(row * 3 + column)
                    }
                }
            }
            GridRow {
                Color.clear
                    .gridCellUnsizedAxes([.horizontal, .vertical])
                digitButton(0)
                Button(action: onDelete) {
                    keyLabel(Image(systemName: "delete.left"))
                }
                .accessibilityLabel("消す")
            }
        }
        .buttonStyle(.bordered)
    }

    private func digitButton(_ digit: Int) -> some View {
        Button {
            onDigit(digit)
        } label: {
            keyLabel(Text(digit.formatted()))
        }
    }

    private func keyLabel(_ content: some View) -> some View {
        content
            .font(.title.weight(.medium))
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}

#Preview {
    NumberPadView(onDigit: { _ in }, onDelete: {})
        .padding()
}
