import SwiftUI

// MARK: - Animated Orb
struct AnimatedOrb: View {
    let color: Color
    let size: CGFloat
    let offset: CGSize
    let duration: Double
    let delay: Double

    @State private var pulse  = false
    @State private var drift  = false

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [color.opacity(0.55), color.opacity(0.0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: size / 2
                )
            )
            .frame(width: size, height: size)
            .scaleEffect(pulse ? 1.15 : 0.88)
            .offset(x: offset.width + (drift ? 18 : -18),
                    y: offset.height + (drift ? -14 : 14))
            .onAppear {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true).delay(delay)) {
                    pulse = true
                    drift = true
                }
            }
    }
}

// MARK: - Floating Particle
struct FloatingParticle: View {
    let x: CGFloat
    let size: CGFloat
    let duration: Double
    let delay: Double

    @State private var appear = false

    var body: some View {
        Circle()
            .fill(Color.white.opacity(appear ? 0.35 : 0.0))
            .frame(width: size, height: size)
            .offset(x: x, y: appear ? -500 : 200)
            .onAppear {
                withAnimation(.easeIn(duration: duration).repeatForever(autoreverses: false).delay(delay)) {
                    appear = true
                }
            }
    }
}

// MARK: - Spinning Ring Logo
struct AnimatedCrossLogo: View {
    @State private var scale  = false
    @State private var glow   = false
    @State private var spin   = false

    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    AngularGradient(
                        colors: [Color.cfAccent.opacity(0.0), Color.cfAccentLight.opacity(0.8),
                                 Color.cfTeal.opacity(0.4), Color.cfAccent.opacity(0.0)],
                        center: .center
                    ),
                    lineWidth: 2
                )
                .frame(width: 130, height: 130)
                .rotationEffect(.degrees(spin ? 360 : 0))
                .animation(.linear(duration: 6).repeatForever(autoreverses: false), value: spin)

            Circle()
                .fill(RadialGradient(
                    colors: [Color.cfAccent.opacity(0.25), Color.clear],
                    center: .center, startRadius: 20, endRadius: 70))
                .frame(width: 140, height: 140)
                .scaleEffect(glow ? 1.08 : 0.95)

            Circle()
                .fill(LinearGradient(
                    colors: [Color(hex: "#2D5BE3"), Color(hex: "#1A3A9C")],
                    startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 96, height: 96)
                .shadow(color: Color.cfAccent.opacity(0.6), radius: glow ? 24 : 12)

            Image(systemName: "cross.fill")
                .font(.system(size: 38, weight: .bold))
                .foregroundStyle(LinearGradient(
                    colors: [.white, Color(hex: "#BDD4FF")],
                    startPoint: .top, endPoint: .bottom))
                .scaleEffect(scale ? 1.06 : 0.96)
        }
        .onAppear {
            spin = true
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                glow  = true
                scale = true
            }
        }
    }
}

// MARK: - Feature Pill
struct FeaturePill: View {
    let icon: String
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color.cfTeal)
            Text(label)
                .font(CFFont.medium(11))
                .foregroundColor(Color(hex: "#7A95C2"))
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.06))
        .cornerRadius(CFRadius.pill)
        .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
            .stroke(Color.white.opacity(0.10), lineWidth: 0.8))
    }
}

// MARK: - Modern Text Field
struct ModernTextField: View {
    let placeholder: String
    @Binding var text: String
    var icon: String = "textformat"
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false

