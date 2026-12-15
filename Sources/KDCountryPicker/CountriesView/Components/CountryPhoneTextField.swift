//
//  CountryPhoneTextField.swift
//  KDCountryPicker
//
//  Created by Kavindu Dissanayake on 2026-12-15.
//

import SwiftUI

/// Utility for formatting selected country + subscriber number into clean E.164 strings.
public enum CountryPhoneFormatter {
    /// Extracts ASCII digits (`0`–`9`) only from a raw phone number input for strict E.164 compliance.
    public static func digitsOnly(_ input: String) -> String {
        String(input.filter { $0.isASCII && $0.isNumber })
    }

    /// Formats a `CountryModel` and raw phone string into an E.164 phone number (e.g. `"+94771234567"`).
    /// Leading trunk zero (e.g. `"077 123 4567"`) is stripped automatically when `stripLeadingZero` is `true`.
    public static func e164String(
        country: CountryModel,
        rawPhoneNumber: String,
        stripLeadingZero: Bool = true
    ) -> String {
        var digits = digitsOnly(rawPhoneNumber)
        if stripLeadingZero {
            while digits.hasPrefix("0") {
                digits.removeFirst()
            }
        }
        let code = digitsOnly(country.digitCode)
        guard !code.isEmpty else { return digits }
        return digits.isEmpty ? "+\(code)" : "+\(code)\(digits)"
    }
}

/// A ready-to-use inline phone input field pairing a tappable country-code pill with a phone number `TextField`.
public struct CountryPhoneTextField: View {
    @Binding private var country: CountryModel
    @Binding private var phoneNumber: String

    private let placeholder: String
    private let config: CountryPickerConfig
    private let onE164Change: ((String) -> Void)?

    @State private var isPickerPresented = false

    public init(
        country: Binding<CountryModel>,
        phoneNumber: Binding<String>,
        placeholder: String = "Phone number",
        config: CountryPickerConfig = CountryPickerConfig(),
        onE164Change: ((String) -> Void)? = nil
    ) {
        self._country = country
        self._phoneNumber = phoneNumber
        self.placeholder = placeholder
        self.config = config
        self.onE164Change = onE164Change
    }

    public var e164PhoneNumber: String {
        CountryPhoneFormatter.e164String(country: country, rawPhoneNumber: phoneNumber)
    }

    public var body: some View {
        HStack(spacing: 10) {
            Button {
                isPickerPresented = true
            } label: {
                HStack(spacing: 6) {
                    if config.showFlag, let flag = country.flag {
                        Text(flag)
                            .font(.system(size: min(config.flagSize, 22)))
                    }
                    Text(country.dialingCode ?? country.isoCode)
                        .font(config.dialingCodeFont)
                        .foregroundColor(config.textColor)
                    Image(systemName: "chevron.down")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(config.searchBarBackgroundColor)
                .cornerRadius(config.searchBarCornerRadius)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityLabel("Selected country \(country.country ?? country.isoCode), \(country.dialingCode ?? "")")

            TextField(placeholder, text: $phoneNumber)
                .font(config.font)
                .foregroundColor(config.textColor)
                #if os(iOS)
                .keyboardType(.phonePad)
                #endif
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(config.searchBarBackgroundColor)
                .cornerRadius(config.searchBarCornerRadius)
                .onChange(of: phoneNumber) { _ in
                    onE164Change?(e164PhoneNumber)
                }
                .onChange(of: country) { _ in
                    onE164Change?(e164PhoneNumber)
                }
        }
        .sheet(isPresented: $isPickerPresented) {
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Close") {
                        isPickerPresented = false
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
                CountriesView(
                    selection: $country,
                    config: config
                ) { _ in
                    isPickerPresented = false
                }
            }
        }
    }
}
