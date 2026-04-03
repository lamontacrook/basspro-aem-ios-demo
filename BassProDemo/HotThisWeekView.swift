import SwiftUI

// MARK: - ViewModel

@MainActor
class HotThisWeekViewModel: ObservableObject {
    @Published var products: [OutfitterProduct] = []
    @Published var isLoading = false
    @Published var error: String? = nil

    private let endpoint = "https://mhast-html-to-json.adobeaem.workers.dev/adobedevxsc/basspro/fragments/hot-this-week/?head=false"
    private let baseURL  = "https://main--basspro--adobedevxsc.aem.page/fragments/hot-this-week"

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
            products = parseProducts(from: data)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func parseProducts(from data: Data) -> [OutfitterProduct] {
        guard
            let root         = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let content      = root["content"] as? [[String: Any]],
            let firstItem    = content.first,
            let section      = firstItem["section"] as? [[Any]],
            section.count    >= 2,
            let blockRow     = section[1] as? [[String: Any]],
            let block        = blockRow.first,
            let blockContent = block["content"] as? [[Any]]
        else { return [] }

        return blockContent.compactMap { productAny -> OutfitterProduct? in
            guard
                let columns   = productAny as? [[Any]],
                columns.count >= 2,
                let imageCol  = columns[0] as? [[String: Any]],
                let textCol   = columns[1] as? [[String: Any]],
                let imageCell = imageCol.first,
                let src       = imageCell["src"] as? String
            else { return nil }

            let alt   = imageCell["alt"] as? String ?? ""
            let texts = textCol.compactMap { $0["text"] as? String }
            let fqdSrc = src.hasPrefix("http") ? src : "\(baseURL)\(src)"

            return OutfitterProduct(
                imageURL:      fqdSrc,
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

struct HotThisWeekView: View {
    @StateObject private var viewModel = HotThisWeekViewModel()
    @State private var selectedIndex = 0

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Section banner
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                    Text("HOT THIS WEEK")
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
                .background(Color.bpOrange)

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
                                    Text("Loading live content…")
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
                        .fill(i == selectedIndex ? Color.bpOrange : Color.bpOrange.opacity(0.25))
                        .frame(width: i == selectedIndex ? 10 : 7,
                               height: i == selectedIndex ? 10 : 7)
                        .animation(.spring(response: 0.3), value: selectedIndex)
                }
            }
            .padding(.vertical, 16)
        }
    }
}

#Preview {
    HotThisWeekView()
}
