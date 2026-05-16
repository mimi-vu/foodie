import SwiftUI

struct AuthView: View {
    enum Mode { case login, signup }

    @EnvironmentObject private var auth: AuthStore
    @Environment(\.dismiss) private var dismiss

    @State private var mode: Mode = .login
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    init(initialMode: Mode = .login) {
        _mode = State(initialValue: initialMode)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemBackground).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        header
                        modeToggle
                        form
                        if let err = auth.lastError {
                            Text(err)
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color(.systemRed))
                                .padding(.horizontal, 4)
                                .transition(.opacity)
                        }
                        ctaButton
                        if !auth.isOnline {
                            offlineNotice
                        }
                        Spacer(minLength: 12)
                    }
                    .padding(20)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(.primary)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: auth.currentUser) { _, user in
                if user != nil { dismiss() }
            }
        }
    }

    // MARK: Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Foodie.")
                .font(.system(size: 22, weight: .bold))
            Text(mode == .login ? "Welcome back." : "Create your account.")
                .font(.system(size: 32, weight: .bold))
                .padding(.top, 12)
            Text(mode == .login
                 ? "Sign in to access your saved restaurants."
                 : "Save the spots you love. Sync between iOS and the web.")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
        }
    }

    private var modeToggle: some View {
        Picker("", selection: $mode) {
            Text("Sign in").tag(Mode.login)
            Text("Sign up").tag(Mode.signup)
        }
        .pickerStyle(.segmented)
    }

    private var form: some View {
        VStack(spacing: 14) {
            if mode == .signup {
                FormField(label: "Name", text: $name, contentType: .name)
            }
            FormField(label: "Email", text: $email, contentType: .emailAddress, keyboard: .emailAddress)
                .textInputAutocapitalization(.never)
            FormField(
                label: "Password",
                text: $password,
                isSecure: true,
                contentType: mode == .login ? .password : .newPassword,
                hint: mode == .signup ? "At least 8 characters." : nil
            )
        }
    }

    private var ctaButton: some View {
        Button {
            Task { await submit() }
        } label: {
            HStack {
                if auth.isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(mode == .login ? "Sign in" : "Create account")
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.black, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .foregroundStyle(.white)
        }
        .disabled(auth.isLoading || !canSubmit)
        .opacity(canSubmit ? 1 : 0.5)
    }

    private var offlineNotice: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Offline demo mode")
                .font(.system(size: 11, weight: .heavy))
                .tracking(1.0)
                .foregroundStyle(.secondary)
            Text("No backend URL configured. Your saves will live on this device until you wire up the Foodie API.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: Logic

    private var canSubmit: Bool {
        if mode == .signup, name.trimmingCharacters(in: .whitespaces).isEmpty { return false }
        guard !email.trimmingCharacters(in: .whitespaces).isEmpty else { return false }
        return password.count >= (mode == .signup ? 8 : 1)
    }

    private func submit() async {
        switch mode {
        case .login:
            await auth.login(email: email, password: password)
        case .signup:
            await auth.signup(email: email, password: password, displayName: name)
        }
    }
}

private struct FormField: View {
    let label: String
    @Binding var text: String
    var isSecure: Bool = false
    var contentType: UITextContentType?
    var keyboard: UIKeyboardType = .default
    var hint: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .tracking(0.6)
            Group {
                if isSecure {
                    SecureField("", text: $text)
                } else {
                    TextField("", text: $text)
                }
            }
            .textContentType(contentType)
            .keyboardType(keyboard)
            .padding(.horizontal, 14)
            .padding(.vertical, 14)
            .background(Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.black.opacity(0.06))
            )
            if let hint {
                Text(hint)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
