import XCTest
import SwiftUI
@testable import KDCountryPicker

final class KDCountryPickerTests: XCTestCase {

    // Test 1: Config Default Values
    func testConfigDefaultValues() {
        let config = CountryPickerConfig()
        XCTAssertTrue(config.showFlag)
        XCTAssertTrue(config.showDialingCode)
        XCTAssertEqual(config.textColor, .primary)
        XCTAssertEqual(config.favoriteCountries, [])
        XCTAssertEqual(config.allowedCountries, [])
        XCTAssertEqual(config.excludedCountries, [])
        XCTAssertTrue(config.showFavorites)
        XCTAssertTrue(config.showAutoDetect)
        XCTAssertTrue(config.showRecents)
        XCTAssertEqual(config.maxRecentCountries, 5)

        XCTAssertEqual(config.flagSize, 25)
        XCTAssertNil(config.rowHeight)
        XCTAssertEqual(config.searchBarPlaceholder, "Search...")
        XCTAssertEqual(config.searchBarCornerRadius, 8)
        XCTAssertEqual(config.searchBarBackgroundColor, .platformSystemGray5)
        XCTAssertEqual(config.searchBarTextColor, .primary)
        XCTAssertEqual(config.listBackgroundColor, .clear)
        XCTAssertEqual(config.headerTextColor, .secondary)
    }

