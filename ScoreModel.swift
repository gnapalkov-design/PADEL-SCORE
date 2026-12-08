import Foundation

enum PointMode: String, CaseIterable, Identifiable {
    case advantage = "Advantage"
    case goldenPoint = "Golden Point"
    var id: String { rawValue }
}

enum SetFormat: String, CaseIterable, Identifiable {
    case four = "4 games"
    case six = "6 games"
    case eight = "8 games"
    case unlimited = "Unlimited"
    var id: String { rawValue }
}

enum Team: Int, Codable {
    case a = 0
    case b = 1
    var other: Team { self == .a ? .b : .a }
}

struct MatchSettings {
    var bestOf = 3
    var setFormat: SetFormat = .six
    var pointMode: PointMode = .advantage
}

struct MatchState {
    var points = [0, 0]       // 0, 15, 30, 40; 4 means advantage
    var games = [0, 0]
    var sets = [0, 0]
    var tieBreak = false
    var tiePoints = [0, 0]
    var finished = false
    var winner: Team? = nil
    var settings = MatchSettings()

    var displayPoints: [String] {
        if tieBreak { return tiePoints.map(String.init) }
        return points.map { value in
            switch value {
            case 0: return "0"
            case 1: return "15"
            case 2: return "30"
            case 3: return "40"
            default: return "AD"
            }
        }
    }
}

final class MatchStore: ObservableObject {
    @Published private(set) var state = MatchState()
    private var history: [MatchState] = []

    func award(_ team: Team) {
        guard !state.finished, state.settings.setFormat != .unlimited || !state.finished else { return }
        history.append(state)
        if state.tieBreak {
            state.tiePoints[team.rawValue] += 1
            if state.tiePoints[team.rawValue] >= 7 &&
                state.tiePoints[team.rawValue] - state.tiePoints[team.other.rawValue] >= 2 {
                winSet(team)
            }
        } else {
            awardGamePoint(team)
        }
        objectWillChange.send()
    }

    private func awardGamePoint(_ team: Team) {
        let i = team.rawValue, j = team.other.rawValue
        let p = state.points
        if state.settings.pointMode == .goldenPoint && p[0] == 3 && p[1] == 3 {
            winGame(team); return
        }
        if p[i] == 3 && p[j] < 3 {
            winGame(team); return
        }
        if p[i] == 4 {
            winGame(team); return
        }
        if p[i] == 3 && p[j] == 3 {
            if state.settings.pointMode == .goldenPoint { winGame(team) }
            else { state.points[i] = 4 }
            return
        }
        if p[j] == 4 {
            state.points[j] = 3
            return
        }
        state.points[i] = min(3, p[i] + 1)
    }

    private func winGame(_ team: Team) {
        state.games[team.rawValue] += 1
        state.points = [0, 0]
        if state.settings.setFormat == .unlimited { return }

        let target: Int
        switch state.settings.setFormat {
        case .four: target = 4
        case .six: target = 6
        case .eight: target = 8
        case .unlimited: return
        }

        let a = state.games[0], b = state.games[1]
        if state.settings.setFormat == .six && a == 6 && b == 6 {
            state.tieBreak = true
            state.tiePoints = [0, 0]
            return
        }
        if max(a, b) >= target && abs(a - b) >= 2 {
            winSet(a > b ? .a : .b)
        }
    }

    private func winSet(_ team: Team) {
        state.sets[team.rawValue] += 1
        state.games = [0, 0]
        state.points = [0, 0]
        state.tiePoints = [0, 0]
        state.tieBreak = false
        let needed = state.settings.bestOf / 2 + 1
        if state.sets[team.rawValue] >= needed {
            state.finished = true
            state.winner = team
        }
    }

    func undo() {
        guard let previous = history.popLast() else { return }
        state = previous
    }

    func newMatch(settings: MatchSettings? = nil) {
        let selected = settings ?? state.settings
        history.removeAll()
        state = MatchState()
        state.settings = selected
    }

    func updateSettings(_ settings: MatchSettings) {
        state.settings = settings
    }

    var canUndo: Bool { !history.isEmpty }
}
