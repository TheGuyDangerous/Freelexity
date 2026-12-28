import CoreText
import Flutter
import UIKit

enum GlassIcon {
  private static let asset = "packages/iconsax/lib/assets/fonts/iconsax.ttf"

  private static let descriptor: CTFontDescriptor? = {
    let key = FlutterDartProject.lookupKey(forAsset: asset)
    guard
      let url = Bundle.main.url(forResource: key, withExtension: nil),
      let found = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor]
    else { return nil }
    return found.first
  }()

  static func image(_ code: Int, size: CGFloat = 24) -> UIImage? {
    guard let descriptor else { return nil }
    let font = CTFontCreateWithFontDescriptor(descriptor, size, nil)
    var letter = UniChar(truncatingIfNeeded: code)
    var glyph = CGGlyph()
    guard CTFontGetGlyphsForCharacters(font, &letter, &glyph, 1),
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
