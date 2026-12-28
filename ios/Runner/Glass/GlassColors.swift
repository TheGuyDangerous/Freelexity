import SwiftUI

@available(iOS 26.0, *)
final class GlassColors: UIButton, GlassPart, UIPopoverPresentationControllerDelegate {
  private let send: GlassFactory.Send
  private let dot = UIView()
  private var colors: [UIColor] = []
  private var picked: Int?

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    addAction(UIAction { [unowned self] _ in open() }, for: .primaryActionTriggered)
    dot.isUserInteractionEnabled = false
    dot.translatesAutoresizingMaskIntoConstraints = false
    addSubview(dot)
    NSLayoutConstraint.activate([
      dot.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
      dot.centerYAnchor.constraint(equalTo: centerYAnchor),
      dot.widthAnchor.constraint(equalToConstant: 24),
      dot.heightAnchor.constraint(equalToConstant: 24),
    ])
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    colors = look.colors("colors")
    picked = look.color("selected").flatMap(colors.firstIndex)
    accessibilityLabel = look.text("label")
    accessibilityValue = picked.map { colors[$0].accessibilityName }
  }

  private func open() {
    let grid = GlassColorGrid(colors: colors, selected: picked) { [weak self] index in
      self?.window?.rootViewController?.dismiss(animated: true)
      self?.send(index)
    }
    let page = UIHostingController(rootView: grid)
    page.sizingOptions = .preferredContentSize
    page.view.backgroundColor = .clear
    page.overrideUserInterfaceStyle = overrideUserInterfaceStyle
    page.modalPresentationStyle = .popover
    page.popoverPresentationController?.sourceView = dot
    page.popoverPresentationController?.delegate = self
    window?.rootViewController?.topPage.present(page, animated: true)
  }

  func adaptivePresentationStyle(
    for controller: UIPresentationController, traitCollection: UITraitCollection
  ) -> UIModalPresentationStyle { .none }
}
