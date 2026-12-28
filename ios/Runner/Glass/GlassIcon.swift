import CoreText
import Flutter
import UIKit

enum GlassIcon {
  private static let size: CGFloat = 24
  private static let asset = "packages/iconsax/lib/assets/fonts/iconsax.ttf"

  private static let font: CTFont? = {
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard
      let url = Bundle.main.url(forResource: key, withExtension: nil),
      let found = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
      let first = found.first
    else { return nil }
    return CTFontCreateWithFontDescriptor(first, size, nil)
  }()

  static func image(_ code: Int) -> UIImage? {
    var letter = UniChar(truncatingIfNeeded: code)
    var glyph = CGGlyph()
    guard let font, CTFontGetGlyphsForCharacters(font, &letter, &glyph, 1),
      let shape = CTFontCreatePathForGlyph(font, glyph, nil)
    else { return nil }
    let box = shape.boundingBoxOfPath
    return UIGraphicsImageRenderer(size: CGSize(width: size, height: size)).image { drawing in
      let context = drawing.cgContext
      context.translateBy(x: size / 2, y: size / 2)
      context.scaleBy(x: 1, y: -1)
      context.translateBy(x: -box.midX, y: -box.midY)
      context.addPath(shape)
      context.fillPath()
    }.withRenderingMode(.alwaysTemplate)
  }
}
