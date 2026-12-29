import SwiftUI

@main
struct ShiftApp: App {
    var body: some Scene { WindowGroup { GameView() } }
}

struct Block {
    var x: CGFloat
    let top: Bool
}

struct GameView: View {
    @AppStorage("best") private var best = 0
    @State private var y: CGFloat = 1
    @State private var up = false
    @State private var blocks: [Block] = []
    @State private var score = 0
    @State private var running = false
    private let timer = Timer.publish(every: 1.0 / 60, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            let top = h * 0.25, bottom = h * 0.75
            ZStack {
                Color.black
                Rectangle().fill(.white).frame(width: w, height: 3).position(x: w / 2, y: top)
                Rectangle().fill(.white).frame(width: w, height: 3).position(x: w / 2, y: bottom)
                RoundedRectangle(cornerRadius: 8).fill(.mint)
                    .frame(width: 36, height: 36)
                    .position(x: 70, y: top + 20 + y * (bottom - top - 40))
                ForEach(blocks.indices, id: \.self) { i in
                    Rectangle().fill(.pink)
                        .frame(width: 30, height: (bottom - top) * 0.45)
                        .position(x: blocks[i].x, y: blocks[i].top ? top + (bottom - top) * 0.225 : bottom - (bottom - top) * 0.225)
                }
                VStack(spacing: 8) {
                    Text("Артем Тапалко: Shift Game").font(.title2.bold())
                    Text("Очки: \(score)   Рекорд: \(best)")
                    if !running { Text("Тапни, чтобы играть") }
                }
                .foregroundColor(.white)
                .position(x: w / 2, y: h * 0.13)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                if running {
                    up.toggle()
                } else {
                    blocks = []; score = 0; y = 1; up = false; running = true
                }
            }
            .onReceive(timer) { _ in
                guard running else { return }
                y = min(1, max(0, y + (up ? -0.06 : 0.06)))
                let speed = 4 + CGFloat(score) * 0.15
                for i in blocks.indices { blocks[i].x -= speed }
                if let first = blocks.first, first.x < -20 {
                    blocks.removeFirst()
                    score += 1
                    best = max(best, score)
                }
                if (blocks.last?.x ?? 0) < w - 220 {
                    blocks.append(Block(x: w + 30, top: Bool.random()))
                }
                let py = top + 20 + y * (bottom - top - 40)
                for b in blocks where abs(b.x - 70) < 32 {
                    let edge = (bottom - top) * 0.45
                    if b.top ? py - 16 < top + edge : py + 16 > bottom - edge {
                        running = false
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}
