//
//  SettingsView.swift
//  FootballTrainer
//
//  Created by D K on 03.06.2025.
//

import Foundation
import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    // Для Share Sheet
    @State private var showShareSheet = false
    private var appShareURL: URL? = URL(string: "https://www.apple.com/app-store/6746807642") // Замените на ссылку вашего приложения

    private var keyWindowSafeAreaInsets: EdgeInsets {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return scene?.windows.first?.safeAreaInsets.swiftUI ?? EdgeInsets()
    }

    var body: some View {
        if #available(iOS 15.0, *) {
            ZStack {
                Color.appBackgroundDark.ignoresSafeArea()
                
                VStack(alignment: .leading, spacing: 0) {
                    // --- Header ---
                    Text("Settings")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.appTextWhite)
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 25)
                    // .frame(height: 56 + (keyWindowSafeAreaInsets.top > 0 ? keyWindowSafeAreaInsets.top + 5 : 20) , alignment: .bottomLeading)
                    
                    
                    // --- Settings Rows ---
                    VStack(spacing: 12) {
                        settingsRow(iconName: "star.fill", title: "Rate This App", action: viewModel.rateApp)
                        
                        settingsRow(iconName: "square.and.arrow.up.fill", title: "Share This App") {
                            if appShareURL != nil {
                                showShareSheet = true
                            } else {
                                print("App share URL is not set.")
                            }
                        }
                        
                        settingsRow(iconName: "shield.lefthalf.filled", title: "Privacy Policy", action: viewModel.openPrivacyPolicy)
                        
                        settingsRow(iconName: "trash.fill", title: "Delete All Data", titleColor: .appSettingsDeleteText) {
                            viewModel.showDeleteConfirmation = true
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                    
                    // --- App Version ---
                    Text(viewModel.appVersion)
                        .font(.system(size: 12))
                        .foregroundColor(.appSettingsVersionText)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 140)
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = appShareURL {
                    ActivityView(activityItems: ["Check out X Football Trainer!", url])
                }
            }
            .sheet(isPresented: $viewModel.showPrivacyPolicySheet) {
                if #available(iOS 16.0, *) {
                    PrivacyPolicyView()
                } else {
                    // Fallback on earlier versions
                } // Отдельный View для текста политики
            }
            .alert("Delete All Data", isPresented: $viewModel.showDeleteConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    viewModel.deleteAllData { success in
                        if success {
                            // Можно показать еще один alert об успехе или просто выйти/перезагрузить UI
                            print("Data deletion initiated.")
                            // Возможно, потребуется перезапустить приложение или сбросить состояние UI
                        } else {
                            // Показать alert об ошибке удаления
                            print("Data deletion failed.")
                        }
                    }
                }
            } message: {
                Text("Are you sure you want to delete all app data? This action cannot be undone and will reset the app to its initial state.")
            }
        } else {
            // Fallback on earlier versions
        }
    }

    @ViewBuilder
    private func settingsRow(iconName: String, title: String, titleColor: Color = .appTextWhite, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: iconName)
                    .font(.system(size: 18))
                    .foregroundColor(titleColor == .appSettingsDeleteText ? titleColor : .appSettingsRowIconTint) // Иконка тоже красная для Delete
                    .frame(width: 24, alignment: .center)

                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(titleColor)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.appSettingsRowChevronTint)
            }
            .padding()
            .background(Color.appSettingsRowBackground)
            .cornerRadius(10)
        }
    }
}

// Вспомогательный View для Share Sheet (UIActivityViewController)
struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Простой View для отображения Privacy Policy (можно улучшить)
@available(iOS 16.0, *)
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                Text("""
                Privacy Policy

                This privacy policy applies to the X Football Trainer app (hereby referred to as "Application") for mobile devices, created and provided as a Free service by the Service Provider. This Application is provided “AS IS.”

                Information Collection and Use
                The Application does not collect, store, or share any personal information. All data entered (such as team rosters or training notes) is stored locally on your device and is never transmitted to external servers.

                Third Party Access
                X Football Trainer does not send any user data to third parties. There are no advertising trackers, analytics systems, or third-party integrations that collect information.

                Children’s Privacy
                The Application is safe for users of all ages and does not knowingly collect data from children. No personally identifiable information is requested or retained.

                Security
                Although no personal data is collected, your locally stored information is important. The Application is built with device-level security in mind to protect your usage experience.

                Policy Updates
                This privacy policy may be updated occasionally. Any changes will be posted here. Continued use of the app constitutes acceptance of the revised policy.
                """)
                .padding()
                .foregroundColor(.appTextWhite) // Настройте цвет текста
            }
            .background(Color.appBackgroundDark.ignoresSafeArea())
            .navigationTitle("Privacy Policy")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.appBlueAccent)
                }
            }
        }
    }
}


// MARK: - Preview
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .preferredColorScheme(.dark)
    }
}
