import CoreText
import Foundation
import SwiftUI

// Registers Lora and WorkSans fonts before any view renders.
// Called from MirrorApp.init() so fonts are available on first frame.
enum FontLoader {
    static func registerAll() {
        let names = [
            "Lora-Regular", "Lora-Italic", "Lora-Bold", "Lora-BoldItalic",
            "Lora-Medium", "Lora-MediumItalic", "Lora-SemiBold", "Lora-SemiBoldItalic",
            "WorkSans-Regular", "WorkSans-Medium", "WorkSans-SemiBold", "WorkSans-Bold",
            "WorkSans-Italic", "WorkSans-Light", "WorkSans-Thin", "WorkSans-Black",
        ]
        for name in names {
            guard let url = Bundle.main.url(forResource: name, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
    }
}