    @State private var isFocused  = false
    @State private var showSecret = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isFocused ? Color.cfAccent : Color(hex: "#9AABCA"))
                .frame(width: 20)
                .animation(.easeInOut(duration: 0.2), value: isFocused)

            Group {
                if isSecure && !showSecret {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .keyboardType(keyboardType)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
            }
            .font(CFFont.regular(15))
            .foregroundColor(Color.cfTextDark)
            .onTapGesture { isFocused = true }

            if isSecure {
                Button { showSecret.toggle() } label: {
                    Image(systemName: showSecret ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Color(hex: "#9AABCA"))
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 54)
        .background(
            RoundedRectangle(cornerRadius: CFRadius.md)
                .fill(Color(hex: "#F5F8FF"))
                .overlay(
                    RoundedRectangle(cornerRadius: CFRadius.md)
                        .stroke(
                            isFocused ? Color.cfAccent.opacity(0.7) : Color(hex: "#DDE4F0"),
                            lineWidth: isFocused ? 1.8 : 1.0
                        )
                )
        )
        .animation(.easeInOut(duration: 0.22), value: isFocused)
    }
}

// MARK: - Social Auth Button
struct SocialAuthButton: View {
    let title: String
    let icon: String
    let color: Color
    @State private var pressed = false

    var body: some View {
        Button {} label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
                Text(title)
                    .font(CFFont.medium(14))
                    .foregroundColor(Color.cfTextDark)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(hex: "#F5F8FF"))
            .cornerRadius(CFRadius.md)
            .overlay(RoundedRectangle(cornerRadius: CFRadius.md)
                .stroke(Color(hex: "#DDE4F0"), lineWidth: 1))
            .scaleEffect(pressed ? 0.96 : 1.0)
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.easeInOut(duration: 0.1)) { pressed = true  } }
                .onEnded   { _ in withAnimation(.easeInOut(duration: 0.1)) { pressed = false } }
        )
    }
}

// MARK: - AuthAltButton (backwards compatibility)
struct AuthAltButton: View {
    let title: String
    let icon: String
    var body: some View { SocialAuthButton(title: title, icon: icon, color: Color.cfAccent) }
}

// MARK: - Step Dot
struct StepDot: View {
    let index: Int
    let current: Int
    let label: String
    var isActive: Bool   { index == current }
    var isComplete: Bool { index < current  }

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                Circle()
                    .fill(isComplete ? Color.cfGreen : (isActive ? Color.cfAccentLight : Color.white.opacity(0.2)))
                    .frame(width: 28, height: 28)
                if isComplete {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                } else {
                    Text("\(index + 1)")
                        .font(CFFont.semibold(13))
                        .foregroundColor(isActive ? .white : Color.white.opacity(0.45))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: current)
            Text(label)
                .font(CFFont.regular(11))
                .foregroundColor(isActive ? .white : Color.white.opacity(0.4))
        }
    }
}

// MARK: - Gradient Sign In Button
private struct GradientSignInButton: View {
    let label: String
    let icon: String
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView().tint(.white).scaleEffect(0.9)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                    Text(label).font(CFFont.semibold(17))
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(LinearGradient(
                colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                startPoint: .leading, endPoint: .trailing))
            .cornerRadius(CFRadius.pill)
            .shadow(color: Color.cfAccent.opacity(0.45), radius: 14, y: 5)
        }
        .disabled(isLoading)
    }
}

// MARK: ─────────────────────────────────────────
// MARK: - WELCOME VIEW
// MARK: ─────────────────────────────────────────
struct WelcomeView: View {
    @State private var showSignIn = false
    @State private var showSignUp = false

    @State private var logoVisible     = false
    @State private var titleVisible    = false
    @State private var subtitleVisible = false
    @State private var pillsVisible    = false
    @State private var btnsVisible     = false

    private let particles: [(CGFloat, CGFloat, Double, Double)] = [
        (-140, 3, 7.0, 0.0), (60,  2, 8.5, 1.2), (130, 4, 6.5, 0.5),
        (-60,  2, 9.0, 2.1), (30,  3, 7.8, 3.0), (-20, 2, 6.2, 1.8),
    ]

