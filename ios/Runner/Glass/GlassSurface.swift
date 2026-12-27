import UIKit

@available(iOS 26.0, *)
final class GlassSurface: UIVisualEffectView, GlassPart {
  init() {
    super.init(effect: nil)
    isUserInteractionEnabled = false
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    if effect == nil { effect = UIGlassEffect(style: .regular) }
    if let radius = look.number("radius") {
      cornerConfiguration = .corners(radius: .fixed(radius))
    } else {
      cornerConfiguration = .capsule()
    }
  }
}
