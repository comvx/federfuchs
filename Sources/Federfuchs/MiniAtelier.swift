import SwiftUI

/// The mini window shows the central 160 × 111 pixels at their native 2× scale.
struct MiniAtelier: View {
    let desk: Desk
    @State private var controls = false
    @State private var hideAt: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            StudioScene(place: desk.game.place, outfit: desk.game.outfit,
                        sleeping: desk.sleeping && !desk.reminder.visible, typing: desk.typing,
                        reminding: desk.reminder.holdingWhip, away: desk.fox.outside,
                        fur: desk.game.fur, machine: desk.game.machine, compact: true)
                .frame(width: 440, height: 222) // grid: ok exact 2× artwork height
                .padding(.leading, 48)
                .frame(width: Ink.miniSize.width, height: Ink.miniSize.height)
                .clipped()
            DragSurface { desk.toggleSize() }
                .accessibilityHidden(true)
            if controls {
                VStack {
                    HStack(spacing: 8) {
                        if desk.testingGame {
                            Button("Test beenden") { desk.endTestGame() }
                                .buttonStyle(SoftButton())
                        }
                        Spacer()
                        Button { desk.toggleSize() } label: {
                            HStack(spacing: 8) {
                                Text(progress).monospacedDigit().font(Ink.small.bold())
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                            }.foregroundStyle(.white)
                            .padding(.horizontal, 12).frame(height: 32)
                            .background(.black.opacity(0.72), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .help("Atelier öffnen (⌘K oder Doppelklick)")
                        .accessibilityLabel("Atelier öffnen. " + progress)
                    }
                    Spacer()
                }
                .padding(8)
            }
            if desk.reminder.visible {
                VStack {
                    Spacer()
                    ReminderBanner(desk: desk)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Ink.paper, in: RoundedRectangle(cornerRadius: Ink.radius))
                }.padding(8)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.14), value: controls)
        .onContinuousHover { event in
            switch event {
            case .active:
                controls = true
                if (hideAt ?? .distantPast).timeIntervalSinceNow < 1.5 { hideAt = .now + 2 }
            case .ended:
                hideAt = nil
                controls = false
            }
        }
        .task(id: hideAt) {
            guard let hideAt else { return }
            try? await Task.sleep(for: .seconds(max(0, hideAt.timeIntervalSinceNow)))
            if !Task.isCancelled { controls = false }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Federfuchs. " + progress)
        .accessibilityAction(named: "Zum Atelier") { desk.toggleSize() }
    }

    private var progress: String {
        if desk.save.paused { return "Pausiert" }
        if desk.game.reward != nil { return "Geschafft!" }
        if let goal = desk.game.active { return "\(desk.game.words) / \(goal.words)" }
        return "Atelier"
    }
}

private struct DragSurface: NSViewRepresentable {
    var restore: () -> Void

    final class Surface: NSView {
        var restore: (() -> Void)?
        override var mouseDownCanMoveWindow: Bool { false }

        override func mouseDown(with event: NSEvent) {
            if event.clickCount == 2 { restore?() }
            else { window?.performDrag(with: event) }
        }
    }

    func makeNSView(context: Context) -> Surface { Surface() }
    func updateNSView(_ view: Surface, context: Context) { view.restore = restore }
}
