import SwiftUI

struct FilmStockSelector: View {
    @Binding var selectedFilmStock: FilmStock
    let onSelectionChange: (FilmStock) -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text("Film Stock")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
                .textCase(.uppercase)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(FilmStock.allCases) { stock in
                        FilmStockButton(
                            filmStock: stock,
                            isSelected: selectedFilmStock == stock
                        ) {
                            selectedFilmStock = stock
                            onSelectionChange(stock)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
}

struct FilmStockButton: View {
    let filmStock: FilmStock
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(filmStock.rawValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isSelected ? .black : .white)

                Text(filmStock.description)
                    .font(.system(size: 10))
                    .foregroundColor(isSelected ? .black.opacity(0.7) : .white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minWidth: 120)
            .background(isSelected ? Color.white : Color.white.opacity(0.1))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.white : Color.white.opacity(0.3), lineWidth: 2)
            )
        }
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()

        FilmStockSelector(
            selectedFilmStock: .constant(.kodak500T),
            onSelectionChange: { _ in }
        )
    }
}
