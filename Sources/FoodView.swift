import SwiftUI
import UIKit

struct FoodView: View {
    let food: Food
    @AppStorage("favorites") private var favorites = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var landed = false

    private let data = BrachaData.shared
    private var favoriteList: [String] { favorites.split(separator: "|").map(String.init) }
    private var isFavorite: Bool { favoriteList.contains(food.id) }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                plate
                Text(verbatim: data.first[food.code] ?? "")
                    .font(.system(.title2, design: .serif))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .card()
                    .accessibilityIdentifier("blessing")
                if food.code == "L" {
                    Text("לפני הלחם נוטלים ידיים.").font(.subheadline)
                }
                if let alt = food.alt {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("יש מחלוקת", systemImage: "arrow.triangle.branch").font(.headline)
                        Text(verbatim: "דעה אחת: \(Bracha.full(food.code))")
                        Text(verbatim: "דעה אחרת: \(Bracha.full(alt))")
                        Text(verbatim: food.altNote ?? "")
                    }
                    .card(Theme.lemon.opacity(0.22))
                    .accessibilityIdentifier("disputed")
                }
                napkin
                if !food.note.isEmpty { Text(verbatim: food.note).card() }
                Text(verbatim: "מקור: " + food.source)
                    .font(.footnote)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(16)
        }
        .background(Theme.page)
        .navigationTitle(food.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: toggleFavorite) { Image(systemName: isFavorite ? "star.fill" : "star") }
                    .accessibilityLabel(isFavorite ? "הסרה מהמועדפים" : "הוספה למועדפים")
                    .accessibilityIdentifier("favorite")
            }
        }
        .onAppear(perform: land)
    }

    private var plate: some View {
        ZStack {
            Circle().fill(Theme.tile).shadow(color: .black.opacity(0.18), radius: 10, y: 6)
            Circle().stroke(Theme.cobalt, lineWidth: 18).padding(9)
            Circle().stroke(Theme.tile, style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [0.1, 22])).padding(9)
            Circle().stroke(Theme.cobalt, lineWidth: 2).padding(26)
            VStack(spacing: 6) {
                Text(verbatim: food.name).font(.headline).lineLimit(2)
                Text(verbatim: Bracha.title(food.code))
                    .font(.system(size: 44, weight: .bold, design: .serif))
                    .lineLimit(1)
                    .foregroundStyle(Theme.cobalt)
            }
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.4)
            .padding(44)
        }
        .frame(width: 264, height: 264)
        .rotationEffect(.degrees(landed || reduceMotion ? 0 : -200))
        .scaleEffect(landed || reduceMotion ? 1 : 0.55)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("plate")
    }

    private var napkin: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("אחרי האכילה").font(.subheadline)
            Text(verbatim: Bracha.afterTitle(food.after)).font(.title2.bold()).foregroundStyle(Theme.cobalt)
                .accessibilityIdentifier("after")
            NavigationLink("לנוסח המלא", value: route)
                .buttonStyle(BigButton())
                .accessibilityIdentifier("fullText")
        }
        .card(Theme.napkin)
    }

    private var route: Route {
        switch food.after {
        case "bentch": return .bentch
        case "nefashot": return .nefashot
        default: return .meein(food.after)
        }
    }

    private func land() {
        guard !landed else { return }
        withAnimation(.spring(response: 0.6, dampingFraction: 0.68)) { landed = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    private func toggleFavorite() {
        var list = favoriteList
        if let i = list.firstIndex(of: food.id) { list.remove(at: i) } else { list.insert(food.id, at: 0) }
        favorites = list.joined(separator: "|")
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