    var body: some View {
        ZStack {
            // ── Background ───────────────────────
            LinearGradient(
                colors: [Color(hex: "#0C0E2B"), Color(hex: "#060818"), Color(hex: "#0A1525")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // ── Ambient orbs ─────────────────────
            AnimatedOrb(color: Color.cfAccent,       size: 340, offset: .init(width: -120, height: -220), duration: 5.5, delay: 0.0)
            AnimatedOrb(color: Color.cfTeal,          size: 260, offset: .init(width:  140, height: -160), duration: 4.8, delay: 0.6)
            AnimatedOrb(color: Color(hex: "#7B2FBE"), size: 200, offset: .init(width:  80,  height:  260), duration: 6.2, delay: 1.2)
            AnimatedOrb(color: Color.cfAccentLight,   size: 150, offset: .init(width: -90,  height:  300), duration: 4.0, delay: 0.3)

            // ── Particles ────────────────────────
            ForEach(Array(particles.enumerated()), id: \.offset) { _, p in
                FloatingParticle(x: p.0, size: p.1, duration: p.2, delay: p.3)
            }

            // ── Subtle grid ──────────────────────
            Canvas { ctx, size in
                let sp: CGFloat = 44
                var path = Path()
                var x: CGFloat = 0
                while x <= size.width  { path.move(to: .init(x: x, y: 0)); path.addLine(to: .init(x: x, y: size.height)); x += sp }
                var y: CGFloat = 0
                while y <= size.height { path.move(to: .init(x: 0, y: y)); path.addLine(to: .init(x: size.width, y: y)); y += sp }
                ctx.stroke(path, with: .color(.white.opacity(0.025)), lineWidth: 0.5)
            }
            .ignoresSafeArea()

            // ── Content ──────────────────────────
            VStack(spacing: 0) {
                Spacer()

                // Logo
                AnimatedCrossLogo()
                    .scaleEffect(logoVisible ? 1 : 0.3)
                    .opacity(logoVisible ? 1 : 0)
                    .animation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1), value: logoVisible)

                Spacer().frame(height: 36)

                // Title
                VStack(spacing: 6) {
                    Text("Clinic Flow")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [.white, Color(hex: "#BDD4FF"), Color.cfTeal.opacity(0.8)],
                            startPoint: .leading, endPoint: .trailing))
                        .opacity(titleVisible ? 1 : 0)
                        .offset(y: titleVisible ? 0 : 20)
                        .animation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.35), value: titleVisible)

                    Text("Navigate your healthcare journey")
                        .font(CFFont.regular(15))
                        .foregroundColor(Color(hex: "#7A95C2"))
                        .opacity(subtitleVisible ? 1 : 0)
                        .offset(y: subtitleVisible ? 0 : 14)
                        .animation(.easeOut(duration: 0.6).delay(0.52), value: subtitleVisible)
                }

                Spacer().frame(height: 36)

                // Feature pills
                HStack(spacing: 10) {
                    FeaturePill(icon: "calendar.badge.checkmark", label: "Appointments")
                    FeaturePill(icon: "clock.fill",               label: "Queue Tracking")
                    FeaturePill(icon: "folder.fill",              label: "Records")
                }
                .opacity(pillsVisible ? 1 : 0)
                .offset(y: pillsVisible ? 0 : 16)
                .animation(.easeOut(duration: 0.6).delay(0.68), value: pillsVisible)

                Spacer()

                // Buttons
                VStack(spacing: 14) {
                    // Sign In
                    Button { showSignIn = true } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Sign In")
                                .font(CFFont.semibold(17))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(LinearGradient(
                            colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                            startPoint: .leading, endPoint: .trailing))
                        .cornerRadius(CFRadius.pill)
                        .shadow(color: Color.cfAccent.opacity(0.5), radius: 16, y: 6)
                    }

                    // Sign Up
                    Button { showSignUp = true } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "person.badge.plus")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Create Account")
                                .font(CFFont.semibold(17))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white.opacity(0.08))
                        .cornerRadius(CFRadius.pill)
                        .overlay(RoundedRectangle(cornerRadius: CFRadius.pill)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1.2))
                    }

                    // Divider hint
                    HStack(spacing: 8) {
                        Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.8)
                        Text("Guest access coming soon")
                            .font(CFFont.regular(12))
                            .foregroundColor(Color(hex: "#3A5070"))
                            .fixedSize()
                        Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.8)
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, CFSpacing.lg)
                .opacity(btnsVisible ? 1 : 0)
                .offset(y: btnsVisible ? 0 : 30)
                .animation(.spring(response: 0.7, dampingFraction: 0.8).delay(0.82), value: btnsVisible)

                Spacer().frame(height: 52)
            }
        }
        .onAppear {
            logoVisible     = true
            titleVisible    = true
            subtitleVisible = true
            pillsVisible    = true
            btnsVisible     = true
        }
        .fullScreenCover(isPresented: $showSignIn) { SignInView() }
        .fullScreenCover(isPresented: $showSignUp) { SignUpView() }
    }
}

