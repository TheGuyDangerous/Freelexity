import UIKit

@available(iOS 26.0, *)
final class GlassSlider: UISlider, GlassPart {
  init(send: @escaping GlassFactory.Send) {
    super.init(frame: .zero)
    addAction(
      UIAction { [unowned self] _ in
        send(value)
        if !isTracking { send(["end": value]) }
      }, for: .valueChanged)
    addAction(
      UIAction { [unowned self] _ in send(["end": value]) },
      for: [.touchUpInside, .touchUpOutside, .touchCancel])
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    minimumValue = Float(look.number("min") ?? 0)
    maximumValue = Float(look.number("max") ?? 1)
    minimumTrackTintColor = look.color("tint")
    isEnabled = look.flag("isEnabled")
    accessibilityLabel = look.text("label")
    showSteps(look.whole("divisions"))
    if !isTracking { value = Float(look.number("value") ?? 0) }
  }

  private func showSteps(_ steps: Int?) {
    guard let steps else { return trackConfiguration = nil }
    if trackConfiguration?.ticks.count == steps + 1 { return }
    trackConfiguration = .init(allowsTickValuesOnly: true, numberOfTicks: steps + 1)
  }
}
