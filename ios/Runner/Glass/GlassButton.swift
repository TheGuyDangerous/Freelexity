import UIKit

@available(iOS 26.0, *)
final class GlassButton: UIButton, GlassPart {
  private let send: GlassFactory.Send

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    addAction(UIAction { _ in send(nil) }, for: .primaryActionTriggered)
    showsLargeContentViewer = true
    addInteraction(UILargeContentViewerInteraction())
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    configuration = configuration(for: look)
    isEnabled = look.flag("isEnabled")
    accessibilityLabel = look.text("label")
    largeContentTitle = look.text("label")
    menu = look.parts("menu").isEmpty ? nil : UIMenu(items: look.parts("menu"), send: send)
    showsMenuAsPrimaryAction = menu != nil
  }

  private func configuration(for look: GlassLook) -> UIButton.Configuration {
    var shown = style(look.text("style"))
    let size = look.number("size") ?? 17
    shown.image = look.text("symbol").flatMap { UIImage(systemName: $0) }
    shown.preferredSymbolConfigurationForImage = .init(pointSize: size, weight: .medium)
    shown.symbolContentTransition = UISymbolContentTransition(.replace)
    shown.imagePadding = 6
    shown.showsActivityIndicator = look.flag("isBusy")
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

  private func style(_ name: String?) -> UIButton.Configuration {
    switch name {
    case "prominent": return .prominentGlass()
    case "plain": return .plain()
    default: return .glass()
    }
  }
}
