import Foundation

struct Run: Decodable { let t: String; let s: Bool }

struct Meein: Decodable {
    let start: String
    let open: [String: String]
    let middle: String
    let close: [String: [String]]
    let chatima: String
}

struct Nusach: Decodable {
    let name: String
    let bentch: [[Run]]
    let meein: Meein
    let nefashot: String
    let credit: String
}

struct Food: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    let aliases: [String]
    let cat: String
    let code: String
    let after: String
    let source: String
    let note: String
    let alt: String?
    let altNote: String?
}

struct BrachaData: Decodable {
    let first: [String: String]
    let nusach: [String: Nusach]
    let cats: [[String]]
    let foods: [Food]
    let rules: [[String]]

    static let shared: BrachaData = {
        let url = Bundle.main.url(forResource: "data", withExtension: "json")!
        return try! JSONDecoder().decode(BrachaData.self, from: Data(contentsOf: url))
    }()

    func food(_ id: String) -> Food? { foods.first { $0.id == id } }
}

let nusachOrder = ["edot", "ashkenaz", "sefard"]

enum Bracha {
    static func title(_ code: String) -> String {
        switch code {
        case "L": return "הַמּוֹצִיא"
        case "M", "R": return "מְזוֹנוֹת"
        case "G": return "הַגָּפֶן"
        case "Z", "Z7": return "הָעֵץ"
        case "A": return "הָאֲדָמָה"
        default: return "שֶׁהַכֹּל"
        }
    }

    static func full(_ code: String) -> String {
        switch code {
        case "L": return "הַמּוֹצִיא לֶחֶם מִן הָאָרֶץ"
        case "M", "R": return "בּוֹרֵא מִינֵי מְזוֹנוֹת"
        case "G": return "בּוֹרֵא פְּרִי הַגָּפֶן"
        case "Z", "Z7": return "בּוֹרֵא פְּרִי הָעֵץ"
        case "A": return "בּוֹרֵא פְּרִי הָאֲדָמָה"
        default: return "שֶׁהַכֹּל נִהְיָה בִּדְבָרוֹ"
        }
    }

    static func afterTitle(_ after: String) -> String {
        switch after {
        case "bentch": return "ברכת המזון"
        case "michya": return "על המחיה"
        case "gefen": return "על הגפן"
        case "etz": return "על העץ"
        default: return "בורא נפשות"
        }
    }
}

enum Search {
    /// בלי ניקוד, גרשיים ואותיות סופיות; כתיב מלא וחסר של יו"ד ווי"ו
    static func normalize(_ text: String) -> String {
        let finals: [Character: Character] = ["ך": "כ", "ם": "מ", "ן": "נ", "ף": "פ", "ץ": "צ"]
        var out = ""
        for scalar in text.lowercased().unicodeScalars {
            if (0x0591...0x05C7).contains(scalar.value) && scalar.value != 0x05BE { continue }
            if "'\"׳״’‘”“`".unicodeScalars.contains(scalar) { continue }
            let c = Character(scalar)
            if c == "-" || c == "־" || c == "(" || c == ")" { out.append(" "); continue }
            out.append(finals[c] ?? c)
        }
        while out.contains("יי") { out = out.replacingOccurrences(of: "יי", with: "י") }
        while out.contains("וו") { out = out.replacingOccurrences(of: "וו", with: "ו") }
        return out.split(separator: " ").joined(separator: " ")
    }

    static func find(_ query: String, in foods: [Food]) -> [Food] {
        let q = normalize(query)
        if q.isEmpty { return [] }
        let words = q.split(separator: " ").map(String.init)
        var hits: [(Int, Int, Food)] = []
        for (index, food) in foods.enumerated() {
            let names = ([food.name] + food.aliases).map(normalize)
            var score: Int?
            if names.contains(q) { score = 0 }
            else if names.contains(where: { $0.hasPrefix(q) }) { score = 1 }
            else if names.contains(where: { name in words.allSatisfy { name.contains($0) } }) { score = 2 }
            if let s = score { hits.append((s, index, food)) }
        }
        return hits.sorted { ($0.0, $0.1) < ($1.0, $1.1) }.map { $0.2 }
    }
}

enum Meal {
    /// מעין שלוש לפי מה שאכלו; israel = פירות או יין מארץ ישראל
    static func meein(_ m: Meein, mez: Bool, gefen: Bool, etz: Bool, israel: Bool) -> String {
        let keys = [("mez", mez), ("gefen", gefen), ("etz", etz)].filter { $0.1 }.map { $0.0 }
        guard !keys.isEmpty else { return "" }
        let opening = keys.enumerated().map { i, k in (i == 0 ? "" : "וְ") + (m.open[k] ?? "") }.joined(separator: " ")
        let closing = keys.map { m.close[$0]?[israel ? 1 : 0] ?? "" }.joined(separator: " ")
        return "\(m.start) \(opening)\n\(m.middle) \(closing).\n\(m.chatima) \(closing)."
    }
}
