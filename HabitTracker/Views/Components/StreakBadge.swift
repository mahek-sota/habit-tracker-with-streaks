//
//  StreakBadge.swift
//  HabitTracker
//
//  Compact flame + count pill shown on each habit row and detail screen.
//

import SwiftUI

struct StreakBadge: View {
    let streak: Int
    var color: Color = .orange

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "flame.fill")
                .font(.caption2)
            Text("\(streak)")
                .font(.caption.weight(.bold))
                .contentTransition(.numericText())
        }
        .foregroundStyle(streak > 0 ? color : Color.secondary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule().fill((streak > 0 ? color : Color.secondary).opacity(0.15))
        )
        .accessibilityLabel("\(streak) day streak")
    }
}

#Preview {
    VStack(spacing: 12) {
        StreakBadge(streak: 0)
        StreakBadge(streak: 7)
        StreakBadge(streak: 42, color: .red)
    }
    .padding()
}