// MARK: ─────────────────────────────────────────
// MARK: - SIGN IN VIEW
// MARK: ─────────────────────────────────────────
struct SignInView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email    = ""
    @State private var password = ""
    @State private var showForgotPassword = false
    @State private var showSignUp         = false

    @State private var headerVisible = false
    @State private var formVisible   = false
    @State private var btnVisible    = false
    @State private var altVisible    = false
    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Split background
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color(hex: "#0C0E2B"), Color(hex: "#1A2B6D")],
                    startPoint: .top, endPoint: .bottom)
                .frame(height: 240)
                Color.white
            }
            .ignoresSafeArea()

            AnimatedOrb(color: Color.cfAccent, size: 200, offset: .init(width: -100, height: -280), duration: 5, delay: 0)
            AnimatedOrb(color: Color.cfTeal,    size: 140, offset: .init(width:  110, height: -240), duration: 4, delay: 0.5)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ───────────────────
                    VStack(alignment: .leading, spacing: 0) {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 38, height: 38)
                                .background(Color.white.opacity(0.14))
                                .clipShape(Circle())
                        }
                        .padding(.top, 60)

                        Spacer().frame(height: 24)

                        Text("Welcome Back")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundStyle(LinearGradient(
                                colors: [.white, Color(hex: "#BDD4FF")],
                                startPoint: .leading, endPoint: .trailing))

                        Text("Sign in to your account")
                            .font(CFFont.regular(15))
                            .foregroundColor(Color(hex: "#7A95C2"))
                            .padding(.top, 4)
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .opacity(headerVisible ? 1 : 0)
                    .offset(y: headerVisible ? 0 : -20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05), value: headerVisible)

                    Spacer().frame(height: 32)

                    // ── Form card ────────────────
                    VStack(spacing: CFSpacing.md) {
                        ModernTextField(placeholder: "Email or Phone Number",
                                        text: $email, icon: "envelope.fill", keyboardType: .emailAddress)
                        ModernTextField(placeholder: "Password",
                                        text: $password, icon: "lock.fill", isSecure: true)
                        HStack {
                            Spacer()
                            Button { showForgotPassword = true } label: {
                                Text("Forgot Password?")
                                    .font(CFFont.medium(14))
                                    .foregroundColor(Color.cfAccentLight)
                            }
                        }
                    }
                    .padding(CFSpacing.lg)
                    .background(Color.white)
                    .cornerRadius(CFRadius.xl)
                    .shadow(color: Color.cfAccent.opacity(0.10), radius: 24, y: 8)
                    .padding(.horizontal, CFSpacing.md)
                    .offset(x: shakeOffset)
                    .opacity(formVisible ? 1 : 0)
                    .offset(y: formVisible ? 0 : 30)
                    .animation(.spring(response: 0.65, dampingFraction: 0.78).delay(0.15), value: formVisible)

                    Spacer().frame(height: CFSpacing.lg)

                    // ── Sign In button ────────────
                    GradientSignInButton(label: "Sign In", icon: "arrow.right.circle.fill",
                                         isLoading: authVM.isLoading) {
                        if email.isEmpty || password.isEmpty { triggerShake() }
                        else { authVM.signIn(email: email, password: password) }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .opacity(btnVisible ? 1 : 0)
                    .offset(y: btnVisible ? 0 : 20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.28), value: btnVisible)

                    Spacer().frame(height: CFSpacing.lg)

                    // ── Divider ───────────────────
                    HStack {
                        Rectangle().fill(Color(hex: "#E5EAF3")).frame(height: 1)
                        Text("or continue with")
                            .font(CFFont.regular(13))
                            .foregroundColor(Color(hex: "#9AABCA"))
                            .fixedSize()
                            .padding(.horizontal, 12)
                        Rectangle().fill(Color(hex: "#E5EAF3")).frame(height: 1)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .opacity(altVisible ? 1 : 0)
                    .animation(.easeOut(duration: 0.5).delay(0.38), value: altVisible)

                    Spacer().frame(height: CFSpacing.md)

                    HStack(spacing: CFSpacing.sm) {
                        SocialAuthButton(title: "Phone",   icon: "phone.fill",  color: Color(hex: "#25D366"))
                        SocialAuthButton(title: "Face ID", icon: "faceid",      color: Color.cfAccent)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .opacity(altVisible ? 1 : 0)
                    .offset(y: altVisible ? 0 : 12)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.44), value: altVisible)

                    Spacer().frame(height: CFSpacing.xl)

                    HStack {
                        Spacer()
                        Text("Don't have an account?  ")
                            .font(CFFont.regular(14))
                            .foregroundColor(Color(hex: "#7A95C2"))
                        Button { showSignUp = true } label: {
                            Text("Sign Up")
                                .font(CFFont.semibold(14))
                                .foregroundColor(Color.cfAccentLight)
                        }
                        Spacer()
                    }
                    .opacity(altVisible ? 1 : 0)
                    .animation(.easeOut.delay(0.50), value: altVisible)

                    Spacer().frame(height: 48)
                }
            }
        }
        .onAppear {
            headerVisible = true
            formVisible   = true
            btnVisible    = true
            altVisible    = true
        }
        .sheet(isPresented: $showForgotPassword) { ForgotPasswordView() }
        .fullScreenCover(isPresented: $showSignUp) { SignUpView() }
    }

    private func triggerShake() {
        let seq: [CGFloat] = [0, -12, 12, -8, 8, -4, 4, 0]
        for (i, v) in seq.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.06) {
                withAnimation(.linear(duration: 0.06)) { shakeOffset = v }
            }
        }
    }
}

