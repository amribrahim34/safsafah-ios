import Observation
import SwiftUI

enum ToastType {
    case success, error, info

    var color: Color {
        switch self {
        case .success: return Color(red: 0x2E / 255, green: 0x9E / 255, blue: 0x6A / 255)
        case .error: return Color(red: 0xD3 / 255, green: 0x5E / 255, blue: 0x4E / 255)
        case .info: return .brandPrimary
        }
    }

    var icon: String {
        switch self {
        case .success: return "checkmark"
        case .error: return "xmark"
        case .info: return "info"
        }
    }
}

/// A toast that drops in at the top and dismisses itself. A new one replaces the one on screen.
@Observable
final class ToastState {
    struct Toast: Equatable {
        let id: Int
        let message: String
        let type: ToastType
        let seconds: Double
    }

    private(set) var current: Toast?
    private var nextId = 0

    func show(_ message: String, _ type: ToastType = .success, seconds: Double = 2) {
        nextId += 1
        current = Toast(id: nextId, message: message, type: type, seconds: seconds)
    }

    func dismiss(_ id: Int? = nil) {
        if id == nil || current?.id == id { current = nil }
    }
}

struct TopToastHost: View {
    let state: ToastState

    var body: some View {
        ZStack {
            if let toast = state.current {
                TopToastCard(toast: toast)
                    .id(toast.id)
                    .onTapGesture { state.dismiss() }
                    .transition(.move(edge: .top).combined(with: .opacity).combined(with: .scale(scale: 0.9)))
                    .task {
                        try? await Task.sleep(for: .seconds(toast.seconds))
                        if !Task.isCancelled { state.dismiss(toast.id) }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: state.current)
    }
}

private struct TopToastCard: View {
    let toast: ToastState.Toast
    @State private var popped = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(toast.type.color.opacity(0.15)).frame(width: 34, height: 34)
                Circle().fill(toast.type.color).frame(width: 26, height: 26)
                    .overlay(Image(systemName: toast.type.icon).font(.system(size: 12, weight: .bold)).foregroundStyle(.white))
                    .scaleEffect(popped ? 1 : 0)
            }
            Text(toast.message)
                .font(.cairo(14, .semiBold)).foregroundStyle(Color.textPrimary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.surfaceFill, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.18), radius: 10, y: 4)
        .frame(maxWidth: 480)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .onAppear {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) { popped = true }
        }
    }
}
