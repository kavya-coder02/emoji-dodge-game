import Combine
import SwiftUI

enum GamePhase {
    case home
    case playing
    case gameOver
}

struct FallingEmoji: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    let glyph: String
    var vy: CGFloat
}

@MainActor
final class GameController: ObservableObject {
    @Published private(set) var phase: GamePhase = .home
    @Published private(set) var score: Int = 0
    @Published private(set) var finalScore: Int = 0
    @Published private(set) var obstacles: [FallingEmoji] = []
    @Published var playerX: CGFloat = 0

    private var width: CGFloat = 400
    private var height: CGFloat = 800
    private var timerCancellable: AnyCancellable?
    private var lastTime: CFTimeInterval?
    private var spawnAccumulator: CGFloat = 0
    private var nextSpawnInterval: CGFloat = 0.95
    private var gameStart: CFTimeInterval = 0

    static let playerSize: CGFloat = 52
    static let obstacleSize: CGFloat = 44
    static let playerBottomInset: CGFloat = 72

    private static let emojiPool = ["😈", "👻", "💀", "🔥", "⚡", "🎃", "👾", "🦠", "🤡", "💣"]

    func configure(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        if phase == .home {
            playerX = width / 2
        }
    }

    func startGame() {
        obstacles.removeAll()
        playerX = width / 2
        score = 0
        lastTime = nil
        spawnAccumulator = 0
        nextSpawnInterval = 0.95
        gameStart = CACurrentMediaTime()
        phase = .playing
        startLoop()
    }

    func goHome() {
        stopLoop()
        phase = .home
        obstacles.removeAll()
        playerX = width / 2
    }

    func playAgain() {
        startGame()
    }

    private func startLoop() {
        stopLoop()
        timerCancellable = Timer.publish(every: 1 / 60, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopLoop() {
        timerCancellable?.cancel()
        timerCancellable = nil
        lastTime = nil
    }

    private func tick() {
        guard phase == .playing else { return }

        let now = CACurrentMediaTime()
        if lastTime == nil { lastTime = now }
        guard let last = lastTime else { return }
        let dt = min(CGFloat(now - last), 0.032)
        lastTime = now

        let elapsed = CGFloat(now - gameStart)
        let difficulty = 1 + elapsed / 45

        score = Int(elapsed * 10)

        let pixelsPerSecond = CGFloat(100)
        var next = obstacles.compactMap { o -> FallingEmoji? in
            var c = o
            c.y += c.vy * pixelsPerSecond * dt * difficulty
            if c.y > height + Self.obstacleSize { return nil }
            return c
        }

        spawnAccumulator += dt
        let interval = max(0.38, 0.95 - elapsed / 80)
        if spawnAccumulator >= nextSpawnInterval {
            spawnAccumulator = 0
            nextSpawnInterval = 0.4 + CGFloat.random(in: 0 ... interval) * 0.5
            let margin = Self.obstacleSize
            let ex = CGFloat.random(in: margin ... (width - margin))
            next.append(
                FallingEmoji(
                    x: ex,
                    y: -Self.obstacleSize,
                    glyph: Self.emojiPool.randomElement()!,
                    vy: CGFloat.random(in: 1.4 ... 2.4)
                )
            )
        }

        let py = height - Self.playerBottomInset
        let hitRadius = (Self.playerSize + Self.obstacleSize) * 0.38

        for o in next {
            let dx = playerX - o.x
            let dy = py - o.y
            if hypot(dx, dy) < hitRadius {
                finalScore = score
                obstacles = []
                stopLoop()
                phase = .gameOver
                return
            }
        }

        obstacles = next
    }

    func movePlayer(toX x: CGFloat) {
        let half = Self.playerSize / 2
        playerX = min(max(x, half), width - half)
    }

    func nudgePlayer(delta: CGFloat) {
        movePlayer(toX: playerX + delta)
    }
}
