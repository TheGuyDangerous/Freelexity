import UIKit

@available(iOS 26.0, *)
final class GlassButtonBar: UIVisualEffectView, GlassPart {
  private let send: GlassFactory.Send
  private let row = UIStackView()

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    let glass = UIGlassEffect(style: .regular)
    glass.isInteractive = true
    super.init(effect: glass)
    cornerConfiguration = .capsule()
    row.distribution = .fillEqually
    row.tintColor = .label
    row.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    contentView.addSubview(row)
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    let looks = look.parts("buttons")
    row.semanticContentAttribute = semanticContentAttribute
    if row.arrangedSubviews.count != looks.count { fill(looks.count) }
    for (button, look) in zip(row.arrangedSubviews, looks) {
      (button as? GlassButton)?.show(look)
    }
  }

  private func fill(_ count: Int) {
    row.arrangedSubviews.forEach { $0.removeFromSuperview() }
    for index in 0..<count {
      row.addArrangedSubview(GlassButton { [send] item in send([index, item ?? NSNull()]) })
    }
  }
}
