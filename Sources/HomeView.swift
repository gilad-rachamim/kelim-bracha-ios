import SwiftUI

enum Route: Hashable {
    case food(String)
    case category(String)
    case bentch
    case meein(String)
    case nefashot
    case rules
}

struct HomeView: View {
    @AppStorage("nusach") private var nusach = "edot"
    @AppStorage("seenGuide") private var seenGuide = false
    @AppStorage("favorites") private var favorites = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var query = ""
    @State private var path: [Route] = []
    @State private var showGuide = false
    @FocusState private var searching: Bool

    private let data = BrachaData.shared

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    searchField
                    if Search.normalize(query).isEmpty { board } else { results }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(Theme.page)
            .navigationTitle("מה מברכים")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showGuide = true } label: { Image(systemName: "questionmark.circle") }
                        .accessibilityLabel("הדרכה")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("נוסח", selection: $nusach) {
                            ForEach(nusachOrder, id: \.self) { Text(data.nusach[$0]!.name).tag($0) }
                        }
                    } label: {
                        Text(verbatim: data.nusach[nusach]?.name ?? "נוסח").font(.subheadline.bold())
                    }
                    .accessibilityIdentifier("nusachMenu")
                }
            }
            .navigationDestination(for: Route.self) { destination($0) }
            .onChange(of: path) { searching = false }
        }
        .onAppear { if !seenGuide { showGuide = true } }
        .sheet(isPresented: $showGuide, onDismiss: { seenGuide = true }) {
            GuideView().environment(\.layoutDirection, .rightToLeft)
        }
    }

    @ViewBuilder
    private func destination(_ route: Route) -> some View {
        switch route {
        case .food(let id):
            if let food = data.food(id) { FoodView(food: food) }
        case .category(let id): CategoryView(cat: id)
        case .bentch: BentchView()
        case .meein(let kind): MeeinView(kind: kind)
        case .nefashot: NefashotView()
        case .rules: RulesView()
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Theme.cobalt).accessibilityHidden(true)
            TextField("מה אוכלים?", text: $query)
                .font(.title3)
                .focused($searching)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .accessibilityIdentifier("search")
            if !query.isEmpty {
                Button { query = "" } label: { Image(systemName: "xmark.circle.fill").frame(minWidth: 44, minHeight: 44) }
                    .accessibilityLabel("ניקוי החיפוש")
            }
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 54)
        .background(Theme.tile, in: Capsule())
        .overlay(Capsule().stroke(Theme.cobalt, lineWidth: 2))
    }

    @ViewBuilder
    private var results: some View {
        let hits = Search.find(query, in: data.foods)
        if hits.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("לא נמצא ברשימה").font(.title2.bold()).accessibilityIdentifier("noResult")
                Text("את המאכל הזה לא אימתנו, ולכן לא ננחש. אלה כללי היסוד, ובספק שאלו רב.")
                RulesList()
            }
            .card()
        } else {
            VStack(spacing: 10) {
                ForEach(hits.prefix(40)) { FoodRow(food: $0) }
            }
        }
    }

    private var favoriteFoods: [Food] {
        favorites.split(separator: "|").compactMap { data.food(String($0)) }
    }

    @ViewBuilder
    private var board: some View {
        if !favoriteFoods.isEmpty {
            Text("המועדפים שלי").font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(favoriteFoods) { food in
                        NavigationLink(value: Route.food(food.id)) {
                            VStack(spacing: 2) {
                                Text(verbatim: food.name).font(.subheadline.bold()).lineLimit(2)
                                Text(verbatim: Bracha.title(food.code)).font(.caption)
                            }
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(Theme.cobalt)
                            .padding(10)
                            .frame(width: typeSize.isAccessibilitySize ? 150 : 104,
                                   height: typeSize.isAccessibilitySize ? 150 : 104)
                            .background(Theme.tile, in: Circle())
                            .overlay(Circle().stroke(Theme.cobalt, lineWidth: 4))
                            .padding(3)
                        }
                    }
                }
            }
        }
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: typeSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(data.cats, id: \.self) { cat in
                NavigationLink(value: Route.category(cat[0])) {
                    VStack(spacing: 8) {
                        Image(systemName: cat[2]).font(.largeTitle).accessibilityHidden(true)
                        Text(verbatim: cat[1]).font(.headline).multilineTextAlignment(.center)
                    }
                    .foregroundStyle(Theme.cobalt)
                    .frame(maxWidth: .infinity, minHeight: 104)
                    .padding(8)
                    .background(Theme.tile, in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(Theme.cobalt, lineWidth: 2))
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.lemon, lineWidth: 2).padding(6))
                }
            }
        }
        VStack(spacing: 10) {
            NavigationLink("ברכת המזון", value: Route.bentch)
            NavigationLink("ברכה מעין שלוש", value: Route.meein("michya"))
            NavigationLink("בורא נפשות", value: Route.nefashot)
            NavigationLink("כללי הברכות", value: Route.rules)
        }
        .buttonStyle(BigButton())
        Text("מיזם הכלים של גילעד רחמים. בחינם, בלי הגבלה, בלי הרשמה, בלי פרסומות.")
            .font(.footnote)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
    }
}

struct FoodRow: View {
    let food: Food

    var body: some View {
        NavigationLink(value: Route.food(food.id)) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    Text(verbatim: food.name).font(.title3).lineLimit(1)
                    Spacer()
                    badge
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(verbatim: food.name).font(.title3)
                    badge
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(.primary)
            .card()
        }
        .accessibilityIdentifier("food-" + food.id)
    }

    private var badge: some View {
        Text(verbatim: Bracha.title(food.code))
            .font(.subheadline.bold())
            .foregroundStyle(Theme.onLemon)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Theme.lemon, in: Capsule())
    }
}

struct CategoryView: View {
    let cat: String
    private let data = BrachaData.shared

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(data.foods.filter { $0.cat == cat }.sorted { $0.name < $1.name }) { FoodRow(food: $0) }
            }
            .padding(16)
        }
        .background(Theme.page)
        .navigationTitle(data.cats.first { $0[0] == cat }?[1] ?? "")
        .navigationBarTitleDisplayMode(.inline)
    }
}