// MARK: ─────────────────────────────────────────
// MARK: - SIGN UP VIEW
// MARK: ─────────────────────────────────────────
struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel

    @State private var fullName        = ""
    @State private var email           = ""
    @State private var phone           = ""
    @State private var dob             = ""
    @State private var password        = ""
    @State private var confirmPassword = ""
    @State private var agreed          = false
    @State private var currentStep     = 0

    @State private var headerVisible = false
    @State private var formVisible   = false
    @State private var btnVisible    = false

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                LinearGradient(
                    colors: [Color(hex: "#0C0E2B"), Color(hex: "#1A2B6D")],
                    startPoint: .top, endPoint: .bottom)
                .frame(height: 220)
                Color.white
            }
            .ignoresSafeArea()

            AnimatedOrb(color: Color.cfAccent,       size: 200, offset: .init(width: -100, height: -270), duration: 5,   delay: 0.0)
            AnimatedOrb(color: Color(hex: "#7B2FBE"), size: 160, offset: .init(width:  110, height: -230), duration: 4.5, delay: 0.4)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {

                    // ── Header ───────────────────
                    VStack(alignment: .leading, spacing: 0) {
                        Button { dismiss() } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 38, height: 38)
                                .background(Color.white.opacity(0.14))
                                .clipShape(Circle())
                        }
                        .padding(.top, 60)

                        Spacer().frame(height: 20)

                        Text("Create Account")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundStyle(LinearGradient(
                                colors: [.white, Color(hex: "#BDD4FF")],
                                startPoint: .leading, endPoint: .trailing))

                        Text("Join Clinic Flow today")
                            .font(CFFont.regular(15))
                            .foregroundColor(Color(hex: "#7A95C2"))
                            .padding(.top, 4)

                        // Step indicator
                        HStack(spacing: 8) {
                            StepDot(index: 0, current: currentStep, label: "Personal")
                            Rectangle()
                                .fill(currentStep > 0 ? Color.cfAccentLight : Color.white.opacity(0.2))
                                .frame(height: 2).frame(maxWidth: 48)
                                .animation(.easeInOut(duration: 0.4), value: currentStep)
                            StepDot(index: 1, current: currentStep, label: "Security")
                        }
                        .padding(.top, CFSpacing.md)
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .opacity(headerVisible ? 1 : 0)
                    .offset(y: headerVisible ? 0 : -20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05), value: headerVisible)

                    Spacer().frame(height: 28)

                    // ── Form card ────────────────
                    VStack(spacing: CFSpacing.md) {
                        if currentStep == 0 {
                            ModernTextField(placeholder: "Full Name",    text: $fullName, icon: "person.fill")
                            ModernTextField(placeholder: "Email Address",text: $email,    icon: "envelope.fill",    keyboardType: .emailAddress)
                            ModernTextField(placeholder: "Phone Number", text: $phone,    icon: "phone.fill",       keyboardType: .phonePad)
                            ModernTextField(placeholder: "Date of Birth (mm/dd/yyyy)", text: $dob, icon: "calendar")
                        } else {
                            ModernTextField(placeholder: "Create Password",  text: $password,        icon: "lock.fill",       isSecure: true)
                            ModernTextField(placeholder: "Confirm Password", text: $confirmPassword,  icon: "lock.shield.fill", isSecure: true)

                            HStack(alignment: .top, spacing: 10) {
                                Button { agreed.toggle() } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(agreed ? Color.cfAccent : Color.clear)
                                            .frame(width: 22, height: 22)
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(agreed ? Color.cfAccent : Color(hex: "#DDE4F0"), lineWidth: 1.5)
                                            .frame(width: 22, height: 22)
                                        if agreed {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: agreed)
                                }
                                Text("I agree to the \(Text("Terms & Conditions").font(CFFont.semibold(13)).foregroundColor(.cfAccent))")
                                    .font(CFFont.regular(13))
                                    .foregroundColor(Color(hex: "#7A95C2"))
                            }
                        }
                    }
                    .padding(CFSpacing.lg)
                    .background(Color.white)
                    .cornerRadius(CFRadius.xl)
                    .shadow(color: Color.cfAccent.opacity(0.10), radius: 24, y: 8)
                    .padding(.horizontal, CFSpacing.md)
                    .opacity(formVisible ? 1 : 0)
                    .offset(y: formVisible ? 0 : 30)
                    .animation(.spring(response: 0.65, dampingFraction: 0.78).delay(0.15), value: formVisible)
                    .animation(.spring(response: 0.5, dampingFraction: 0.8), value: currentStep)

                    Spacer().frame(height: CFSpacing.lg)

                    // ── Next / Create button ──────
                    GradientSignInButton(
                        label: currentStep == 0 ? "Continue" : "Create Account",
                        icon:  currentStep == 0 ? "arrow.right.circle.fill" : "checkmark.circle.fill",
                        isLoading: authVM.isLoading
                    ) {
                        if currentStep == 0 {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { currentStep = 1 }
                        } else {
                            authVM.signUp(fullName: fullName, email: email, phone: phone,
                                          dob: dob, password: password)
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .opacity(btnVisible ? 1 : 0)
                    .offset(y: btnVisible ? 0 : 20)
                    .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.28), value: btnVisible)

                    if currentStep == 1 {
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) { currentStep = 0 }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.left").font(.system(size: 13, weight: .semibold))
                                Text("Back to Personal Info").font(CFFont.medium(14))
                            }
                            .foregroundColor(Color(hex: "#7A95C2"))
                            .frame(maxWidth: .infinity)
                            .padding(.top, 8)
                        }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }

                    Spacer().frame(height: CFSpacing.lg)

                    HStack {
                        Spacer()
                        Text("Already have an account?  ")
                            .font(CFFont.regular(14))
                            .foregroundColor(Color(hex: "#7A95C2"))
                        Button { dismiss() } label: {
                            Text("Sign In")
                                .font(CFFont.semibold(14))
                                .foregroundColor(Color.cfAccentLight)
                        }
                        Spacer()
                    }
                    .opacity(btnVisible ? 1 : 0)
                    .animation(.easeOut.delay(0.38), value: btnVisible)

                    Spacer().frame(height: 48)
                }
            }
        }
        .onAppear {
            headerVisible = true
            formVisible   = true
            btnVisible    = true
        }
    }
}

