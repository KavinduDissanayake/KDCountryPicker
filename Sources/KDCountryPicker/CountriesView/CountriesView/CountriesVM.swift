import Foundation
import SwiftUI

class CountriesVM: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            searchWithText()
        }
    }
    
    @Published var selectedCountryModel: CountryModel? = nil
    @Published var filteredCountryList: [CountryModel] = []
    @Published var tempList: [CountryModel] = []
    @Published var favoriteCountries: [CountryModel] = []
    @Published var autoDetectedCountry: CountryModel? = nil
    
    var config: CountryPickerConfig

    init(selectedCountryModel: CountryModel? = nil, config: CountryPickerConfig = CountryPickerConfig()) {
        self.selectedCountryModel = selectedCountryModel
        self.config = config
        
        // Initialize list and mark current selection
        var list = staticCountryList
        if let selected = selectedCountryModel {
            for i in 0..<list.count {
                if list[i] == selected {
                    list[i].isSelected = true
                }
            }
        }
        
        self.tempList = list
        self.filteredCountryList = list
        
        // Setup Pinned Favorites
        if config.showFavorites {
            self.favoriteCountries = list.filter { item in
                config.favoriteCountries.map { $0.uppercased() }.contains(item.isoCode.uppercased())
            }
        }
        
        // Setup Auto-detected Country based on Device Locale Region
        if config.showAutoDetect, let region = Locale.current.regionCode {
            if var auto = list.first(where: { $0.isoCode.uppercased() == region.uppercased() }) {
                // If it is the selected one, mark it as selected
                if let selected = selectedCountryModel, auto == selected {
                    auto.isSelected = true
                }
                self.autoDetectedCountry = auto
            }
        }
    }
    
    // Grouped countries for A-Z section grouping
    var groupedCountries: [(letter: String, countries: [CountryModel])] {
        let dict = Dictionary(grouping: filteredCountryList) { country in
            String(country.country?.first ?? "#").uppercased()
        }
        return dict.map { (letter: $0.key, countries: $0.value) }
            .sorted { $0.letter < $1.letter }
    }
    
    // Centralized selection update logic
    func selectCountry(_ country: CountryModel) {
        selectedCountryModel = country
        
        // Update tempList
        for i in 0..<tempList.count {
            tempList[i].isSelected = (tempList[i] == country)
        }
        
        // Update filteredList
        for i in 0..<filteredCountryList.count {
            filteredCountryList[i].isSelected = (filteredCountryList[i] == country)
        }
        
        // Update favorites
        for i in 0..<favoriteCountries.count {
            favoriteCountries[i].isSelected = (favoriteCountries[i] == country)
        }
        
        // Update auto-detected
        if var auto = autoDetectedCountry {
            auto.isSelected = (auto == country)
            autoDetectedCountry = auto
        }
    }
}

extension CountriesVM {
    func searchWithText() {
        if searchText.isEmpty {
            filteredCountryList = tempList
        } else {
            filteredCountryList = tempList.filter { country in
                (country.country?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                (country.digitCode.contains(searchText)) ||
                (country.isoCode.localizedCaseInsensitiveContains(searchText))
            }
        }
    }
}

