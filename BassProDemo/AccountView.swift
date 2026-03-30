import SwiftUI

struct AccountView: View {
    var body: some View {
        NavigationView {
            List {
                // Profile header
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.bpGreen, Color(hex: "2D7A3A")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .overlay(
                                Image(systemName: "person.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Sign In or Create Account")
                                .font(.system(size: 16, weight: .bold))
                            Text("Access orders, club points & more")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 8)
                }

                // Bass Pro Club
                Section {
                    HStack(spacing: 14) {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.bpOrange)
                            .frame(width: 44, height: 44)
                            .overlay(
                                Image(systemName: "star.fill")
                                    .foregroundColor(.white)
                            )
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Bass Pro Club")
                                .font(.system(size: 15, weight: .semibold))
                            Text("Earn points on every purchase")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        Text("JOIN FREE")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.bpOrange)
                            .cornerRadius(4)
                    }
                    .padding(.vertical, 4)
                }

                Section("MY ACCOUNT") {
                    AccountRowView(icon: "heart.fill",       label: "Saved Items",         accent: "E8721C")
                    AccountRowView(icon: "clock.fill",       label: "Order History",       accent: "1A5726")
                    AccountRowView(icon: "creditcard.fill",  label: "Bass Pro Club Card",  accent: "1A5726")
                    AccountRowView(icon: "bell.fill",        label: "Notifications",       accent: "1A5726")
                }

                Section("EXPLORE") {
                    AccountRowView(icon: "mappin.circle.fill", label: "Store Finder",     accent: "1A5726")
                    AccountRowView(icon: "calendar",           label: "Events & Classes", accent: "E8721C")
                    AccountRowView(icon: "fish.fill",          label: "Fishing Reports",  accent: "1A5726")
                }

                Section("SUPPORT") {
                    AccountRowView(icon: "questionmark.circle.fill", label: "Help Center",   accent: "1A5726")
                    AccountRowView(icon: "phone.fill",               label: "Contact Us",    accent: "1A5726")
                    AccountRowView(icon: "gear",                     label: "Settings",      accent: "1A5726")
                }
            }
            .listStyle(.insetGrouped)
            .background(Color.bpCream)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("BASS PRO SHOPS")
                        .font(.system(size: 17, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1.5)
                }
            }
        }
    }
}

struct AccountRowView: View {
    let icon: String
    let label: String
    let accent: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(Color(hex: accent))
                .frame(width: 26)
            Text(label)
                .font(.system(size: 15))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    AccountView()
}
