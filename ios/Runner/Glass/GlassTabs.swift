import UIKit

final class GlassTabs: UITabBar, UITabBarDelegate, GlassPart {
  private let send: GlassFactory.Send
  private var titles: [String] = []

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    delegate = self
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    let newTitles = look.texts("titles")
    if newTitles != titles {
      titles = newTitles
      items = zip(titles, look.texts("symbols")).enumerated().map { index, tab in
        UITabBarItem(title: tab.0, image: UIImage(systemName: tab.1), tag: index)
      }
    }
    let selected = items?.first { $0.tag == look.whole("selected") }
    if selectedItem != selected { selectedItem = selected }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) { send(item.tag) }
}
