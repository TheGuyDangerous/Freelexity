import UIKit

final class GlassSwitch: UISwitch, GlassPart {
  init(send: @escaping GlassFactory.Send) {
    super.init(frame: .zero)
    addAction(
      UIAction { action in send((action.sender as? UISwitch)?.isOn) }, for: .valueChanged)
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    onTintColor = look.color("tint")
    isEnabled = look.flag("isEnabled")
    accessibilityLabel = look.text("label")
    let value = look.flag("value")
    if value != isOn { setOn(value, animated: window != nil) }
  }
}
