import SwiftUI

// MARK: - Primary Button
struct CFPrimaryButton: View {
    let title: String
    var style: CFButtonStyle
    var isLoading: Bool
    let action: () -> Void

    enum CFButtonStyle { case filled, outline, destructive }

    init(
        _ title: String,
        style: CFButtonStyle = .filled,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title     = title
        self.style     = style
        self.isLoading = isLoading
        self.action    = action
    }

    var body: some View {
        Button(action: action) {
            HStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title)
                        .font(CFFont.semibold(16))
                        .foregroundColor(textColor)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(backgroundColor)
            .cornerRadius(CFRadius.pill)
            .overlay(
                RoundedRectangle(cornerRadius: CFRadius.pill)
                    .stroke(borderColor, lineWidth: style == .outline ? 1.5 : 0)
            )
        }
        .disabled(isLoading)
    }

    private var backgroundColor: Color {
        switch style {
        case .filled:      return Color.cfAccent
        case .outline:     return Color.clear
        case .destructive: return Color.cfRed
        }
    }
    private var textColor: Color {
        switch style {
        case .filled, .destructive: return .white
        case .outline:              return Color.cfAccent
        }
    }
    private var borderColor: Color {
        style == .outline ? Color.cfAccent : Color.clear
    }
}

// MARK: - Text Field
struct CFTextField: View {
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    var isDark: Bool = false

    @State private var isSecureVisible = false

    var body: some View {
        HStack {
            if isSecure && !isSecureVisible {
                SecureField(placeholder, text: $text)
                    .font(CFFont.regular(15))
                    .foregroundColor(isDark ? .white : Color.cfTextDark)
            } else {
                TextField(placeholder, text: $text)
                    .font(CFFont.regular(15))
                    .foregroundColor(isDark ? .white : Color.cfTextDark)
                    .keyboardType(keyboardType)
            }
            if isSecure {
                Button {
                    isSecureVisible.toggle()
                } label: {
                    Image(systemName: isSecureVisible ? "eye.slash" : "eye")
                        .foregroundColor(.cfTextSecondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 50)
        .background(isDark ? Color.cfDivider : Color.cfInputBG)
        .cornerRadius(CFRadius.md)
    }
}

// MARK: - Card
struct CFCard<Content: View>: View {
    let content: Content
    var isDark: Bool = true
    var padding: CGFloat = CFSpacing.md

    init(isDark: Bool = true, padding: CGFloat = CFSpacing.md, @ViewBuilder content: () -> Content) {
        self.isDark  = isDark
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(isDark ? Color.cfCardBG : Color.white)
            .cornerRadius(CFRadius.lg)
    }
}

// MARK: - Nav Bar
// isDark is first optional so callers can write: CFNavBar(title: "X", isDark: false) { dismiss() }
struct CFNavBar: View {
    let title: String
    var isDark: Bool           = true
    var showBack: Bool         = true
    var showNotification: Bool = false
    var onBack: (() -> Void)?
    var onNotification: (() -> Void)?

    var body: some View {
        HStack {
            if showBack {
                Button(action: { onBack?() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(isDark ? .white : Color.cfTextDark)
                        .frame(width: 36, height: 36)
                        .background(isDark ? Color.cfDivider : Color.cfInputBG)
                        .clipShape(Circle())
                }
            }
            Spacer()
            Text(title)
                .font(CFFont.bold(18))
                .foregroundColor(isDark ? .white : Color.cfTextDark)
            Spacer()
            if showNotification {
                Button(action: { onNotification?() }) {
                    Image(systemName: "bell")
                        .font(.system(size: 18))
                        .foregroundColor(isDark ? .white : Color.cfTextDark)
                        .frame(width: 36, height: 36)
                        .background(isDark ? Color.cfDivider : Color.cfInputBG)
                        .clipShape(Circle())
                }
            } else if showBack {
                Spacer().frame(width: 36)
            }
        }
        .padding(.horizontal, CFSpacing.md)
        .padding(.top, 8)
    }
}

// MARK: - Doctor Initials Avatar
struct DoctorAvatar: View {
    let initials: String
    let color: String
    var size: CGFloat = 50

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: color).opacity(0.2))
                .frame(width: size, height: size)
            Text(initials)
                .font(CFFont.bold(size * 0.3))
                .foregroundColor(Color(hex: color))
        }
    }
}

// MARK: - Status Badge
struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(CFFont.medium(11))
            .foregroundColor(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .cornerRadius(CFRadius.pill)
    }
}

// MARK: - Section Header
struct SectionHeader: View {
    let title: String
    var isDark: Bool = true

    var body: some View {
        Text(title)
            .font(CFFont.semibold(12))
            .foregroundColor(.cfTextSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, CFSpacing.md)
    }
}

// MARK: - Loading Overlay
struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.5)
                .padding(32)
                .background(Color.cfCardBG)
                .cornerRadius(CFRadius.lg)
        }
    }
}

// MARK: - Empty State
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: CFSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.cfTextSecondary)
            Text(title)
                .font(CFFont.semibold(18))
                .foregroundColor(.white)
            Text(message)
                .font(CFFont.regular(14))
                .foregroundColor(.cfTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
