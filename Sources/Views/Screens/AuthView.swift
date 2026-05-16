import SwiftUI

struct AuthView: View {
    @State private var authManager = AuthManager.shared
    @State private var isLogin = true
    @State private var email = ""
    @State private var username = ""
    @State private var password = ""
    @State private var appeared = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(.systemBackground).ignoresSafeArea()
                LinearGradient(
                    colors: [Design.accent.opacity(0.04), .clear, Design.accentSecondary.opacity(0.03)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 32) {
                        Spacer().frame(height: 40)

                        // Logo
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Design.accent.opacity(0.06))
                                    .frame(width: 100, height: 100)
                                Text("🎯")
                                    .font(.system(size: 48))
                            }
                            .scaleEffect(appeared ? 1 : 0.6)
                            .opacity(appeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.05), value: appeared)

                            VStack(spacing: 6) {
                                (Text("100")
                                    .font(.system(size: 28, weight: .black, design: .rounded))
                                    .foregroundStyle(Design.gradientPrimary)
                                + Text("Challenge")
                                    .font(.system(size: 28, weight: .light, design: .rounded)))

                                Text(isLogin ? "Welcome back" : "Join the challenge")
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        // Form
                        VStack(spacing: 14) {
                            if !isLogin {
                                fieldRow(icon: "person.fill", placeholder: "Username", text: $username)
                                    .textContentType(.username)
                                    .autocorrectionDisabled()
                                    .textInputAutocapitalization(.never)
                                    .transition(.move(edge: .top).combined(with: .opacity))
                            }

                            fieldRow(icon: "envelope.fill", placeholder: "Email", text: $email)
                                .textContentType(.emailAddress)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)

                            fieldRow(icon: "lock.fill", placeholder: "Password", text: $password, isSecure: true)
                                .textContentType(isLogin ? .password : .newPassword)
                        }
                        .padding(.horizontal, 28)

                        if let error = authManager.errorMessage {
                            HStack(spacing: 8) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.system(size: 12))
                                Text(error)
                                    .font(.system(size: 13, weight: .medium, design: .rounded))
                            }
                            .foregroundStyle(Design.destructive)
                            .padding(.horizontal)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        // Actions
                        VStack(spacing: 16) {
                            Button {
                                Task {
                                    if isLogin {
                                        await authManager.login(email: email, password: password)
                                    } else {
                                        await authManager.register(email: email, username: username, password: password)
                                    }
                                    if authManager.isLoggedIn { dismiss() }
                                }
                            } label: {
                                Group {
                                    if authManager.isLoading {
                                        ProgressView()
                                            .tint(.white)
                                    } else {
                                        Text(isLogin ? "Sign In" : "Create Account")
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Design.gradientPrimary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .foregroundStyle(.white)
                                .shadow(color: Design.accent.opacity(0.3), radius: 12, y: 6)
                            }
                            .disabled(authManager.isLoading || email.isEmpty || password.isEmpty || (!isLogin && username.isEmpty))
                            .opacity(email.isEmpty || password.isEmpty || (!isLogin && username.isEmpty) ? 0.6 : 1)

                            Button {
                                withAnimation(.spring(response: 0.4)) { isLogin.toggle() }
                            } label: {
                                Text(isLogin ? "Don't have an account? **Sign Up**" : "Already have an account? **Sign In**")
                                    .font(.system(size: 14, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal, 28)

                        Spacer()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.secondary)
                            .frame(width: 28, height: 28)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                }
            }
            .onAppear {
                withAnimation { appeared = true }
            }
        }
    }

    private func fieldRow(icon: String, placeholder: String, text: Binding<String>, isSecure: Bool = false) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.tertiary)
                .frame(width: 20)

            if isSecure {
                SecureField(placeholder, text: text)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
            } else {
                TextField(placeholder, text: text)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .glassCard(cornerRadius: 14)
    }
}

#Preview { AuthView() }
