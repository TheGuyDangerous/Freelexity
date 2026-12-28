import UIKit

final class GlassTabs: UITabBar, UITabBarDelegate, GlassPart {
  private let send: GlassFactory.Send
  private var titles: [String] = []

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    if #available(iOS 17, *) { traitOverrides.horizontalSizeClass = .regular }
    delegate = self
  }

  required init?(coder: NSCoder) { nil }

  func show(_ look: GlassLook) {
    let tabs = look.parts("tabs")
    let newTitles = tabs.map { $0.text("title") ?? "" }
    if newTitles != titles {
      titles = newTitles
      items = tabs.enumerated().map { index, tab in item(tab, tag: index) }
    }
    if let selected = look.whole("selected"), selected != selectedItem?.tag { open(selected) }
  }

  private func item(_ tab: GlassLook, tag: Int) -> UITabBarItem {
    let item = UITabBarItem(
      title: nil, image: tab.whole("icon").flatMap { GlassIcon.image($0) },
      selectedImage: tab.whole("selectedIcon").flatMap { GlassIcon.image($0) })
    item.tag = tag
    item.accessibilityLabel = tab.text("title")
    return item
  }

  private func open(_ index: Int) {
    selectedItem = items?.first { $0.tag == index }
    let isStill = window == nil || UIAccessibility.isReduceMotionEnabled
    guard #available(iOS 17, *), !isStill else { return nameOnly(index) }
    UIView.animate(springDuration: 0.45, bounce: 0.15) {
      nameOnly(index)
      layoutIfNeeded()
    }
  }

  private func nameOnly(_ index: Int) {
    for item in items ?? [] { item.title = item.tag == index ? titles[index] : nil }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    open(item.tag)
    send(item.tag)
  }
}
