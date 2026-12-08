import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var match: MatchStore
    @Environment(\.dismiss) private var dismiss
    @State private var bestOf = 3
    @State private var setFormat: SetFormat = .six
    @State private var pointMode: PointMode = .advantage

    var body: some View {
        NavigationStack {
            Form {
                Section("Match") {
                    Picker("Sets", selection: $bestOf) {
                        Text("1 set").tag(1)
                        Text("Best of 3").tag(3)
                        Text("Best of 5").tag(5)
                    }
                    Picker("Set format", selection: $setFormat) {
                        ForEach(SetFormat.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                }
                Section("Point scoring") {
                    Picker("Mode", selection: $pointMode) {
                        ForEach(PointMode.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                }
                Section {
                    Text("Unlimited mode keeps the game count running. The match is stopped manually.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Match settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        var settings = MatchSettings()
                        settings.bestOf = bestOf
                        settings.setFormat = setFormat
                        settings.pointMode = pointMode
                        match.newMatch(settings: settings)
                        dismiss()
                    }
                }
            }
            .onAppear {
                bestOf = match.state.settings.bestOf
                setFormat = match.state.settings.setFormat
                pointMode = match.state.settings.pointMode
            }
        }
        .preferredColorScheme(.dark)
    }
}
