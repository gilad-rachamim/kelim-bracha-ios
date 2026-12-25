import SwiftUI

private struct Page<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 14) { content }
                .padding(18)
        }
        .background(Theme.page)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct Credit: View {
    let text: String
    var body: some View {
        Text(verbatim: "נוסח: " + text).font(.footnote).padding(.top, 8)
    }
}

struct BentchView: View {
    @AppStorage("nusach") private var nusach = "edot"

    var body: some View {
        let n = BrachaData.shared.nusach[nusach]!
        Page(title: "ברכת המזון") {
            Text(verbatim: "נוסח " + n.name).font(.headline)
            ForEach(Array(n.bentch.enumerated()), id: \.offset) { _, runs in
                paragraph(runs)
            }
            Credit(text: n.credit)
        }
    }

    private func paragraph(_ runs: [Run]) -> Text {
        runs.reduce(Text(verbatim: "")) { text, run in
            text + (run.s
                ? Text(verbatim: run.t).font(.subheadline).foregroundColor(Theme.cobalt)
                : Text(verbatim: run.t).font(.system(.title3, design: .serif)))
        }
    }
}

struct MeeinView: View {
    let kind: String
    @AppStorage("nusach") private var nusach = "edot"
    @State private var mez: Bool
    @State private var gefen: Bool
    @State private var etz: Bool
    @State private var israel = false

    init(kind: String) {
        self.kind = kind
        _mez = State(initialValue: kind == "michya")
        _gefen = State(initialValue: kind == "gefen")
        _etz = State(initialValue: kind == "etz")
    }

    var body: some View {
        let n = BrachaData.shared.nusach[nusach]!
        let text = Meal.meein(n.meein, mez: mez, gefen: gefen, etz: etz, israel: israel)
        Page(title: "מעין שלוש") {
            VStack(alignment: .leading, spacing: 8) {
                Text("מה אכלתם?").font(.headline)
                Toggle("מזונות", isOn: $mez)
                Toggle("יין או מיץ ענבים", isOn: $gefen)
                Toggle("פירות משבעת המינים", isOn: $etz)
                Toggle("מתוצרת הארץ", isOn: $israel)
            }
            .card()
            if text.isEmpty {
                Text("בחרו לפחות סוג אחד.")
            } else {
                Text(verbatim: text)
                    .font(.system(.title3, design: .serif))
                    .accessibilityIdentifier("meeinText")
                Text("תוספות לשבת ולחגים מופיעות בתוך הנוסח: אומרים אותן רק ביומן.").font(.footnote)
            }
            Credit(text: n.credit)
        }
    }
}

struct NefashotView: View {
    @AppStorage("nusach") private var nusach = "edot"

    var body: some View {
        let n = BrachaData.shared.nusach[nusach]!
        Page(title: "בורא נפשות") {
            Text(verbatim: n.nefashot)
                .font(.system(.title2, design: .serif))
                .accessibilityIdentifier("nefashotText")
            Credit(text: n.credit)
        }
    }
}

struct RulesList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(BrachaData.shared.rules, id: \.self) { rule in
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: rule[0])
                    Text(verbatim: rule[1]).font(.footnote)
                }
            }
        }
    }
}

struct RulesView: View {
    var body: some View {
        Page(title: "כללי הברכות") {
            RulesList().card()
            Text("האפליקציה היא עזר בלבד ואינה פסק הלכה. מנהגים שונים, ובכל ספק שאלו רב.").font(.footnote)
        }
    }
}
