import SwiftUI

struct ProcessingIndicator: View {
    let progress: Double

    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()

            VStack(spacing: 30) {
                // Film reel animation
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 4)
                        .frame(width: 100, height: 100)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.white, lineWidth: 4)
                        .frame(width: 100, height: 100)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear, value: progress)

                    Image(systemName: "film")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                }

                VStack(spacing: 10) {
                    Text("Developing film...")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)

                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 16, design: .monospaced))
                        .foregroundColor(.white.opacity(0.8))
                }

                VStack(spacing: 8) {
                    ProcessingStep(name: "Film emulation", isComplete: progress > 0.1, isCurrent: progress <= 0.5)
                    ProcessingStep(name: "Tone mapping", isComplete: progress > 0.5, isCurrent: progress > 0.1 && progress <= 0.8)
                    ProcessingStep(name: "HDR export", isComplete: progress > 0.8, isCurrent: progress > 0.5 && progress <= 0.9)
                    ProcessingStep(name: "Saving to Photos", isComplete: progress > 0.9, isCurrent: progress > 0.8)
                }
                .padding(.horizontal, 40)
            }
        }
    }
}

struct ProcessingStep: View {
    let name: String
    let isComplete: Bool
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 12) {
            if isComplete {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            } else if isCurrent {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.7)
            } else {
                Image(systemName: "circle")
                    .foregroundColor(.white.opacity(0.3))
            }

            Text(name)
                .font(.system(size: 14))
                .foregroundColor(isComplete || isCurrent ? .white : .white.opacity(0.5))

            Spacer()
        }
    }
}

#Preview {
    ProcessingIndicator(progress: 0.6)
}
