import SwiftUI

private let categories: [(String, String)] = [
    ("Fishing",   "fish.fill"),
    ("Hunting",   "scope"),
    ("Camping",   "tent.fill"),
    ("Boating",   "ferry.fill"),
    ("Apparel",   "tshirt.fill"),
    ("Outdoor",   "sun.max.fill"),
]

struct HomeView: View {
    var body: some View {
        NavigationView {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    HeroBannerView()
                    CategoryGridView()
                        .padding(.top, 24)
                    PromoBannerView()
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                }
            }
            .background(Color.bpCream)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {}) {
                        Image(systemName: "line.3.horizontal")
                            .foregroundColor(.white)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("BASS PRO SHOPS")
                        .font(.system(size: 17, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1.5)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: {}) {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.white)
                        }
                        Button(action: {}) {
                            Image(systemName: "cart")
                                .foregroundColor(.white)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Hero Banner

struct HeroBannerView: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background gradient
            LinearGradient(
                colors: [Color(hex: "0D3B1A"), Color(hex: "1A5726"), Color(hex: "2D7A3A")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(maxWidth: .infinity)
            .frame(height: 240)

            // Decorative camo-like circles
            ForEach(0..<6, id: \.self) { i in
                Circle()
                    .fill(Color.white.opacity(0.03))
                    .frame(width: CGFloat(40 + i * 20))
                    .offset(x: CGFloat(i * 55 - 30), y: CGFloat(i % 2 == 0 ? -20 : 10))
            }

            // Content
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .font(.caption)
                        .foregroundColor(Color.bpOrange)
                    Text("SPRING SALE NOW ON")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.bpOrange)
                        .kerning(1.5)
                }

                Text("Gear Up for the\nGreat Outdoors")
                    .font(.system(size: 30, weight: .black))
                    .foregroundColor(.white)
                    .lineSpacing(4)

                Button(action: {}) {
                    Text("SHOP THE SALE")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 22)
                        .padding(.vertical, 11)
                        .background(Color.bpOrange)
                        .cornerRadius(5)
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .clipped()
    }
}

// MARK: - Category Grid

struct CategoryGridView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("SHOP BY CATEGORY")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color.bpGreen)
                .kerning(1.5)
                .padding(.horizontal, 16)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(categories, id: \.0) { name, icon in
                    CategoryCardView(name: name, icon: icon)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

struct CategoryCardView: View {
    let name: String
    let icon: String

    var body: some View {
        VStack(spacing: 10) {
            Circle()
                .fill(Color.bpGreen.opacity(0.10))
                .frame(width: 58, height: 58)
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(Color.bpGreen)
                )

            Text(name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Color.bpDark)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.07), radius: 5, x: 0, y: 2)
    }
}

// MARK: - Promo Banner

struct PromoBannerView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "C75E0E"), Color.bpOrange],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(maxWidth: .infinity)
            .frame(height: 110)

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("BASS PRO CLUB")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1)
                    Text("Members get exclusive deals,\nearly access & free shipping.")
                        .font(.system(size: 11))
                        .foregroundColor(.white.opacity(0.9))
                        .lineSpacing(3)
                }
                Spacer()
                Button(action: {}) {
                    Text("JOIN FREE")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.bpOrange)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 9)
                        .background(Color.white)
                        .cornerRadius(5)
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    HomeView()
}
