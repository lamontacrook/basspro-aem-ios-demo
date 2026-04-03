import SwiftUI

// MARK: - Model

struct OutfitterProduct: Identifiable {
    let id = UUID()
    let imageURL: String
    let imageAlt: String
    let name: String
    let currentPrice: String
    let originalPrice: String
    let savings: String
}

// MARK: - ViewModel

@MainActor
class OutfitterPicksViewModel: ObservableObject {
    @Published var products: [OutfitterProduct] = []
    @Published var isLoading = false
    @Published var error: String? = nil

    private let endpoint = "https://mhast-html-to-json.adobeaem.workers.dev/adobedevxsc/basspro/fragments/outfitter-picks/?head=false"

    func load(force: Bool = false) async {
        guard force || products.isEmpty else { return }
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            guard let url = URL(string: endpoint) else { return }
            var request = URLRequest(url: url)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            let (data, _) = try await URLSession.shared.data(for: request)
            products = Self.parseProducts(from: data)
        } catch {
            self.error = error.localizedDescription
        }
    }

    // MARK: JSON parsing
    // Shape: root["content"][0]["section"][1][0]["content"]
    // Each product: [ [imageCell], [textCell, textCell, ...] ]
    private static func parseProducts(from data: Data) -> [OutfitterProduct] {
        guard
            let root        = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content     = root["content"] as? [[String: Any]],
            let firstItem   = content.first,
            let section     = firstItem["section"] as? [[Any]],
            section.count   >= 2,
            let blockRow    = section[1] as? [[String: Any]],
            let block       = blockRow.first,
            let blockContent = block["content"] as? [[Any]]
        else { return [] }

        return blockContent.compactMap { productAny -> OutfitterProduct? in
            guard
                let columns     = productAny as? [[Any]],
                columns.count   >= 2,
                let imageCol    = columns[0] as? [[String: Any]],
                let textCol     = columns[1] as? [[String: Any]],
                let imageCell   = imageCol.first,
                let src         = imageCell["src"] as? String
            else { return nil }

            let alt   = imageCell["alt"] as? String ?? ""
            let texts = textCol.compactMap { $0["text"] as? String }

            return OutfitterProduct(
                imageURL:      src.hasPrefix("http") ? src : "https://main--basspro--adobedevxsc.aem.page/fragments/outfitter\(src)",
                imageAlt:      alt,
                name:          texts.indices.contains(0) ? texts[0] : "",
                currentPrice:  texts.indices.contains(1) ? texts[1] : "",
                originalPrice: texts.indices.contains(2) ? texts[2] : "",
                savings:       texts.indices.contains(3) ? texts[3] : ""
            )
        }
    }
}

// MARK: - View

struct OutfitterPicksView: View {
    @StateObject private var viewModel = OutfitterPicksViewModel()
    @State private var selectedIndex = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Section banner
                HStack(spacing: 8) {
                    Image(systemName: "bag.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                    Text("OUTFITTER'S PICKS")
                        .font(.system(size: 13, weight: .black))
                        .foregroundColor(.white)
                        .kerning(1.5)
                    Spacer()
                    Text("Powered by AEM")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(.white.opacity(0.75))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.bpGreen)

                // Content area
                GeometryReader { geo in
                    ScrollView {
                        ZStack {
                            Color.bpCream

                            if viewModel.isLoading {
                                VStack(spacing: 16) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: Color.bpGreen))
                                        .scaleEffect(1.4)
                                    Text("Loading picks…")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            } else if let errorMsg = viewModel.error {
                                VStack(spacing: 12) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 36))
                                        .foregroundColor(Color.bpOrange)
                                    Text("Could not load content")
                                        .font(.headline)
                                    Text(errorMsg)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal, 32)
                                }
                            } else if !viewModel.products.isEmpty {
                                carouselView
                            }
                        }
                        .frame(width: geo.size.width, height: geo.size.height)
                    }
                    .refreshable {
                        await viewModel.load(force: true)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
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
                    Button(action: {}) {
                        Image(systemName: "cart")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .task { await viewModel.load() }
    }

    // MARK: Carousel

    private var carouselView: some View {
        VStack(spacing: 0) {
            TabView(selection: $selectedIndex) {
                ForEach(Array(viewModel.products.enumerated()), id: \.offset) { index, product in
                    ProductCarouselCard(product: product)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom page dots
            HStack(spacing: 8) {
                ForEach(0..<viewModel.products.count, id: \.self) { i in
                    Circle()
                        .fill(i == selectedIndex ? Color.bpGreen : Color.bpGreen.opacity(0.25))
                        .frame(width: i == selectedIndex ? 10 : 7,
                               height: i == selectedIndex ? 10 : 7)
                        .animation(.spring(response: 0.3), value: selectedIndex)
                }
            }
            .padding(.vertical, 16)
        }
    }
}

// MARK: - Product Card

struct ProductCarouselCard: View {
    let product: OutfitterProduct

    var body: some View {
        VStack(spacing: 0) {
            // Product image
            AsyncImage(url: URL(string: product.imageURL)) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                case .failure:
                    Rectangle()
                        .fill(Color.bpGreen.opacity(0.08))
                        .overlay(
                            Image(systemName: "photo")
                                .font(.system(size: 40))
                                .foregroundColor(Color.bpGreen.opacity(0.3))
                        )
                default:
                    Rectangle()
                        .fill(Color.gray.opacity(0.08))
                        .overlay(ProgressView())
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 260)
            .clipped()

            // Product info
            VStack(alignment: .leading, spacing: 12) {
                Text(product.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color.bpDark)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(alignment: .center, spacing: 10) {
                    Text(product.currentPrice)
                        .font(.system(size: 22, weight: .black))
                        .foregroundColor(Color.bpGreen)

                    Text(product.originalPrice)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .strikethrough(true, color: .secondary)

                    Spacer()

                    if !product.savings.isEmpty {
                        Text(product.savings)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.bpOrange)
                            .cornerRadius(4)
                    }
                }

                Button(action: {}) {
                    Text("SHOP NOW")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.bpGreen)
                        .cornerRadius(6)
                }
            }
            .padding(20)
            .background(Color.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 3)
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }
}

#Preview {
    OutfitterPicksView()
}
