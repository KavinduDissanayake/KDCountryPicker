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
    public var allowedCountries: [String]  // Empty means all countries allowed
    public var excludedCountries: [String] // ISO codes excluded from picker
    public var showFavorites: Bool
    public var showAutoDetect: Bool
    public var showRecents: Bool
    public var maxRecentCountries: Int

    // UI Customization properties
    public var flagSize: CGFloat
    public var rowHeight: CGFloat?
    public var rowPadding: EdgeInsets
    public var searchBarPlaceholder: String
    public var searchBarCornerRadius: CGFloat
    public var searchBarBackgroundColor: Color
    public var searchBarTextColor: Color
    public var searchBarFont: Font
    public var listBackgroundColor: Color
    public var headerFont: Font
    public var headerTextColor: Color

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
        allowedCountries: [String] = [],
        excludedCountries: [String] = [],
        showFavorites: Bool = true,
        showAutoDetect: Bool = true,
        showRecents: Bool = true,
        maxRecentCountries: Int = 5,
        flagSize: CGFloat = 25,
        rowHeight: CGFloat? = nil,
        rowPadding: EdgeInsets = EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0),
        searchBarPlaceholder: String = "Search...",
        searchBarCornerRadius: CGFloat = 8,
        searchBarBackgroundColor: Color = .platformSystemGray5,
        searchBarTextColor: Color = .primary,
        searchBarFont: Font = .system(size: 17),
        listBackgroundColor: Color = .clear,
        headerFont: Font = .headline,
        headerTextColor: Color = .secondary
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
        self.allowedCountries = allowedCountries
        self.excludedCountries = excludedCountries
        self.showFavorites = showFavorites
        self.showAutoDetect = showAutoDetect
        self.showRecents = showRecents
        self.maxRecentCountries = maxRecentCountries
        self.flagSize = flagSize
        self.rowHeight = rowHeight
        self.rowPadding = rowPadding
        self.searchBarPlaceholder = searchBarPlaceholder
        self.searchBarCornerRadius = searchBarCornerRadius
        self.searchBarBackgroundColor = searchBarBackgroundColor
        self.searchBarTextColor = searchBarTextColor
        self.searchBarFont = searchBarFont
        self.listBackgroundColor = listBackgroundColor
        self.headerFont = headerFont
        self.headerTextColor = headerTextColor
    }
}

// MARK: - Cross-Platform Color Helpers
extension Color {
    public static var platformSecondaryBackground: Color {
        #if canImport(UIKit) && !os(watchOS)
        #if os(tvOS)
        return Color.gray.opacity(0.2)
        #else
        return Color(uiColor: .secondarySystemBackground)
        #endif
        #elseif canImport(AppKit)
        return Color(NSColor.windowBackgroundColor)
        #else
        return Color.gray.opacity(0.15)
        #endif
    }

    public static var platformSystemGray5: Color {
        #if canImport(UIKit) && !os(watchOS)
        #if os(tvOS)
        return Color.gray.opacity(0.25)
        #else
        return Color(uiColor: .systemGray5)
        #endif
        #elseif canImport(AppKit)
        return Color(NSColor.controlBackgroundColor)
        #else
        return Color.gray.opacity(0.2)
        #endif
    }
}
