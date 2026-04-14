import Alamofire
import SwiftUI


// ---------- CryptoModel ---------- //
nonisolated
struct CryptoModel: Decodable, Identifiable {
    let id: String
    let symbol: String
    let name: String
    let image: String
    let currentPrice: Double
    let marketCap: Double
    let marketCapRank: Int?
    let high24h: Double?
    let low24h: Double?
    let priceChange24h: Double?
    let priceChangePercentage24h: Double?
    let circulatingSupply: Double?
    let totalSupply: Double?
    let maxSupply: Double?
    let ath: Double?
    let athDate: String?
    let atl: Double?
    let atlDate: String?
    let lastUpdated: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case symbol
        case name
        case image
        case currentPrice = "current_price"
        case marketCap = "market_cap"
        case marketCapRank = "market_cap_rank"
        case high24h = "high_24h"
        case low24h = "low_24h"
        case priceChange24h = "price_change_24h"
        case priceChangePercentage24h = "price_change_percentage_24h"
        case circulatingSupply = "circulating_supply"
        case totalSupply = "total_supply"
        case maxSupply = "max_supply"
        case ath
        case athDate = "ath_date"
        case atl
        case atlDate = "atl_date"
        case lastUpdated = "last_updated"
    }
}

let apiKey: String = "CG-pWNrG8WqCE8VW7EvfDLdKnRj"



// ---------- API Calling Function ---------- //
func fetchCryptoData() async throws -> [CryptoModel] {
    let url: String = "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd"
    
    let parameters: Parameters = [
        "vs_currency" : "usd"
    ]
    
    let headers: HTTPHeaders = [
        "x-cg-demo-api-key": apiKey
    ]
    
    return try await AF.request(url, parameters: parameters, headers: headers)
        .validate()
        .serializingDecodable([CryptoModel].self)
        .value
    
}


// ---------- Main View ---------- //
struct CryptoApp: View {
    @State var cryptoData: [CryptoModel] = []
    
    var body: some View {
        NavigationStack {
            List(cryptoData, id: \.id) { crypto in
                NavigationLink {
                    CryptoDetailView(crypto: crypto)
                } label: {
                    HStack(spacing: 12) {
                        AsyncImage(url: URL(string: crypto.image)) { image in
                            image
                                .resizable()
                                .scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(width: 36, height: 36)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(crypto.name)
                                .font(.headline)
                            
                            Text(crypto.symbol.uppercased())
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                        Text("$\(crypto.currentPrice, specifier: "%.2f")")
                            .font(.subheadline)
                    }
                }
                .listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .navigationTitle("Crypto App")
            .navigationSubtitle("Stay Updated")
            .toolbarTitleDisplayMode(.inlineLarge)
        }
        .task {
            do {
                cryptoData = try await fetchCryptoData()
            } catch {
                debugPrint("Error fetching data: \(error.localizedDescription)")
            }
        }
    }
}


#Preview {
    CryptoApp()
}


// ---------- DetailView ---------- //
struct CryptoDetailView: View {
    let crypto: CryptoModel
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                AsyncImage(url: URL(string: crypto.image)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    ProgressView()
                }
                .frame(width: 80, height: 80)
                
                VStack(spacing: 6) {
                    Text(crypto.name)
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(crypto.symbol.uppercased())
                        .font(.headline)
                        .foregroundColor(.gray)
                    
                    Text("$\(crypto.currentPrice, specifier: "%.2f")")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                VStack(spacing: 12) {
                    detailRow(title: "Market Cap", value: formatNumber(crypto.marketCap))
                    detailRow(title: "Market Rank", value: crypto.marketCapRank.map(String.init) ?? "N/A")
                    detailRow(title: "24h High", value: formatOptionalPrice(crypto.high24h))
                    detailRow(title: "24h Low", value: formatOptionalPrice(crypto.low24h))
                    detailRow(title: "24h Change", value: formatOptionalPrice(crypto.priceChange24h))
                    detailRow(title: "24h Change %", value: formatOptionalPercent(crypto.priceChangePercentage24h))
                    detailRow(title: "Circulating Supply", value: formatOptionalNumber(crypto.circulatingSupply))
                    detailRow(title: "Total Supply", value: formatOptionalNumber(crypto.totalSupply))
                    detailRow(title: "Max Supply", value: formatOptionalNumber(crypto.maxSupply))
                    detailRow(title: "All-Time High", value: formatOptionalPrice(crypto.ath))
                    detailRow(title: "ATH Date", value: formatDate(crypto.athDate))
                    detailRow(title: "All-Time Low", value: formatOptionalPrice(crypto.atl))
                    detailRow(title: "ATL Date", value: formatDate(crypto.atlDate))
                    detailRow(title: "Last Updated", value: formatDate(crypto.lastUpdated))
                }
                .padding()
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding()
        }
        .navigationTitle(crypto.name)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
    
    private func formatNumber(_ value: Double) -> String {
        value.formatted(.number.grouping(.automatic))
    }
    
    private func formatOptionalNumber(_ value: Double?) -> String {
        guard let value else { return "N/A" }
        return value.formatted(.number.grouping(.automatic))
    }
    
    private func formatOptionalPrice(_ value: Double?) -> String {
        guard let value else { return "N/A" }
        return "$" + value.formatted(.number.precision(.fractionLength(2)))
    }
    
    private func formatOptionalPercent(_ value: Double?) -> String {
        guard let value else { return "N/A" }
        return value.formatted(.number.precision(.fractionLength(2))) + "%"
    }
    
    private func formatDate(_ value: String?) -> String {
        guard let value else { return "N/A" }
        
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = isoFormatter.date(from: value) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
        
        return "N/A"
    }
}
