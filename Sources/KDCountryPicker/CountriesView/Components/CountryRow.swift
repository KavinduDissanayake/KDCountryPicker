import SwiftUI

struct CountryRow: View {
    var countryModel: CountryModel
    var config: CountryPickerConfig

    var body: some View {
        HStack(spacing: 12) {
            if countryModel.isSelected {
                Image(systemName: "checkmark")
                    .foregroundColor(config.checkmarkColor)
                    .font(config.font)
            }

            if config.showFlag, let flag = countryModel.flag {
                Text(flag)
                    .font(.system(size: config.flagSize))
                    .accessibilityHidden(true)
            }

            Text(countryModel.country ?? countryModel.isoCode)
                .font(config.font)
                .foregroundColor(config.textColor)

            Spacer()

            if config.showDialingCode, let dialCode = countryModel.dialingCode {
                Text(dialCode)
                    .font(config.dialingCodeFont)
                    .foregroundColor(config.dialingCodeColor)
            }
        }
        .contentShape(Rectangle())
        .padding(config.rowPadding)
        .frame(height: config.rowHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityAddTraits(countryModel.isSelected ? [.isButton, .isSelected] : [.isButton])
    }

    private var accessibilityDescription: String {
        let name = countryModel.country ?? countryModel.isoCode
        if config.showDialingCode, let code = countryModel.dialingCode {
            return "\(name), \(code)"
        }
        return name
    }
}
