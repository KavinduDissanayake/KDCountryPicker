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
            }
            
            Text(countryModel.country ?? "")
                .font(config.font)
                .foregroundColor(config.textColor)
            
            Spacer()
            
            if config.showDialingCode, let dialCode = countryModel.dialingCode {
                Text(dialCode)
                    .font(config.dialingCodeFont)
                    .foregroundColor(config.dialingCodeColor)
            }
        }
        .padding(config.rowPadding)
        .frame(height: config.rowHeight)
    }
}
