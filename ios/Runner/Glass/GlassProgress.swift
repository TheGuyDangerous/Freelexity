import UIKit

final class GlassProgress: UIProgressView, GlassPart {
  init() {
    super.init(frame: .zero)
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    progressTintColor = look.color("tint")
    setProgress(Float(look.number("value") ?? 0), animated: window != nil)
  }
}
