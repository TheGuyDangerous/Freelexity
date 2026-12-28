import UIKit

final class GlassTabs: UITabBar, UITabBarDelegate, GlassPart {
  private let send: GlassFactory.Send
  private var titles: [String] = []

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    if #available(iOS 17, *) { traitOverrides.horizontalSizeClass = .compact }
    delegate = self
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    tintColor = .label
    let tabs = look.parts("tabs")
    let newTitles = tabs.map { $0.text("title") ?? "" }
    if newTitles != titles {
      titles = newTitles
      items = tabs.enumerated().map { index, tab in item(tab, tag: index) }
    }
    let selected = items?.first { $0.tag == look.whole("selected") }
    if selectedItem != selected { selectedItem = selected }
  }

  private func item(_ tab: GlassLook, tag: Int) -> UITabBarItem {
    let image = tab.whole("icon").flatMap { GlassIcon.image($0, size: 28) }
    let item = UITabBarItem(title: nil, image: image, tag: tag)
    item.accessibilityLabel = tab.text("title")
    return item
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) { send(item.tag) }
}
