import XCTest
@testable import KDCountryPicker

final class KDCountryPickerTests: XCTestCase {
    
    // Test 1: Config Default Values
    func testConfigDefaultValues() {
        let config = CountryPickerConfig()
        XCTAssertTrue(config.showFlag)
        XCTAssertTrue(config.showDialingCode)
        XCTAssertEqual(config.textColor, .primary)
        XCTAssertEqual(config.favoriteCountries, [])
        XCTAssertTrue(config.showFavorites)
        XCTAssertTrue(config.showAutoDetect)
        XCTAssertTrue(config.showRecents)
        XCTAssertEqual(config.maxRecentCountries, 5)

        // Assert new styling configuration default values
        XCTAssertEqual(config.flagSize, 25)
        XCTAssertNil(config.rowHeight)
        XCTAssertEqual(config.searchBarPlaceholder, "Search...")
        XCTAssertEqual(config.searchBarCornerRadius, 8)
        XCTAssertEqual(config.searchBarBackgroundColor, .platformSystemGray5)
        XCTAssertEqual(config.searchBarTextColor, .primary)
        XCTAssertEqual(config.listBackgroundColor, .clear)
        XCTAssertEqual(config.headerTextColor, .secondary)
    }
    
    // Test 2: Search with Text (Name, Dialing Code, ISO Code)
    func testSearchFiltering() {
        let vm = CountriesVM()
        
        // Search by country name (case insensitive)
        vm.searchText = "United States"
        XCTAssertFalse(vm.filteredCountryList.isEmpty)
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "US" })
        
        // Search by dialing code (digit code)
        vm.searchText = "94"
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "LK" })
        
        // Search by ISO code
        vm.searchText = "gb"
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "GB" })
    }
    
    // Test 3: Pinned Favorites Configuration
    func testFavoriteCountries() {
        let config = CountryPickerConfig(favoriteCountries: ["LK", "US", "GB"])
        let vm = CountriesVM(config: config)
        
        XCTAssertEqual(vm.favoriteCountries.count, 3)
        XCTAssertTrue(vm.favoriteCountries.contains { $0.isoCode == "LK" })
        XCTAssertTrue(vm.favoriteCountries.contains { $0.isoCode == "US" })
        XCTAssertTrue(vm.favoriteCountries.contains { $0.isoCode == "GB" })
    }
    
    // Test 4: Selection Update Logic
    func testSelectCountry() {
        let config = CountryPickerConfig(favoriteCountries: ["LK"])
        let vm = CountriesVM(config: config)
        
        // Let's find Sri Lanka in the list
        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }) else {
            XCTFail("LK not found in country list")
            return
        }
        
        vm.selectCountry(lkCountry)
        
        // Check selection updates in all relevant lists
        XCTAssertEqual(vm.selectedCountryModel, lkCountry)
        
        let selectedInTempList = vm.tempList.first(where: { $0.isoCode == "LK" })
        XCTAssertTrue(selectedInTempList?.isSelected ?? false)
        
        let selectedInFilteredList = vm.filteredCountryList.first(where: { $0.isoCode == "LK" })
        XCTAssertTrue(selectedInFilteredList?.isSelected ?? false)
        
        let selectedInFavorites = vm.favoriteCountries.first(where: { $0.isoCode == "LK" })
        XCTAssertTrue(selectedInFavorites?.isSelected ?? false)
    }
    
    // Test 5: Alphabetical/Grouped Countries Sorting
    func testGroupedCountries() {
        let vm = CountriesVM()
        let groups = vm.groupedCountries
        
        XCTAssertFalse(groups.isEmpty)
        
        // Verify groups are sorted alphabetically by letter
        for i in 0..<(groups.count - 1) {
            XCTAssertLessThan(groups[i].letter, groups[i + 1].letter)
        }
        
        // Verify countries within each group are sorted by name
        for group in groups {
            for j in 0..<(group.countries.count - 1) {
                let name1 = group.countries[j].country ?? ""
                let name2 = group.countries[j + 1].country ?? ""
                XCTAssertLessThanOrEqual(name1, name2)
            }
        }
    }
    
    // Test 6: Auto-detect Country
    func testAutoDetectCountry() {
        let config = CountryPickerConfig(showAutoDetect: true)
        let vm = CountriesVM(config: config)
        
        if let region = Locale.current.regionCode {
            XCTAssertNotNil(vm.autoDetectedCountry)
            XCTAssertEqual(vm.autoDetectedCountry?.isoCode.uppercased(), region.uppercased())
        } else {
            XCTAssertNil(vm.autoDetectedCountry)
        }
    }
    
    // Test 7: Backward Compatibility of CountriesView Initializer
    func testBackwardCompatibleInitializer() {
        let model = CountryModel(isoCode: "LK", digitCode: "94")
        
        // Old syntax: CountriesView(selectedCountryModel: model, getSelectedModel: { ... })
        let view1 = CountriesView(selectedCountryModel: model, getSelectedModel: { selected in
            XCTAssertEqual(selected.isoCode, "LK")
        })
        XCTAssertNotNil(view1)
        
        // Old syntax with trailing closure: CountriesView(selectedCountryModel: model) { ... }
        let view2 = CountriesView(selectedCountryModel: model) { selected in
            XCTAssertEqual(selected.isoCode, "LK")
        }
        XCTAssertNotNil(view2)
    }

    // MARK: - Recently Used Countries

    private func makeIsolatedStore() -> RecentCountriesStore {
        let suiteName = "KDCountryPickerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        return RecentCountriesStore(defaults: defaults)
    }

    // Test 8: A selected country is added to Recents
    func testRecentCountriesAddedOnSelection() {
        let vm = CountriesVM(recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }) else {
            XCTFail("LK not found in country list")
            return
        }

        vm.selectCountry(lkCountry)

        XCTAssertEqual(vm.recentCountries.count, 1)
        XCTAssertEqual(vm.recentCountries.first?.isoCode, "LK")
    }

    // Test 9: Recents are ordered most-recent-first and de-duplicated
    func testRecentCountriesOrderingAndDeduping() {
        let vm = CountriesVM(recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }),
              let usCountry = vm.tempList.first(where: { $0.isoCode == "US" }) else {
            XCTFail("Expected countries not found in country list")
            return
        }

        vm.selectCountry(lkCountry)
        vm.selectCountry(usCountry)
        vm.selectCountry(lkCountry)

        XCTAssertEqual(vm.recentCountries.map { $0.isoCode }, ["LK", "US"])
    }

    // Test 10: Recents respect the configured max count
    func testRecentCountriesRespectsMaxLimit() {
        let config = CountryPickerConfig(maxRecentCountries: 2)
        let vm = CountriesVM(config: config, recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }),
              let usCountry = vm.tempList.first(where: { $0.isoCode == "US" }),
              let gbCountry = vm.tempList.first(where: { $0.isoCode == "GB" }) else {
            XCTFail("Expected countries not found in country list")
            return
        }

        vm.selectCountry(lkCountry)
        vm.selectCountry(usCountry)
        vm.selectCountry(gbCountry)

        XCTAssertEqual(vm.recentCountries.count, 2)
        XCTAssertEqual(vm.recentCountries.map { $0.isoCode }, ["GB", "US"])
    }

    // Test 11: Recents persist across CountriesVM instances sharing a store
    func testRecentCountriesPersistAcrossInstances() {
        let suiteName = "KDCountryPickerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!

        let vm1 = CountriesVM(recentCountriesStore: RecentCountriesStore(defaults: defaults))
        guard let lkCountry = vm1.tempList.first(where: { $0.isoCode == "LK" }) else {
            XCTFail("LK not found in country list")
            return
        }
        vm1.selectCountry(lkCountry)

        let vm2 = CountriesVM(recentCountriesStore: RecentCountriesStore(defaults: defaults))
        XCTAssertEqual(vm2.recentCountries.map { $0.isoCode }, ["LK"])
    }

    // Test 12: isSelected flag stays in sync within the Recents list
    func testRecentCountriesIsSelectedFlagUpdates() {
        let vm = CountriesVM(recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }),
              let usCountry = vm.tempList.first(where: { $0.isoCode == "US" }) else {
            XCTFail("Expected countries not found in country list")
            return
        }

        vm.selectCountry(lkCountry)
        vm.selectCountry(usCountry)

        let recentLK = vm.recentCountries.first(where: { $0.isoCode == "LK" })
        let recentUS = vm.recentCountries.first(where: { $0.isoCode == "US" })
        XCTAssertFalse(recentLK?.isSelected ?? true)
        XCTAssertTrue(recentUS?.isSelected ?? false)
    }

    // Test 13: Recents tracking can be disabled via config
    func testRecentCountriesDisabledWhenConfigOff() {
        let config = CountryPickerConfig(showRecents: false)
        let vm = CountriesVM(config: config, recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }) else {
            XCTFail("LK not found in country list")
            return
        }

        vm.selectCountry(lkCountry)

        XCTAssertTrue(vm.recentCountries.isEmpty)
    }
}
