import UIKit

@available(iOS 26.0, *)
final class GlassMenuAnchor: UIButton {
  private let done: (Int?) -> Void
  private var picked: Int?

  static func show(_ look: GlassLook, over page: UIView?, done: @escaping (Int?) -> Void) {
    guard let page else { return done(nil) }
    let anchor = GlassMenuAnchor(look, done: done)
    anchor.frame = place(beside: look, in: page)
    page.addSubview(anchor)
    anchor.performPrimaryAction()
  }

  private static func place(beside row: GlassLook, in page: UIView) -> CGRect {
    let top = row.number("top") ?? 0
    let middle = page.bounds.midY
    let opensUpwards = top > middle
    return CGRect(
      x: row.number("left") ?? 0,
      y: opensUpwards ? top : min(row.number("bottom") ?? top, middle - 1),
      width: row.number("width") ?? 0, height: 1)
  }

  private init(_ look: GlassLook, done: @escaping (Int?) -> Void) {
    self.done = done
    super.init(frame: .zero)
    overrideUserInterfaceStyle = look.flag("isDark") ? .dark : .light
    menu = UIMenu(items: look.parts("items")) { [weak self] in self?.picked = $0 as? Int }
    preferredMenuElementOrder = .fixed
    showsMenuAsPrimaryAction = true
  }

  required init?(coder: NSCoder) { nil }

  override func contextMenuInteraction(
    _ interaction: UIContextMenuInteraction,
    willEndFor configuration: UIContextMenuConfiguration,
    animator: UIContextMenuInteractionAnimating?
  ) {
    super.contextMenuInteraction(interaction, willEndFor: configuration, animator: animator)
    guard let animator else { return finish() }
    animator.addCompletion { self.finish() }
  }

  private func finish() {
    removeFromSuperview()
    done(picked)
  }
}
