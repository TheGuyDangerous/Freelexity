import UIKit

extension UIMenu {
  convenience init(items: [GlassLook], send: @escaping GlassFactory.Send) {
    let actions = items.enumerated().map { index, item in
      UIAction(
        title: item.text("title") ?? "",
        image: item.text("symbol").flatMap { UIImage(systemName: $0) },
        attributes: item.flag("isDestructive") ? .destructive : [],
        state: item.flag("isSelected") ? .on : .off
      ) { _ in send(index) }
    }
    let locales = items.map { $0.text("locale") }
    let isMixed = Set(locales.compactMap { $0 }).count > 1
    self.init(children: isMixed ? UIMenu.byLocale(actions, locales) : actions)
  }

  private static func byLocale(_ actions: [UIAction], _ locales: [String?]) -> [UIMenuElement] {
    var children: [UIMenuElement] = []
    for (index, action) in actions.enumerated() {
      guard let locale = locales[index] else {
        children.append(action)
        continue
      }
      if index > 0, locales[index - 1] == locale { continue }
      let voices = zip(actions, locales).filter { $0.1 == locale }.map(\.0)
      let menu = UIMenu(title: name(of: locale), children: voices)
      menu.subtitle = voices.first { $0.state == .on }?.title
      children.append(menu)
    }
    return children
  }

  private static func name(of locale: String) -> String {
    Locale(identifier: locale).localizedString(forIdentifier: locale) ?? locale
  }
}
