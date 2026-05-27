//
//  Color+Hex.swift
//  HabitTracker
//
//  Habits store their accent colour as a hex string so the palette is stable
//  across launches and easy to persist in Core Data.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r, g, b, a: UInt64
        switch cleaned.count {
        case 3: // RGB (12-bit)
            (r, g, b, a) = ((value >> 8) * 17, (value >> 4 & 0xF) * 17, (value & 0xF) * 17, 255)
        case 6: // RGB (24-bit)
            (r, g, b, a) = (value >> 16, value >> 8 & 0xFF, value & 0xFF, 255)
        case 8: // ARGB (32-bit)
            (r, g, b, a) = (value >> 16 & 0xFF, value >> 8 & 0xFF, value & 0xFF, value >> 24)
        default:
            (r, g, b, a) = (108, 92, 231, 255) // fallback to brand purple
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

/// The fixed palette offered when creating a habit.
enum HabitPalette {
    static let colors: [String] = [
        "6C5CE7", // purple
        "0984E3", // blue
        "00B894", // green
        "00CEC9", // teal
        "FDCB6E", // amber
        "E17055", // coral
        "D63031", // red
        "E84393", // pink
        "636E72"  // slate
    ]

    static let `default` = colors[0]
}
