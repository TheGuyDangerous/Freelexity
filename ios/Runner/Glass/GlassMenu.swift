import UIKit

extension UIMenu {
  convenience init(items: [GlassLook], send: @escaping GlassFactory.Send) {
    let actions = items.enumerated().map { index, item in
      UIAction(
        title: item.text("title") ?? "",
        image: item.whole("icon").flatMap { GlassIcon.image($0) },
        attributes: item.flag("isDestructive") ? .destructive : [],
        state: item.flag("isSelected") ? .on : .off
      ) { _ in send(index) }
    }
    self.init(children: actions)
  }
}
