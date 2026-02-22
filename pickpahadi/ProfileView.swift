import SwiftUI

struct ProfileView: View {
    @Binding var profileName: String
    @Binding var profileAge: String
    @Binding var profileCity: String
    @Binding var profileBio: String
    @Binding var profilePrompt1: String
    @Binding var profilePrompt2: String
    @Binding var profilePrompt3: String
    @State private var selectedIntent = "Long-term relationship"
    @AppStorage(Haptics.enabledKey) private var hapticsEnabled = true

    private let intents = [
        "Long-term relationship", "Short-term dating", "Still figuring it out"
    ]

    var body: some View {
        VStack(spacing: 14) {
            HeaderBar(title: "Profile", subtitle: "Your dating preferences")

            ScrollView {
                VStack(spacing: 14) {
                    SectionCard(title: "Basic details") {
                        VStack(spacing: 10) {
                            HStack {
                                Text("Name")
                                    .font(AppType.bodyStrong)
                                Spacer()
                                TextField("Your name", text: $profileName)
                                    .font(AppType.body)
                                    .multilineTextAlignment(.trailing)
                            }
                            Divider().overlay(Color.gray.opacity(0.5))
                            HStack {
                                Text("Age")
                                    .font(AppType.bodyStrong)
                                Spacer()
                                TextField("Age", text: $profileAge)
                                    .font(AppType.body)
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(.gray)
                            }
                            Divider().overlay(Color.gray.opacity(0.5))
                            HStack {
                                Text("Location")
                                    .font(AppType.bodyStrong)
                                Spacer()
                                TextField("City", text: $profileCity)
                                    .font(AppType.body)
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(.gray)
                            }
                        }
                    }

                    SectionCard(title: "About me") {
                        TextEditor(text: $profileBio)
                            .font(AppType.body)
                            .scrollContentBackground(.hidden)
                            .padding(8)
                            .frame(minHeight: 96)
                            .background(Color.white.opacity(0.8))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(AppPalette.borderSoft, lineWidth: 1)
                            )
                    }

                    SectionCard(title: "Dating goals") {
                        Picker("Intent", selection: $selectedIntent) {
                            ForEach(intents, id: \.self) {
                                Text($0)
                            }
                        }
                        .pickerStyle(.segmented)
                        .font(AppType.caption)
                    }

                    SectionCard(title: "Preferences") {
                        VStack(alignment: .leading, spacing: 10) {
                            PreferenceRow(label: "Age", value: profileAge.isEmpty ? "-" : profileAge)
                            PreferenceRow(label: "Distance", value: "Within 15 miles")
                            PreferenceRow(label: "Looking for", value: selectedIntent)
                        }
                    }

                    SectionCard(title: "Profile prompts") {
                        VStack(spacing: 10) {
                            PromptEditor(title: "Prompt 1", text: $profilePrompt1)
                            PromptEditor(title: "Prompt 2", text: $profilePrompt2)
                            PromptEditor(title: "Prompt 3", text: $profilePrompt3)
                        }
                    }

                    SectionCard(title: "App settings") {
                        Toggle(isOn: $hapticsEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Haptics")
                                    .font(AppType.bodyStrong)
                                Text("Vibration feedback for likes, swipes, and matches")
                                    .font(AppType.caption)
                                    .foregroundStyle(.gray)
                            }
                        }
                        .tint(.black)
                        .onChange(of: hapticsEnabled) { _, enabled in
                            if enabled {
                                Haptics.light()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
        }
    }
}

private struct PromptEditor: View {
    let title: String
    @Binding var text: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppType.captionStrong)
                .foregroundStyle(.gray)
            TextEditor(text: $text)
                .font(AppType.body)
                .scrollContentBackground(.hidden)
                .padding(8)
                .frame(minHeight: 70)
                .background(Color.white.opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(AppPalette.borderSoft, lineWidth: 1)
                )
        }
    }
}
