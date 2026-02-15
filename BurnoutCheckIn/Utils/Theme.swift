import SwiftUI

enum Theme {
    static let bg = Color(red: 0.06, green: 0.07, blue: 0.10)          // фон
    static let card = Color(red: 0.11, green: 0.12, blue: 0.18)        // карточки
    static let text = Color.white
    static let subtext = Color.white.opacity(0.75)

    static let accent = Color(red: 0.35, green: 0.78, blue: 0.55)      // приятный зелёный
    static let accent2 = Color(red: 0.37, green: 0.55, blue: 0.95)     // синий для градиента

    static let corner: CGFloat = 18
}