// MARK: ─────────────────────────────────────────
// MARK: - FORGOT PASSWORD VIEW
// MARK: ─────────────────────────────────────────
struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email      = ""
    @State private var sent       = false
    @State private var contentVis = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            // Top gradient wave
            VStack {
                ZStack(alignment: .bottom) {
                    LinearGradient(
                        colors: [Color(hex: "#0C0E2B"), Color(hex: "#1A2B6D")],
                        startPoint: .top, endPoint: .bottom)
                    .frame(height: 200)

                    AnimatedOrb(color: Color.cfAccent, size: 180,
                                offset: .init(width: 80, height: -100), duration: 5, delay: 0)

                    // Badge icon
                    ZStack {
                        Circle()
                            .fill(LinearGradient(
                                colors: [Color(hex: "#2D5BE3"), Color(hex: "#4B7BFF")],
                                startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 80, height: 80)
                            .shadow(color: Color.cfAccent.opacity(0.5), radius: 16)
                        Image(systemName: sent ? "checkmark.circle.fill" : "lock.fill")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundColor(.white)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: sent)
                    }
                    .offset(y: 40)
                }
                Spacer()
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 38, height: 38)
                        .background(Color.white.opacity(0.14))
                        .clipShape(Circle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, 60)

                Spacer().frame(height: 100)

                VStack(spacing: CFSpacing.sm) {
                    Text(sent ? "Email Sent!" : "Forgot Password?")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(Color.cfTextDark)
                        .animation(.spring(), value: sent)

                    Text(sent
                         ? "Check your inbox for reset instructions."
                         : "Enter your email and we'll send you a link to reset your password.")
                        .font(CFFont.regular(14))
                        .foregroundColor(Color(hex: "#7A95C2"))
                        .multilineTextAlignment(.center)
                        .animation(.easeInOut, value: sent)
                }
                .padding(.horizontal, CFSpacing.xl)
                .opacity(contentVis ? 1 : 0)
                .offset(y: contentVis ? 0 : 16)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1), value: contentVis)

                Spacer().frame(height: CFSpacing.xl)

                if !sent {
                    VStack(spacing: CFSpacing.md) {
                        ModernTextField(placeholder: "Email Address", text: $email,
                                        icon: "envelope.fill", keyboardType: .emailAddress)
                        GradientSignInButton(label: "Send Reset Link", icon: "paperplane.fill") {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { sent = true }
                        }
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                } else {
                    Button { dismiss() } label: {
                        Text("Back to Sign In")
                            .font(CFFont.semibold(16))
                            .foregroundColor(Color.cfAccentLight)
                            .frame(maxWidth: .infinity)
                            .frame(height: 56)
                            .background(Color.cfAccent.opacity(0.10))
                            .cornerRadius(CFRadius.pill)
                    }
                    .padding(.horizontal, CFSpacing.md)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }

                Spacer()

                Button { dismiss() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.left").font(.system(size: 13))
                        Text("Back to Sign In").font(CFFont.medium(14))
                    }
                    .foregroundColor(Color(hex: "#9AABCA"))
                }
                .padding(.bottom, 40)
                .opacity(contentVis ? 1 : 0)
                .animation(.easeOut.delay(0.3), value: contentVis)
            }
        }
        .onAppear { contentVis = true }
    }
}
