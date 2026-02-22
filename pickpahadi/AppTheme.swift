import SwiftUI

enum AppPalette {
    static let background = Color.black
    static let surface = Color(white: 0.10)
    static let surfaceRaised = Color(white: 0.16)

    static let card = Color(white: 0.95)
    static let cardSecondary = Color(white: 0.88)

    static let ink = Color.black
    static let muted = Color.gray.opacity(0.72)
    static let subtext = Color.gray.opacity(0.84)

    static let borderSoft = Color.gray.opacity(0.25)
    static let borderStrong = Color.gray.opacity(0.45)

    static let pillIdle = Color.gray.opacity(0.16)
    static let tabIdle = Color.gray.opacity(0.58)
}

enum AppType {
    static let hero = Font.custom("Georgia-Bold", size: 34)
    static let profileHero = Font.custom("Georgia-Bold", size: 36)
    static let sectionTitle = Font.custom("AvenirNext-DemiBold", size: 18)
    static let body = Font.custom("AvenirNext-Regular", size: 15)
    static let bodyStrong = Font.custom("AvenirNext-DemiBold", size: 15)
    static let caption = Font.custom("AvenirNext-Medium", size: 12)
    static let captionStrong = Font.custom("AvenirNext-DemiBold", size: 13)
    static let promptAnswer = Font.custom("Georgia-Bold", size: 22)
    static let statValue = Font.custom("AvenirNext-Bold", size: 22)
}
