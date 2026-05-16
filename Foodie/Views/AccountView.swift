import SwiftUI

struct AccountView: View {
    @EnvironmentObject private var auth: AuthStore
    @EnvironmentObject private var saved: SavedStore
    @Environment(\.dismiss) private var dismiss

    @State private var showAuth = false

    var body: some View {
        NavigationStack {
            Group {
                if let user = auth.currentUser {
                    signedInView(for: user)
                } else {
                    signedOutView
                }
            }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.primary)
                }
            }
            .sheet(isPresented: $showAuth) {
                AuthView()
                    .environmentObject(auth)
            }
        }
    }

    // MARK: Variants

    @ViewBuilder
    private func signedInView(for user: User) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                profileHeader(user: user)

                NavigationLink {
                    SavedPlacesView()
                        .environmentObject(saved)
                } label: {
                    statRow(
                        title: "Saved restaurants",
                        value: "\(saved.savedIDs.count)",
                        chevron: true
                    )
                }
                .buttonStyle(.plain)

                statRow(title: "Email", value: user.email, chevron: false)
                statRow(
                    title: "Member since",
                    value: user.createdAt.formatted(date: .abbreviated, time: .omitted),
                    chevron: false
                )

                if !auth.isOnline {
                    offlineBanner
                }

                Button(role: .destructive) {
                    auth.logout()
                } label: {
                    Text("Sign out")
                        .font(.system(size: 15, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground),
                                    in: RoundedRectangle(cornerRadius: 12))
                }
                .padding(.top, 12)

                Spacer(minLength: 16)
            }
            .padding(20)
        }
    }

    private var signedOutView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "person.crop.circle.dashed")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("Sign in to save spots")
                .font(.system(size: 22, weight: .bold))
            Text("Your saves sync between iOS and the web.")
                .font(.system(size: 14))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Button {
                showAuth = true
            } label: {
                Text("Sign in or create account")
                    .font(.system(size: 16, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.black, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 20)
            Spacer()
        }
        .padding(.bottom, 40)
    }

    // MARK: Bits

    private func profileHeader(user: User) -> some View {
        HStack(alignment: .center, spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.black)
                Text(initials(for: user.displayName))
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 56, height: 56)

            VStack(alignment: .leading, spacing: 2) {
                Text(user.displayName)
                    .font(.system(size: 18, weight: .bold))
                Text(user.email)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(.bottom, 4)
    }

    private func statRow(title: String, value: String, chevron: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .heavy))
                    .tracking(1.0)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.system(size: 17, weight: .semibold))
            }
            Spacer()
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var offlineBanner: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Offline mode")
                .font(.system(size: 11, weight: .heavy))
                .tracking(1.0)
                .foregroundStyle(.secondary)
            Text("Your saves live on this device. Connect a backend to sync them with the web app.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12))
    }

    private func initials(for name: String) -> String {
        let parts = name.split(separator: " ").prefix(2)
        return parts.compactMap { $0.first }.map(String.init).joined().uppercased()
    }
}
