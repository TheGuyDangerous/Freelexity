import UIKit

@available(iOS 26.0, *)
final class GlassButton: UIButton, GlassPart {
  private let send: GlassFactory.Send
  private var icon: Int?

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    addAction(UIAction { _ in send(nil) }, for: .primaryActionTriggered)
    showsLargeContentViewer = true
    addInteraction(UILargeContentViewerInteraction())
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    let changed = icon != nil && icon != look.whole("icon") && window != nil
    icon = look.whole("icon")
    let update = { [self] in configuration = configuration(for: look) }
    if changed {
      UIView.transition(
        with: self, duration: 0.2, options: .transitionCrossDissolve, animations: update)
    } else {
      update()
    }
    isEnabled = look.flag("isEnabled")
    accessibilityLabel = look.text("label")
    largeContentTitle = look.text("label")
    menu = look.parts("menu").isEmpty ? nil : UIMenu(items: look.parts("menu"), send: send)
    showsMenuAsPrimaryAction = menu != nil
  }

  private func configuration(for look: GlassLook) -> UIButton.Configuration {
    var shown = style(look.text("style"))
    let size = look.number("size") ?? 17
    shown.image = image(for: look)
    shown.preferredSymbolConfigurationForImage = .init(pointSize: size, weight: .medium)
    shown.symbolContentTransition = UISymbolContentTransition(.replace)
    shown.imagePadding = 6
    shown.showsActivityIndicator = look.flag("isBusy")
    if let color = look.color("color") { shown.baseForegroundColor = color }
    if look.flag("isDestructive"), look.flag("isEnabled") {
      shown.baseForegroundColor = .systemRed
    }
    shown.cornerStyle = .capsule
    shown.contentInsets = .zero
    if let text = look.text("text") {
      let font = UIFont.systemFont(ofSize: size, weight: .semibold)
      shown.attributedTitle = AttributedString(text, attributes: .init([.font: font]))
      shown.titleLineBreakMode = .byTruncatingTail
    }
    return shown
  }

  private func image(for look: GlassLook) -> UIImage? {
    if let symbol = look.text("symbol") { return UIImage(systemName: symbol) }
    return look.whole("icon").flatMap(GlassIcon.image)
  }

  private func style(_ name: String?) -> UIButton.Configuration {
    switch name {
    case "prominent": return .prominentGlass()
    case "plain": return .plain()
    case "filled": return filled()
    default: return .glass()
    }
  }

  private func filled() -> UIButton.Configuration {
    var shown = UIButton.Configuration.filled()
    shown.background.backgroundInsets = .init(top: 4, leading: 4, bottom: 4, trailing: 4)
    return shown
  }
}
