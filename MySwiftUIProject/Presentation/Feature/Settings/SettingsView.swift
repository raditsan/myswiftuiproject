//
//  SettingsView.swift
//  MySwiftUIProject
//
//  Created by raditsan on 30/06/26.
//

import SwiftUI

public struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @EnvironmentObject var router: AppRouter

    public init(viewModel: SettingsViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        List {
            // App Header Card
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.indigo.opacity(0.1))
                        .frame(width: 90, height: 90)
                    Image(systemName: "doc.text.viewfinder")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundColor(.indigo)
                }
                .shadow(color: Color.indigo.opacity(0.15), radius: 8, x: 0, y: 4)

                Text("MySwiftUIProject")
                    .font(.title2)
                    .fontWeight(.bold)

                Text(L10n.aboutDescription)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .listRowBackground(Color.clear)

            // Language Selection Section
            Section(header: Text(L10n.language)
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                // English selection row
                Button(action: {
                    viewModel.selectLanguage("en")
                }) {
                    HStack {
                        Text(L10n.english)
                            .foregroundColor(.primary)
                        Spacer()
                        if viewModel.appLanguage == "en" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.indigo)
                                .font(.body.bold())
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Indonesian selection row
                Button(action: {
                    viewModel.selectLanguage("id")
                }) {
                    HStack {
                        Text(L10n.indonesian)
                            .foregroundColor(.primary)
                        Spacer()
                        if viewModel.appLanguage == "id" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.indigo)
                                .font(.body.bold())
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // Theme Selection Section
            Section(header: Text(L10n.theme)
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                // System selection row
                Button(action: {
                    viewModel.selectTheme("system")
                }) {
                    HStack {
                        Label(L10n.system, systemImage: "circle.righthalf.filled")
                            .foregroundColor(.primary)
                        Spacer()
                        if viewModel.appTheme == "system" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.indigo)
                                .font(.body.bold())
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Light selection row
                Button(action: {
                    viewModel.selectTheme("light")
                }) {
                    HStack {
                        Label(L10n.light, systemImage: "sun.max.fill")
                            .foregroundColor(.primary)
                        Spacer()
                        if viewModel.appTheme == "light" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.indigo)
                                .font(.body.bold())
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Dark selection row
                Button(action: {
                    viewModel.selectTheme("dark")
                }) {
                    HStack {
                        Label(L10n.dark, systemImage: "moon.fill")
                            .foregroundColor(.primary)
                        Spacer()
                        if viewModel.appTheme == "dark" {
                            Image(systemName: "checkmark")
                                .foregroundColor(.indigo)
                                .font(.body.bold())
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // Dummy Features Section
            Section(header: Text("DUMMY FEATURES (POP BACK DEMO)")
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                Button(action: {
                    router.navigate(to: .booking(.screen1))
                }) {
                    Label("Booking Feature (5 Screens)", systemImage: "calendar")
                }
                
                Button(action: {
                    router.navigate(to: .payment(.screen1))
                }) {
                    Label("Payment Feature (5 Screens)", systemImage: "creditcard")
                }
                
                Button(action: {
                    router.navigate(to: .profile(.screen1))
                }) {
                    Label("Profile Feature (5 Screens)", systemImage: "person.crop.circle")
                }
                
                Button(action: {
                    router.navigate(to: .search(.screen1))
                }) {
                    Label("Search Feature (5 Screens)", systemImage: "magnifyingglass")
                }
                
                Button(action: {
                    router.navigate(to: .support(.screen1))
                }) {
                    Label("Support Feature (5 Screens)", systemImage: "questionmark.circle")
                }
            }

            // App Info Section
            Section(header: Text(L10n.appInfo)
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                HStack {
                    Label(L10n.appVersion, systemImage: "info.circle")
                        .foregroundColor(.primary)
                    Spacer()
                    Text(viewModel.appVersionAndBuild)
                        .foregroundColor(.secondary)
                }
                Link(destination: AppConstants.Developer.linkedinURL) {
                    HStack {
                        Label(L10n.developer, systemImage: "person.crop.circle")
                            .foregroundColor(.primary)
                        Spacer()
                        Text(AppConstants.Developer.name)
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Actions Section
            Section {
                Link(destination: AppConstants.Contact.supportEmailURL) {
                    HStack {
                        Label(L10n.feedback, systemImage: "envelope")
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: "arrow.up.forward.app")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }

                Link(destination: AppConstants.Legal.privacyPolicyURL) {
                    HStack {
                        Label(L10n.privacyPolicy, systemImage: "hand.raised.fill")
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: "arrow.up.forward.app")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
        .navigationTitle(L10n.settings)
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.locale, Locale(identifier: viewModel.appLanguage))
        .alert(Text(viewModel.alertMessage), isPresented: $viewModel.isShowingAlert) {
            Button(L10n.ok, role: .cancel) {}
        }
    }
}

public struct SettingsView_Previews: PreviewProvider {
    public static var previews: some View {
        NavigationView {
            SettingsView(viewModel: SettingsViewModel())
                .environmentObject(AppRouter(viewFactory: AppViewFactory()))
        }
    }
}