    // Test 2: Search with Text (Name, Dialing Code, +Prefix Dialing Code, ISO Code)
    func testSearchFilteringIncludingPlusPrefix() {
        let vm = CountriesVM()

        // Search by country name (case insensitive)
        vm.searchText = "United States"
        XCTAssertFalse(vm.filteredCountryList.isEmpty)
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "US" })

        // Search by plain dialing code
        vm.searchText = "94"
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "LK" })

        // Search by + prefixed dialing code (new in v1.1.0)
        vm.searchText = "+94"
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "LK" })

        // Search by ISO code (case-insensitive)
        vm.searchText = "gb"
        XCTAssertTrue(vm.filteredCountryList.contains { $0.isoCode == "GB" })
    }

    // Test 3: Pinned Favorites Configuration & Order Preservation
    func testFavoriteCountries() {
        let config = CountryPickerConfig(favoriteCountries: ["LK", "US", "GB"])
        let vm = CountriesVM(config: config)

        XCTAssertEqual(vm.favoriteCountries.map(\.isoCode), ["LK", "US", "GB"])
    }

    // Test 4: Allowlist & Blocklist Filtering End-to-End
    func testAllowedAndExcludedCountriesFiltering() {
        let isolatedStore = makeIsolatedStore()
        isolatedStore.save(["LK", "AU", "US"])

        let config = CountryPickerConfig(
            favoriteCountries: ["LK", "AU", "GB"],
            allowedCountries: ["LK", "US", "GB", "AU"],
            excludedCountries: ["AU"]
        )
        let vm = CountriesVM(config: config, recentCountriesStore: isolatedStore)

        let codes = Set(vm.tempList.map(\.isoCode))
        XCTAssertEqual(codes, ["LK", "US", "GB"])
        XCTAssertFalse(vm.favoriteCountries.contains { $0.isoCode == "AU" })
        XCTAssertEqual(vm.recentCountries.map(\.isoCode), ["LK", "US"])
    }

    // Test 5: Selection Update Logic
    func testSelectCountry() {
        let config = CountryPickerConfig(favoriteCountries: ["LK"])
        let vm = CountriesVM(config: config, recentCountriesStore: makeIsolatedStore())

        guard let lkCountry = vm.tempList.first(where: { $0.isoCode == "LK" }) else {
            XCTFail("LK not found in country list")
            return
        }

        vm.selectCountry(lkCountry)

        XCTAssertEqual(vm.selectedCountryModel, lkCountry)
        XCTAssertTrue(vm.tempList.first(where: { $0.isoCode == "LK" })?.isSelected ?? false)
        XCTAssertTrue(vm.filteredCountryList.first(where: { $0.isoCode == "LK" })?.isSelected ?? false)
        XCTAssertTrue(vm.favoriteCountries.first(where: { $0.isoCode == "LK" })?.isSelected ?? false)
    }

    // Test 6: Alphabetical/Grouped Countries Sorting
    func testGroupedCountries() {
        let vm = CountriesVM()
        let groups = vm.groupedCountries

        XCTAssertFalse(groups.isEmpty)
        for i in 0..<(groups.count - 1) {
            XCTAssertLessThan(groups[i].letter, groups[i + 1].letter)
        }
        for group in groups {
            for j in 0..<(group.countries.count - 1) {
                let name1 = group.countries[j].country ?? ""
                let name2 = group.countries[j + 1].country ?? ""
                XCTAssertLessThanOrEqual(name1, name2)
            }
        }
    }

    // Test 7: Auto-detect Country
    func testAutoDetectCountry() {
        let config = CountryPickerConfig(showAutoDetect: true)
        let vm = CountriesVM(config: config)

        if let region = CountryModel.currentRegionCode,
           CountryModel.country(forISOCode: region) != nil {
            XCTAssertNotNil(vm.autoDetectedCountry)
            XCTAssertEqual(vm.autoDetectedCountry?.isoCode.uppercased(), region.uppercased())
        }
    }

    // Test 8: Crash-Safe Flag Parsing, Lowercase ISO Normalization & Static Lookups
    func testSafeFlagResolutionAndStaticLookups() {
        // Lowercase ISO input normalizes cleanly and produces the right flag
        let lowercaseLK = CountryModel(isoCode: "lk", digitCode: "+94")
        XCTAssertEqual(lowercaseLK.isoCode, "LK")
        XCTAssertEqual(lowercaseLK.digitCode, "94")
        XCTAssertEqual(lowercaseLK.dialingCode, "+94")
        XCTAssertEqual(lowercaseLK.flag, "🇱🇰")

        // Invalid ISO inputs never crash, return nil flag and "N/A" fallback name for unknown regions
        let invalidThreeChar = CountryModel(isoCode: "BES", digitCode: "599")
        XCTAssertNil(invalidThreeChar.flag)

        let unknownRegion = CountryModel(isoCode: "ZZZ", digitCode: "00")
        XCTAssertNil(unknownRegion.flag)
        XCTAssertEqual(unknownRegion.country, "N/A")

        let invalidNumeric = CountryModel(isoCode: "12", digitCode: "00")
        XCTAssertNil(invalidNumeric.flag)

        // All bundled countries have valid 2-letter flags
        for item in CountryModel.allCountries {
            XCTAssertNotNil(item.flag, "Missing flag for \(item.isoCode)")
        }

        // Core ISO codes resolve localized names across locales
        for code in ["LK", "US", "GB", "JP", "DE"] {
            let name = CountryModel.country(forISOCode: code)?.country
            XCTAssertNotNil(name)
            XCTAssertNotEqual(name, "N/A")
        }

        // Static lookup helpers
        XCTAssertEqual(CountryModel.country(forISOCode: "lk")?.digitCode, "94")
        XCTAssertTrue(CountryModel.countries(forDialingCode: "+1").contains { $0.isoCode == "US" })
        XCTAssertTrue(CountryModel.countries(forDialingCode: "94").contains { $0.isoCode == "LK" })
    }

    // Test 8b: External selection sync preserves searchText
    func testExternalSelectionSyncPreservesSearchText() {
        let vm = CountriesVM(recentCountriesStore: makeIsolatedStore())
        vm.searchText = "United"
        let us = CountryModel(isoCode: "US", digitCode: "1")
        vm.syncExternalSelection(us)

        XCTAssertEqual(vm.searchText, "United")
        XCTAssertEqual(vm.selectedCountryModel, us)
        XCTAssertTrue(vm.filteredCountryList.first(where: { $0.isoCode == "US" })?.isSelected ?? false)
    }

    // Test 9: CountryPhoneFormatter & CountryPhoneTextField End-to-End
    func testCountryPhoneFormatterAndTextField() {
        let lk = CountryModel(isoCode: "LK", digitCode: "94")
        XCTAssertEqual(
            CountryPhoneFormatter.e164String(country: lk, rawPhoneNumber: "077-½² 123-4567"),
            "+94771234567"
        )
        XCTAssertEqual(
            CountryPhoneFormatter.e164String(country: lk, rawPhoneNumber: "0771234567", stripLeadingZero: false),
            "+940771234567"
        )
        XCTAssertEqual(
            CountryPhoneFormatter.e164String(country: lk, rawPhoneNumber: ""),
            "+94"
        )

        var selected = lk
        var rawNumber = "071 987 6543"
        let field = CountryPhoneTextField(
            country: Binding(get: { selected }, set: { selected = $0 }),
            phoneNumber: Binding(get: { rawNumber }, set: { rawNumber = $0 })
        )
        XCTAssertEqual(field.e164PhoneNumber, "+94719876543")
        _ = field.body
    }

    // Test 10: Backward-Compatible & New Binding Initializers
    func testCountriesViewInitializers() {
        var model = CountryModel(isoCode: "LK", digitCode: "94")
        var optionalModel: CountryModel? = model

        let view1 = CountriesView(selectedCountryModel: model, getSelectedModel: { _ in })
        let view2 = CountriesView(selectedCountryModel: model) { _ in }
        let view3 = CountriesView(selection: Binding(get: { model }, set: { model = $0 }))
        let view4 = CountriesView(selection: Binding(get: { optionalModel }, set: { optionalModel = $0 }))

        XCTAssertNotNil(view1)
        XCTAssertNotNil(view2)
        XCTAssertNotNil(view3)
        XCTAssertNotNil(view4)
    }

    // MARK: - Recently Used Countries

    private func makeIsolatedStore() -> RecentCountriesStore {
        let suiteName = "KDCountryPickerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        return RecentCountriesStore(defaults: defaults)
    }

    func testRecentCountriesLifecycle() {
        let config = CountryPickerConfig(maxRecentCountries: 2)
        let suiteName = "KDCountryPickerTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!

        let vm1 = CountriesVM(config: config, recentCountriesStore: RecentCountriesStore(defaults: defaults))
        guard let lk = vm1.tempList.first(where: { $0.isoCode == "LK" }),
              let us = vm1.tempList.first(where: { $0.isoCode == "US" }),
              let gb = vm1.tempList.first(where: { $0.isoCode == "GB" }) else {
            XCTFail("Expected countries missing")
            return
        }

        vm1.selectCountry(lk)
        vm1.selectCountry(us)
        vm1.selectCountry(lk) // de-dup to front
        XCTAssertEqual(vm1.recentCountries.map(\.isoCode), ["LK", "US"])

        vm1.selectCountry(gb) // cap at maxRecentCountries = 2
        XCTAssertEqual(vm1.recentCountries.map(\.isoCode), ["GB", "LK"])
        XCTAssertTrue(vm1.recentCountries.first?.isSelected ?? false)
        XCTAssertFalse(vm1.recentCountries.last?.isSelected ?? true)

        // Persisted across instances
        let vm2 = CountriesVM(config: config, recentCountriesStore: RecentCountriesStore(defaults: defaults))
        XCTAssertEqual(vm2.recentCountries.map(\.isoCode), ["GB", "LK"])

        // Disabled when showRecents = false
        let vmOff = CountriesVM(config: CountryPickerConfig(showRecents: false), recentCountriesStore: makeIsolatedStore())
        vmOff.selectCountry(lk)
        XCTAssertTrue(vmOff.recentCountries.isEmpty)
    }
}
