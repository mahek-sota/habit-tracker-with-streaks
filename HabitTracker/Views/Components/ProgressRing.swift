//
//  ProgressRing.swift
//  HabitTracker
//
//  A circular progress indicator used for completion rates. Animates whenever
//  its `progress` changes.
//

import SwiftUI

struct ProgressRing: View {
    var progress: Double          // 0...1
    var color: Color
    var lineWidth: CGFloat = 8
    var content: AnyView? = nil

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.18), lineWidth: lineWidth)

            Circle()
                .trim(from: 0, to: max(0.0001, min(progress, 1)))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: progress)

            if let content {
                content
            }
        }
    }
}

#Preview {
    HStack(spacing: 24) {
        ProgressRing(progress: 0.3, color: .blue)
        ProgressRing(
            progress: 0.75,
            color: .green,
            content: AnyView(Text("75%").font(.caption.bold()))
        )
    }
    .frame(height: 80)
    .padding()
}
