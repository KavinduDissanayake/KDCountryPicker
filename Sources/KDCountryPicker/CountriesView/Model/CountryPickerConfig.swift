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
