import SwiftUI

struct CameraView: View {
    @StateObject private var viewModel = CameraViewModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Camera preview placeholder
                CameraPreviewView()
                    .overlay(alignment: .top) {
                        if viewModel.isRecording {
                            RecordingIndicator(duration: viewModel.formattedDuration)
                                .padding(.top, 60)
                        }
                    }

                // Controls
                VStack(spacing: 20) {
                    // Film stock selector
                    FilmStockSelector(
                        selectedFilmStock: $viewModel.selectedFilmStock,
                        onSelectionChange: { stock in
                            viewModel.changeFilmStock(stock)
                        }
                    )
                    .disabled(viewModel.isRecording || viewModel.isProcessing)

                    // Record button
                    RecordButton(
                        isRecording: viewModel.isRecording,
                        isProcessing: viewModel.isProcessing
                    ) {
                        if viewModel.isRecording {
                            viewModel.stopRecording()
                        } else {
                            viewModel.startRecording()
                        }
                    }
                    .disabled(viewModel.isProcessing)
                }
                .padding(.vertical, 30)
                .background(Color.black.opacity(0.3))
            }

            // Processing overlay
            if viewModel.isProcessing {
                ProcessingIndicator(progress: viewModel.processingProgress)
            }

            // Completion message
            if case .completed = viewModel.recordingState {
                CompletedOverlay()
            }
        }
        .onAppear {
            viewModel.startSession()
        }
        .onDisappear {
            viewModel.stopSession()
        }
    }
}

// MARK: - Camera Preview

struct CameraPreviewView: View {
    var body: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .overlay {
                VStack(spacing: 10) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.white.opacity(0.5))
                    Text("Camera Preview")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.5))
                    Text("Live LUT preview will appear here")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.4))
                }
            }
    }
}

// MARK: - Recording Indicator

struct RecordingIndicator: View {
    let duration: String

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.red)
                .frame(width: 10, height: 10)
                .overlay {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 10, height: 10)
                        .opacity(0.5)
                        .scaleEffect(2)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: true)
                }

            Text("REC")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundColor(.white)

            Text(duration)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.7))
        .cornerRadius(20)
    }
}

// MARK: - Record Button

struct RecordButton: View {
    let isRecording: Bool
    let isProcessing: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .stroke(Color.white, lineWidth: 4)
                    .frame(width: 80, height: 80)

                if isRecording {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.red)
                        .frame(width: 30, height: 30)
                } else {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 70, height: 70)
                }
            }
        }
        .disabled(isProcessing)
        .opacity(isProcessing ? 0.5 : 1.0)
    }
}

// MARK: - Completed Overlay

struct CompletedOverlay: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.green)

            Text("Film developed!")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Text("Saved to Photos")
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(40)
        .background(Color.black.opacity(0.85))
        .cornerRadius(20)
        .transition(.scale.combined(with: .opacity))
    }
}

#Preview {
    CameraView()
}
