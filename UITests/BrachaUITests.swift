import XCTest

final class BrachaUITests: XCTestCase {
    private var app = XCUIApplication()

    override func setUp() { continueAfterFailure = true }

    private func launch(guide: Bool = false) {
        app.launchEnvironment = ["UITEST_RESET": "1"]
        app.launchArguments = guide ? [] : ["-seenGuide", "YES"]
        app.launch()
    }

    private func shot(_ name: String) {
        sleep(1) // let transitions settle before the picture and the audit
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name
        a.lifetime = .keepAlways
        add(a)
    }

    private func audit(_ name: String) {
        shot(name)
        do {
            try app.performAccessibilityAudit { issue in
                print("AUDIT \(name): \(issue.compactDescription) | \(issue.element?.label ?? "-")")
                return true
            }
        } catch { print("AUDIT \(name): failed to run \(error)") }
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func tap(_ target: XCUIElement) {
        XCTAssertTrue(target.waitForExistence(timeout: 15), "missing \(target)")
        for _ in 0..<8 where !target.isHittable { app.swipeUp() }
        target.tap()
    }

    private func search(_ text: String) {
        let field = app.textFields["search"]
        tap(field)
        field.typeText(text)
    }

    private func back() { app.navigationBars.buttons.element(boundBy: 0).tap() }

    func testFirstRunGuide() {
        launch(guide: true)
        audit("0-guide-1")
        tap(app.buttons["guideNext"])
        shot("0-guide-2")
        tap(app.buttons["guideNext"])
        audit("0-guide-3")
        tap(app.buttons["אשכנז"])
        tap(app.buttons["guideNext"])
        XCTAssertTrue(app.textFields["search"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.buttons["אשכנז"].waitForExistence(timeout: 10))
        shot("0-home-ashkenaz")
    }

    func testSearchFoodAndFullText() {
        launch()
        audit("1-home")
        search("בננה")
        shot("2-results")
        tap(element("food-בננה"))
        XCTAssertTrue(element("blessing").waitForExistence(timeout: 10))
        sleep(2)
        audit("3-food")
        tap(element("favorite"))
        tap(element("fullText"))
        XCTAssertTrue(element("nefashotText").waitForExistence(timeout: 10))
        audit("4-nefashot")
        back()
        back()
        tap(app.buttons["ניקוי החיפוש"])
        shot("5-home-favorite")
    }

    func testDisputedAndMeein() {
        launch()
        search("עוגה")
        tap(element("food-עוגה"))
        tap(element("fullText"))
        XCTAssertTrue(element("meeinText").waitForExistence(timeout: 10))
        audit("6-meein")
        back()
        back()
        tap(app.buttons["ניקוי החיפוש"])
        search("במבה")
        tap(element("food-במבה"))
        XCTAssertTrue(element("disputed").waitForExistence(timeout: 10))
        sleep(2)
        audit("7-disputed")
        app.swipeUp()
        shot("7-disputed-more")
    }

    func testNoResultCategoryBentchRules() {
        launch()
        search("זזזזז")
        XCTAssertTrue(element("noResult").waitForExistence(timeout: 10))
        audit("8-no-result")
        tap(app.buttons["ניקוי החיפוש"])
        tap(app.buttons["פירות"])
        audit("9-category")
        back()
        tap(app.buttons["ברכת המזון"])
        audit("10-bentch")
        back()
        tap(app.buttons["כללי הברכות"])
        audit("11-rules")
        XCTAssertEqual(app.state, .runningForeground)
    }
}
