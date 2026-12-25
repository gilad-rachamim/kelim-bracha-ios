import XCTest
@testable import Bracha

final class BrachaTests: XCTestCase {
    private let data = BrachaData.shared

    func testStoreRequirements() {
        let info = Bundle.main.infoDictionary ?? [:]
        XCTAssertFalse((info["CFBundleDisplayName"] as? String ?? "").isEmpty)
        XCTAssertEqual((info["UISupportedInterfaceOrientations"] as? [String])?.count, 4)
    }

    private func top(_ query: String) -> String? { Search.find(query, in: data.foods).first?.name }

    func testSearch() {
        XCTAssertEqual(top("בננה"), "בננה")
        XCTAssertEqual(top("בָּנָנָה"), "בננה")
        XCTAssertEqual(top("צ'יפס"), "צ'יפס")
        XCTAssertEqual(top("ציפס"), "צ'יפס")
        XCTAssertEqual(top("עגבניה"), "עגבנייה")
        XCTAssertEqual(top("תותים"), "תות שדה")
        XCTAssertEqual(top("שקד"), "שקדים")
        XCTAssertEqual(top("לחמנייה"), "לחמניה")
        XCTAssertTrue(Search.find("זזזזז", in: data.foods).isEmpty)
        XCTAssertTrue(Search.find("  ", in: data.foods).isEmpty)
    }

    func testRulings() {
        let expected = ["לחם": "L", "פיצה": "L", "עוגה": "M", "אורז": "R", "יין": "G", "תפוח": "Z", "ענבים": "Z7",
                        "בננה": "A", "תות שדה": "A", "מלפפון": "A", "פטריות": "S", "מים": "S", "עוף": "S",
                        "מרק ירקות": "A", "מרק עוף": "S", "מיץ תפוזים": "S", "שום מבושל": "S", "לפת חיה": "S"]
        for (name, code) in expected { XCTAssertEqual(data.food(name)?.code, code, name) }
        XCTAssertEqual(data.food("אורז")?.after, "nefashot")
        XCTAssertEqual(data.food("עוגה")?.after, "michya")
        XCTAssertEqual(data.food("ענבים")?.after, "etz")
        XCTAssertEqual(data.food("לחם")?.after, "bentch")
    }

    func testDataIsComplete() {
        XCTAssertGreaterThan(data.foods.count, 230)
        let cats = Set(data.cats.map { $0[0] })
        for food in data.foods {
            XCTAssertNotNil(data.first[food.code], food.name)
            XCTAssertTrue(cats.contains(food.cat), food.name)
            XCTAssertFalse(food.source.isEmpty, food.name)
            if food.alt != nil { XCTAssertFalse((food.altNote ?? "").isEmpty, food.name) }
        }
        for key in nusachOrder {
            let n = data.nusach[key]
            XCTAssertGreaterThan(n?.bentch.count ?? 0, 40, key)
            XCTAssertFalse((n?.nefashot ?? "").isEmpty, key)
        }
    }

    func testMeeinShalosh() {
        for key in nusachOrder {
            let m = data.nusach[key]!.meein
            let all = Meal.meein(m, mez: true, gefen: true, etz: true, israel: false)
            for part in ["mez", "gefen", "etz"] {
                XCTAssertTrue(all.contains(m.open[part]!), key)
                XCTAssertTrue(all.contains(m.close[part]![0]), key)
            }
            XCTAssertTrue(Meal.meein(m, mez: false, gefen: false, etz: true, israel: true).contains(m.close["etz"]![1]), key)
            XCTAssertEqual(Meal.meein(m, mez: false, gefen: false, etz: false, israel: false), "")
        }
    }
}
