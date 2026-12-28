import UIKit

final class GlassTabs: UIView, UITabBarDelegate, GlassPart {
  private static let barSize = CGSize(width: 360, height: 64)
  private let bar = UITabBar()
  private let send: GlassFactory.Send
  private var titles: [String] = []

  init(send: @escaping GlassFactory.Send) {
    self.send = send
    super.init(frame: .zero)
    if #available(iOS 17, *) { bar.traitOverrides.horizontalSizeClass = .regular }
    bar.delegate = self
    addSubview(bar)
  }

  required init?(coder: NSCoder) { nil }

  override func layoutSubviews() {
    super.layoutSubviews()
    let left = (bounds.width - Self.barSize.width) / 2
    bar.frame = CGRect(origin: CGPoint(x: left, y: 0), size: Self.barSize)
  }

  func show(_ look: GlassLook) {
    bar.semanticContentAttribute = semanticContentAttribute
    let tabs = look.parts("tabs")
    let newTitles = tabs.map { $0.text("title") ?? "" }
    if newTitles != titles {
      titles = newTitles
      bar.items = tabs.enumerated().map { index, tab in item(tab, tag: index) }
    }
    if let selected = look.whole("selected"), selected != bar.selectedItem?.tag { open(selected) }
  }

  private func item(_ tab: GlassLook, tag: Int) -> UITabBarItem {
    let item = UITabBarItem(
      title: nil, image: tab.whole("icon").flatMap { GlassIcon.image($0) },
      selectedImage: tab.whole("selectedIcon").flatMap { GlassIcon.image($0) })
    item.tag = tag
    return item
  }

  private func open(_ index: Int) {
    bar.selectedItem = bar.items?.first { $0.tag == index }
    let isStill = window == nil || UIAccessibility.isReduceMotionEnabled
    guard #available(iOS 17, *), !isStill else { return nameOnly(index) }
    UIView.animate(springDuration: 0.45, bounce: 0.15) {
      nameOnly(index)
      bar.layoutIfNeeded()
    }
  }

  private func nameOnly(_ index: Int) {
    for item in bar.items ?? [] {
      item.title = item.tag == index ? titles[index] : nil
      item.accessibilityLabel = titles[item.tag]
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    open(item.tag)
    send(item.tag)
  }
}
