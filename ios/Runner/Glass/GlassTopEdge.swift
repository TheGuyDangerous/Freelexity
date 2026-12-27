import UIKit

final class GlassTopEdge: UIView, GlassPart {
  override class var layerClass: AnyClass { CAGradientLayer.self }

  init() {
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    accessibilityElementsHidden = true
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    guard let page = look.color("color"), let gradient = layer as? CAGradientLayer else { return }
    gradient.colors = [page, page, page.withAlphaComponent(0)].map(\.cgColor)
    gradient.locations = [0, 0.78, 1]
  }
}
