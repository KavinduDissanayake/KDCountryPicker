//
//  CountriesView.swift
//  
//
//  Created by Kavindu Dissanayake on 2023-01-28.
//

import SwiftUI

public struct CountriesView: View {
    @ObservedObject var vm: CountriesVM
    var getSelectedModel: (CountryModel) -> Void
    
    public init(selectedCountryModel: CountryModel? = nil, config: CountryPickerConfig = CountryPickerConfig(), getSelectedModel: @escaping (CountryModel) -> Void) {
        self.vm = CountriesVM(selectedCountryModel: selectedCountryModel, config: config)
        self.getSelectedModel = getSelectedModel
    }
    
    public var body: some View {
        ZStack {
            VStack {
                PickerSerachBar(text: $vm.searchText, config: vm.config)
                
                GeometryReader { geometry in
                    ScrollViewReader { proxy in
                        ZStack(alignment: .trailing) {
                            List {
                                // 1. Search Results Mode
                                if !vm.searchText.isEmpty {
                                    Section(header: Text("Search Results")
                                        .font(vm.config.headerFont)
                                        .foregroundColor(vm.config.headerTextColor)) {
                                        ForEach(vm.filteredCountryList) { countryModel in
                                            CountryRow(countryModel: countryModel, config: vm.config)
                                                .onTapGesture {
                                                    vm.selectCountry(countryModel)
                                                    self.getSelectedModel(countryModel)
                                                }
                                        }
                                    }
                                } else {
                                    // 2. Normal Mode with Pinned Sections & Groups
                                    
                                    // Suggested (Auto-detected) Country
                                    if let auto = vm.autoDetectedCountry {
                                        Section(header: Text("Suggested Country")
                                            .font(vm.config.headerFont)
                                            .foregroundColor(vm.config.headerTextColor)) {
                                            CountryRow(countryModel: auto, config: vm.config)
                                                .onTapGesture {
                                                    vm.selectCountry(auto)
                                                    self.getSelectedModel(auto)
                                                }
                                        }
                                    }
                                    
                                    // Recently Used Countries
                                    if !vm.recentCountries.isEmpty {
                                        Section(header: Text("Recent")
                                            .font(vm.config.headerFont)
                                            .foregroundColor(vm.config.headerTextColor)) {
                                            ForEach(vm.recentCountries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .onTapGesture {
                                                        vm.selectCountry(countryModel)
                                                        self.getSelectedModel(countryModel)
                                                    }
                                            }
                                        }
                                    }

                                    // Pinned Favorites
                                    if !vm.favoriteCountries.isEmpty {
                                        Section(header: Text("Favorites")
                                            .font(vm.config.headerFont)
                                            .foregroundColor(vm.config.headerTextColor)) {
                                            ForEach(vm.favoriteCountries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .onTapGesture {
                                                        vm.selectCountry(countryModel)
                                                        self.getSelectedModel(countryModel)
                                                    }
                                            }
                                        }
                                    }
                                    
                                    // Alphabetical Groups (A-Z)
                                    ForEach(vm.groupedCountries, id: \.letter) { group in
                                        Section(header: Text(group.letter)
                                            .font(vm.config.headerFont)
                                            .foregroundColor(vm.config.headerTextColor)
                                            .id(group.letter)) {
                                            ForEach(group.countries) { countryModel in
                                                CountryRow(countryModel: countryModel, config: vm.config)
                                                    .id(countryModel.isoCode)
                                                    .onTapGesture {
                                                        vm.selectCountry(countryModel)
                                                        self.getSelectedModel(countryModel)
                                                    }
                                            }
                                        }
                                    }
                                }
                            }
                            .listStyle(PlainListStyle())
                            .background(vm.config.listBackgroundColor)
                            .padding(.horizontal, 10)
                            
                            // 3. A-Z Vertical Quick Scroll Index Overlay (only when not searching)
                            if vm.searchText.isEmpty && vm.filteredCountryList.count > 10 {
                                VStack(spacing: 3) {
                                    ForEach(vm.groupedCountries.map { $0.letter }, id: \.self) { letter in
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
        .edgesIgnoringSafeArea(.all)
    }
}

// Auto-Scroll Feature to position the selected item in the list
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
