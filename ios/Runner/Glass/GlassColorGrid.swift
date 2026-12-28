import SwiftUI

@available(iOS 26.0, *)
struct GlassColorGrid: View {
  let colors: [UIColor]
  let selected: Int?
  let pick: (Int) -> Void

  var body: some View {
    LazyVGrid(columns: Array(repeating: GridItem(.fixed(48), spacing: 8), count: 4), spacing: 8) {
      ForEach(colors.indices, id: \.self) { index in
        Button {
          pick(index)
        } label: {
          Circle()
            .fill(Color(colors[index]))
            .frame(width: 34, height: 34)
            .padding(4)
            .overlay { if index == selected { Circle().strokeBorder(.primary, lineWidth: 2.5) } }
            .frame(width: 48, height: 48)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(colors[index].accessibilityName)
        .accessibilityAddTraits(index == selected ? .isSelected : [])
      }
    }
    .padding(16)
    .fixedSize()
  }
}
