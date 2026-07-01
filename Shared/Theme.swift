//
//  Theme.swift
//  StreakCalendar (Shared)
//
//  Color helpers and the preset palette used by the picker.
//

import SwiftUI

extension Color {
    /// Create a Color from a hex string ("#RRGGBB" or "#RRGGBBAA").
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        var rgb: UInt64 = 0
        Scanner(string: s).scanHexInt64(&rgb)
        let r, g, b, a: Double
        switch s.count {
        case 8: // RRGGBBAA
            r = Double((rgb >> 24) & 0xFF) / 255
            g = Double((rgb >> 16) & 0xFF) / 255
            b = Double((rgb >> 8) & 0xFF) / 255
            a = Double(rgb & 0xFF) / 255
        default: // RRGGBB
            r = Double((rgb >> 16) & 0xFF) / 255
            g = Double((rgb >> 8) & 0xFF) / 255
            b = Double(rgb & 0xFF) / 255
            a = 1
        }
        self = Color(.sRGB, red: r, green: g, blue: b, opacity: a)
    }
}

/// Curated color options for tasks and the accent color.
enum Palette {
    static let options: [String] = [
        "#FF7A45", "#FF4D6D", "#F72585", "#7209B7",
        "#4361EE", "#4CC9F0", "#06D6A0", "#2EC4B6",
        "#FFD166", "#F4A261", "#8AC926", "#118AB2"
    ]
}

/// Fixed KPI accent colors so the app and widget match.
enum KPIColor {
    static let streak = "#FF7A45"      // flame
    static let best   = "#FFD166"      // trophy
    static let rate   = "#06D6A0"      // completion
    static let today  = "#4361EE"      // today's progress
}
