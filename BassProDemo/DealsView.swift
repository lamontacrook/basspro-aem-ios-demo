import SwiftUI

private let deals: [(String, String, String, String)] = [
    ("Up to 40% Off", "Fishing Rods & Reels",       "fish.fill",         "1A5726"),
    ("Save $50",      "Hunting Blinds & Stands",     "scope",             "E8721C"),
    ("Buy 2, Get 1",  "Camping Supplies",            "tent.fill",         "1A5726"),
    ("20% Off",       "All Life Vests & Watercraft", "ferry.fill",        "E8721C"),
    ("Clearance",     "Winter Apparel",              "thermometer.low",   "1A5726"),
]

struct DealsView: View {
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Banner
                    ZStack {
                        Color.bpGreen
                            .frame(maxWidth: .infinity)
                            .frame(height: 80)
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("THIS WEEK'S BEST DEALS")
                                    .font(.system(size: 14, weight: .black))
                                    .foregroundColor(.white)
                                    .kerning(1)
                                Text("New deals added every Monday")
                                    .font(.system(size: 11))
                                    .foregroundColor(.white.opacity(0.8))
                            }
                            Spacer()
                            Image(systemName: "tag.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(.horizontal, 20)
                    }

                    // Deal cards
                    VStack(spacing: 12) {
                        ForEach(deals, id: \.1) { deal in
                            DealCardView(
                                badge: deal.0,
                                title: deal.1,
                                icon: deal.2,
                                color: deal.3
                            )
                        }
                    }
                    .padding(16)
                }
            }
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

struct DealCardView: View {
    let badge: String
    let title: String
    let icon: String
    let color: String

    var body: some View {
        HStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: color).opacity(0.12))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(Color(hex: color))
                )

            VStack(alignment: .leading, spacing: 5) {
                Text(badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color(hex: color))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color(hex: color).opacity(0.12))
                    .cornerRadius(4)
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color.bpDark)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    DealsView()
}
