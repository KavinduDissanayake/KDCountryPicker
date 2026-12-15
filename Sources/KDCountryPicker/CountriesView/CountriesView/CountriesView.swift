//
//  CountriesView.swift
//  KDCountryPicker
//
//  Created by Kavindu Dissanayake on 2023-01-28.
//

import SwiftUI

public struct CountriesView: View {
    @StateObject private var vm: CountriesVM
    private let externalSelectedCountry: CountryModel?
    private var getSelectedModel: (CountryModel) -> Void

    /// Closure-based initializer (backward-compatible).
    /// Note: `config` is captured when the view initializes; selection updates sync automatically.
    public init(
        selectedCountryModel: CountryModel? = nil,
        config: CountryPickerConfig = CountryPickerConfig(),
        getSelectedModel: @escaping (CountryModel) -> Void
    ) {
        _vm = StateObject(wrappedValue: CountriesVM(selectedCountryModel: selectedCountryModel, config: config))
        self.externalSelectedCountry = selectedCountryModel
        self.getSelectedModel = getSelectedModel
    }

    /// SwiftUI `Binding`-based initializer for non-optional `CountryModel` selection.
    public init(
        selection: Binding<CountryModel>,
        config: CountryPickerConfig = CountryPickerConfig(),
        onSelect: ((CountryModel) -> Void)? = nil
    ) {
        _vm = StateObject(wrappedValue: CountriesVM(selectedCountryModel: selection.wrappedValue, config: config))
        self.externalSelectedCountry = selection.wrappedValue
        self.getSelectedModel = { chosen in
            selection.wrappedValue = chosen
            onSelect?(chosen)
        }
    }

    /// SwiftUI `Binding`-based initializer for optional `CountryModel?` selection.
    public init(
        selection: Binding<CountryModel?>,
        config: CountryPickerConfig = CountryPickerConfig(),
        onSelect: ((CountryModel) -> Void)? = nil
    ) {
        _vm = StateObject(wrappedValue: CountriesVM(selectedCountryModel: selection.wrappedValue, config: config))
        self.externalSelectedCountry = selection.wrappedValue
        self.getSelectedModel = { chosen in
            selection.wrappedValue = chosen
            onSelect?(chosen)
        }
    }

    public var body: some View {
        ZStack {
            VStack {
                PickerSerachBar(text: $vm.searchText, config: vm.config)

                GeometryReader { _ in
                    ScrollViewReader { proxy in
                        ZStack(alignment: .trailing) {
                            List {
                                // 1. Search Results Mode
                                if !vm.searchText.isEmpty {
                                    Section(
                                        header: Text("Search Results")
                                            .font(vm.config.headerFont)
                                            .foregroundColor(vm.config.headerTextColor)
                                    ) {
                                        ForEach(vm.filteredCountryList) { countryModel in
                                            CountryRow(countryModel: countryModel, config: vm.config)
                                                .onTapGesture {
                                                    handleSelection(countryModel)
                                                }
                                        }
                                    }
                                } else {
                                    // 2. Normal Mode with Pinned Sections & Groups

                                    if let auto = vm.autoDetectedCountry {
                                        Section(
                                            header: Text("Suggested Country")
                                                .font(vm.config.headerFont)
                                                .foregroundColor(vm.config.headerTextColor)
                                        ) {
                                            CountryRow(countryModel: auto, config: vm.config)
                                                .onTapGesture {
                                                    handleSelection(auto)
                                                }
                                        }
                                    }

                                    if !vm.recentCountries.isEmpty {
                                        Section(
                                            header: Text("Recent")
                                                .font(vm.config.headerFont)
                                                .foregroundColor(vm.config.headerTextColor)
                                        ) {
                                            ForEach(vm.recentCountries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .onTapGesture {
                                                        handleSelection(countryModel)
                                                    }
                                            }
                                        }
                                    }

                                    if !vm.favoriteCountries.isEmpty {
                                        Section(
                                            header: Text("Favorites")
                                                .font(vm.config.headerFont)
                                                .foregroundColor(vm.config.headerTextColor)
                                        ) {
                                            ForEach(vm.favoriteCountries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .onTapGesture {
                                                        handleSelection(countryModel)
                                                    }
                                            }
                                        }
                                    }

                                    ForEach(vm.groupedCountries, id: \.letter) { group in
                                        Section(
                                            header: Text(group.letter)
                                                .font(vm.config.headerFont)
                                                .foregroundColor(vm.config.headerTextColor)
                                                .id(group.letter)
                                        ) {
                                            ForEach(group.countries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .id(countryModel.isoCode)
                                                    .onTapGesture {
                                                        handleSelection(countryModel)
                                                    }
                                            }
                                        }
                                    }
                                }
                            }
                            .listStyle(PlainListStyle())
                            .background(vm.config.listBackgroundColor)
                            .padding(.horizontal, 10)

                            // 3. A-Z Vertical Quick Scroll Index Overlay
                            if vm.searchText.isEmpty && vm.filteredCountryList.count > 10 {
                                let letters = vm.groupedCountries.map { $0.letter }
                                VStack(spacing: 3) {
                                    ForEach(letters, id: \.self) { letter in
                                        Button(action: {
                                            withAnimation {
                                                proxy.scrollTo(letter, anchor: .top)
                                            }
                                        }) {
                                            Text(letter)
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.blue)
                                                .frame(width: 16, height: 16)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                        .accessibilityLabel("Jump to \(letter)")
                                    }
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 2)
                                .background(Color.platformSecondaryBackground.opacity(0.85))
                                .cornerRadius(8)
                                .padding(.trailing, 4)
                            }
                        }
                        .onAppear {
                            autoFocus(proxy: proxy)
                        }
                    }
                }
            }
        }
        #if os(iOS)
        .navigationBarHidden(true)
        #endif
        .onChange(of: externalSelectedCountry) { newSelection in
            vm.syncExternalSelection(newSelection)
        }
        .edgesIgnoringSafeArea(.all)
    }

    private func handleSelection(_ country: CountryModel) {
        vm.selectCountry(country)
        getSelectedModel(country)
    }
}

extension CountriesView {
    func autoFocus(proxy: ScrollViewProxy) {
        guard let model = vm.selectedCountryModel else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            withAnimation {
                proxy.scrollTo(model.isoCode, anchor: .center)
            }
        }
    }
}
