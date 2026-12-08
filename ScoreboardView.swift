import SwiftUI

struct ScoreboardView: View {
    @EnvironmentObject private var match: MatchStore
    @State private var showSettings = false
    @State private var showNewMatch = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black.ignoresSafeArea()
                VStack(spacing: 0) {
                    HStack {
                        Text("PADEL SCOREBOARD")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .tracking(3)
                            .foregroundStyle(.gray)
                        Spacer()
                        Button { showSettings = true } label: {
                            Image(systemName: "gearshape").font(.system(size: 22, weight: .medium))
                        }
                        .padding(.trailing, 18)
                        Button { showNewMatch = true } label: {
                            Image(systemName: "ellipsis.circle").font(.system(size: 24))
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.top, 12)
                    .frame(height: 48)

                    HStack(spacing: 0) {
                        teamPanel(team: .a, width: geo.size.width / 2)
                        Rectangle().fill(Color.white.opacity(0.18)).frame(width: 1)
                        teamPanel(team: .b, width: geo.size.width / 2)
                    }
                    .frame(maxHeight: .infinity)

                    HStack(spacing: 24) {
                        Text("SETS  \(match.state.sets[0]) : \(match.state.sets[1])")
                        Text(match.state.tieBreak ? "TIE-BREAK" : "GAMES  \(match.state.games[0]) : \(match.state.games[1])")
                        Spacer()
                        Button { match.undo() } label: {
                            Label("UNDO", systemImage: "arrow.uturn.backward")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .disabled(!match.canUndo)
                        .opacity(match.canUndo ? 1 : 0.35)
                    }
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.horizontal, 26)
                    .frame(height: 54)
                }

                if match.state.finished {
                    VStack(spacing: 12) {
                        Text(match.state.winner == .a ? "TEAM A WINS" : "TEAM B WINS")
                            .font(.system(size: 34, weight: .black))
                        Text("Open the menu to start a new match")
                            .font(.system(size: 14))
                            .foregroundStyle(.gray)
                    }
                    .padding(28)
                    .background(.black.opacity(0.9), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.3)))
                }
            }
        }
        .sheet(isPresented: $showSettings) { SettingsView().environmentObject(match) }
        .confirmationDialog("Start a new match?", isPresented: $showNewMatch, titleVisibility: .visible) {
            Button("New match", role: .destructive) { match.newMatch() }
            Button("Cancel", role: .cancel) {}
        }
    }

    @ViewBuilder
    private func teamPanel(team: Team, width: CGFloat) -> some View {
        Button { match.award(team) } label: {
            VStack(spacing: 12) {
                Text(team == .a ? "TEAM A" : "TEAM B")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.55))
                Text(match.state.displayPoints[team.rawValue])
                    .font(.system(size: min(width * 0.31, 150), weight: .light, design: .rounded))
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .foregroundStyle(.white)
                Text("TAP TO SCORE")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.3))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .background(Color.white.opacity(0.001))
        }
        .buttonStyle(.plain)
        .disabled(match.state.finished)
    }
}
