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

                Text(LocalizedString("about_description"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .listRowBackground(Color.clear)

            // Language Selection Section
            Section(header: Text(LocalizedString("language"))
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                // English selection row
                Button(action: {
                    viewModel.selectLanguage("en")
                }) {
                    HStack {
                        Text(LocalizedString("english"))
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
                        Text(LocalizedString("indonesian"))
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
            Section(header: Text(LocalizedString("theme"))
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                // System selection row
                Button(action: {
                    viewModel.selectTheme("system")
                }) {
                    HStack {
                        Label(LocalizedString("system"), systemImage: "circle.righthalf.filled")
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
                        Label(LocalizedString("light"), systemImage: "sun.max.fill")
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
                        Label(LocalizedString("dark"), systemImage: "moon.fill")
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

            // App Info Section
            Section(header: Text(LocalizedString("app_info"))
                .font(.footnote)
                .fontWeight(.bold)
                .foregroundColor(.indigo)
            ) {
                HStack {
                    Label(LocalizedString("app_version"), systemImage: "info.circle")
                        .foregroundColor(.primary)
                    Spacer()
                    Text(viewModel.appVersionAndBuild)
                        .foregroundColor(.secondary)
                }
                Link(destination: URL(string: "https://www.linkedin.com/in/raditsan/")!) {
                    HStack {
                        Label(LocalizedString("developer"), systemImage: "person.crop.circle")
                            .foregroundColor(.primary)
                        Spacer()
                        Text("Raditsan")
                            .foregroundColor(.secondary)
                    }
                }
            }

            // Actions Section
            Section {
                Link(destination: URL(string: "mailto:support@myswiftuiproject.example.com")!) {
                    HStack {
                        Label(LocalizedString("feedback"), systemImage: "envelope")
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: "arrow.up.forward.app")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }

                Link(destination: URL(string: "https://sites.google.com/view/privacy-scan-document-pdf")!) {
                    HStack {
                        Label(LocalizedString("privacy_policy"), systemImage: "hand.raised.fill")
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
        .navigationTitle(LocalizedString("settings"))
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.locale, Locale(identifier: viewModel.appLanguage))
        .alert(Text(viewModel.alertMessage), isPresented: $viewModel.isShowingAlert) {
            Button("ok", role: .cancel) {}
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
