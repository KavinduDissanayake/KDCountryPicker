//
//  CountryPickerConfig.swift
//  KDCountryPicker
//
//  Created by Kavindu Dissanayake on 2026-07-27.
//

import SwiftUI

/// Configuration class for customizing the KDCountryPicker appearance and behaviors.
public class CountryPickerConfig {
    public var showFlag: Bool
    public var showDialingCode: Bool
    public var textColor: Color
    public var dialingCodeColor: Color
    public var checkmarkColor: Color
    public var font: Font
    public var flagFont: Font
    public var dialingCodeFont: Font
    public var favoriteCountries: [String] // ISO codes (e.g. ["LK", "US", "GB"])
    public var showFavorites: Bool
    public var showAutoDetect: Bool
    
    public init(
        showFlag: Bool = true,
        showDialingCode: Bool = true,
        textColor: Color = .primary,
        dialingCodeColor: Color = .secondary,
        checkmarkColor: Color = .blue,
        font: Font = .body,
        flagFont: Font = .title3,
        dialingCodeFont: Font = .body,
        favoriteCountries: [String] = [],
        showFavorites: Bool = true,
        showAutoDetect: Bool = true
    ) {
        self.showFlag = showFlag
        self.showDialingCode = showDialingCode
        self.textColor = textColor
        self.dialingCodeColor = dialingCodeColor
        self.checkmarkColor = checkmarkColor
        self.font = font
        self.flagFont = flagFont
        self.dialingCodeFont = dialingCodeFont
        self.favoriteCountries = favoriteCountries
        self.showFavorites = showFavorites
        self.showAutoDetect = showAutoDetect
    }
}

// MARK: - Cross-Platform Color Helpers
extension Color {
    static var platformSecondaryBackground: Color {
        #if canImport(UIKit)
        return Color(uiColor: .secondarySystemBackground)
        #elseif canImport(AppKit)
        return Color(nsColor: .windowBackgroundColor)
        #else
        return Color.gray.opacity(0.15)
        #endif
    }
    
    static var platformSystemGray5: Color {
        #if canImport(UIKit)
        return Color(uiColor: .systemGray5)
        #elseif canImport(AppKit)
        return Color(nsColor: .controlBackgroundColor)
        #else
        return Color.gray.opacity(0.2)
        #endif
    }
}
