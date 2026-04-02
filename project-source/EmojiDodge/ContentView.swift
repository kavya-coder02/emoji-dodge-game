import SwiftUI

struct ContentView: View {
    @StateObject private var game = GameController()

    var body: some View {
        ZStack {
            Color(red: 0.06, green: 0.06, blue: 0.12)
                .ignoresSafeArea()

            switch game.phase {
            case .home:
                HomeView(start: { game.startGame() })
            case .playing:
                GamePlayView(game: game)
            case .gameOver:
                GameOverView(
                    score: game.finalScore,
                    playAgain: { game.playAgain() },
                    home: { game.goHome() }
                )
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct HomeView: View {
    let start: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Emoji Dodge")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("Avoid the falling emojis!")
                .font(.title3)
                .foregroundStyle(Color(red: 0.66, green: 0.69, blue: 1))

            Text("Drag to move your character. Survive as long as you can.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color(white: 0.55))
                .padding(.horizontal, 32)
                .padding(.bottom, 16)

            Button(action: start) {
                Text("Start Game")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: 280)
                    .padding(.vertical, 16)
                    .background(Color(red: 0.39, green: 0.4, blue: 0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

private struct GamePlayView: View {
    @ObservedObject var game: GameController

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color(red: 0.07, green: 0.07, blue: 0.18)

                VStack {
                    Text("Score")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(white: 0.45))
                        .textCase(.uppercase)
                        .tracking(1)
                    Text("\(game.score)")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color(red: 0.88, green: 0.9, blue: 1))
                    Spacer()
                }
                .padding(.top, 8)

                ForEach(game.obstacles) { o in
                    Text(o.glyph)
                        .font(.system(size: 34))
                        .position(x: o.x, y: o.y)
                }

                Text("🙂")
                    .font(.system(size: 40))
                    .position(
                        x: game.playerX,
                        y: h - GameController.playerBottomInset
                    )

                VStack {
                    Spacer()
                    HStack {
                        Button {
                            game.nudgePlayer(delta: -w * 0.12)
                        } label: {
                            Text("◀")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(Color(red: 0.65, green: 0.7, blue: 1))
                                .frame(width: 56, height: 56)
                                .background(Color(red: 0.12, green: 0.12, blue: 0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color(red: 0.18, green: 0.18, blue: 0.33), lineWidth: 1)
                                )
                        }

                        Text("Drag to move")
                            .font(.caption)
                            .foregroundStyle(Color(white: 0.3))

                        Button {
                            game.nudgePlayer(delta: w * 0.12)
                        } label: {
                            Text("▶")
                                .font(.title2.weight(.bold))
                                .foregroundStyle(Color(red: 0.65, green: 0.7, blue: 1))
                                .frame(width: 56, height: 56)
                                .background(Color(red: 0.12, green: 0.12, blue: 0.25))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color(red: 0.18, green: 0.18, blue: 0.33), lineWidth: 1)
                                )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        game.movePlayer(toX: value.location.x)
                    }
            )
            .onAppear {
                game.configure(width: w, height: h)
            }
            .onChange(of: geo.size) { _, new in
                game.configure(width: new.width, height: new.height)
            }
        }
    }
}

private struct GameOverView: View {
    let score: Int
    let playAgain: () -> Void
    let home: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Game Over")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.99, green: 0.65, blue: 0.65))

            Text("Score: \(score)")
                .font(.title2)
                .foregroundStyle(Color(red: 0.88, green: 0.9, blue: 1))

            Button(action: playAgain) {
                Text("Play Again")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: 280)
                    .padding(.vertical, 16)
                    .background(Color(red: 0.39, green: 0.4, blue: 0.95))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .padding(.top, 8)

            Button("Home", action: home)
                .foregroundStyle(Color(white: 0.55))
        }
    }
}

#Preview {
    ContentView()
}
