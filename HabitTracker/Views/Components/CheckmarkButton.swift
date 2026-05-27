//
//  CheckmarkButton.swift
//  HabitTracker
//
//  The satisfying tap target on each habit row. Springs and pops when toggled
//  and fires a haptic so completing a habit feels rewarding.
//

import SwiftUI

struct CheckmarkButton: View {
    let isCompleted: Bool
    let color: Color
    let action: () -> Void

    @State private var pop = false

    var body: some View {
        Button {
            Haptics.impact(isCompleted ? .light : .medium)
            if !isCompleted { Haptics.success() }
            action()
            triggerPop()
        } label: {
            ZStack {
                Circle()
                    .strokeBorder(color.opacity(isCompleted ? 0 : 0.5), lineWidth: 2)
                    .background(
                        Circle().fill(isCompleted ? color : Color.clear)
                    )

                Image(systemName: "checkmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .scaleEffect(isCompleted ? 1 : 0.1)
                    .opacity(isCompleted ? 1 : 0)
            }
            .frame(width: 32, height: 32)
            .scaleEffect(pop ? 1.25 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.5), value: pop)
            .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isCompleted)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isCompleted ? "Mark as not done" : "Mark as done")
    }

    private func triggerPop() {
        pop = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 140_000_000)
            pop = false
        }
    }
}

#Preview {
    struct Demo: View {
        @State private var done = false
        var body: some View {
            CheckmarkButton(isCompleted: done, color: .purple) { done.toggle() }
                .padding()
        }
    }
    return Demo()
}
