import XCTest
@testable import LauncherCore

final class PanelKeysTests: XCTestCase {
    func key(_ code: Int, command: Bool = false, control: Bool = false, _ chars: String? = nil, empty: Bool) -> PanelKey {
        PanelKey.decide(keyCode: code, commandOnly: command, controlOnly: control, characters: chars, queryIsEmpty: empty)
    }

    func testEscClosesAnEmptyFieldWithOrWithoutCommandHeld() {
        XCTAssertEqual(key(53, empty: true), .close)
        XCTAssertEqual(key(53, command: true, empty: true), .close, "⌘ still down from ⌘Space")
    }

    func testEscClearsTextFirstWithOrWithoutCommandHeld() {
        XCTAssertEqual(key(53, empty: false), .clear)
        XCTAssertEqual(key(53, command: true, empty: false), .clear)
    }

    func testReturnAndCommandReturn() {
        XCTAssertEqual(key(36, empty: false), .activate(reveal: false))
        XCTAssertEqual(key(36, command: true, empty: false), .activate(reveal: true))
        XCTAssertEqual(key(76, empty: true), .activate(reveal: false))
    }

    func testCommandDigitsOnlyOnAnEmptyField() {
        XCTAssertEqual(key(18, command: true, "1", empty: true), .openRecent(1))
        XCTAssertEqual(key(23, command: true, "5", empty: true), .openRecent(5))
        XCTAssertEqual(key(22, command: true, "6", empty: true), .pass)
        XCTAssertEqual(key(18, command: true, "1", empty: false), .pass)
    }

    func testLettersGoToTheField() {
        XCTAssertEqual(key(0, "a", empty: true), .pass)
        XCTAssertEqual(key(8, command: true, "c", empty: false), .copy)
        XCTAssertEqual(key(9, command: true, "v", empty: true), .pass, "⌘V pastes into the field")
    }

    func testArrowsAndTab() {
        XCTAssertEqual(key(125, empty: false), .moveDown)
        XCTAssertEqual(key(126, empty: false), .moveUp)
        XCTAssertEqual(key(48, empty: false), .acceptCompletion)
    }

    func testControlJAndKMoveLikeVim() {
        XCTAssertEqual(key(38, control: true, "j", empty: false), .moveDown)
        XCTAssertEqual(key(40, control: true, "k", empty: false), .moveUp)
        XCTAssertEqual(key(38, "j", empty: false), .pass, "plain j is typed")
        XCTAssertEqual(key(40, command: true, "k", empty: false), .pass)
        XCTAssertEqual(key(40, control: true, "K", empty: false), .moveUp, "Caps Lock on")
        XCTAssertEqual(key(8, control: true, "j", empty: false), .moveDown, "Dvorak's J is on QWERTY's C key")
        XCTAssertEqual(key(0, control: true, "a", empty: false), .pass, "⌃A stays the field's")
    }

    func testControlNAndPMoveLikeEmacs() {
        XCTAssertEqual(key(45, control: true, "n", empty: false), .moveDown)
        XCTAssertEqual(key(35, control: true, "p", empty: false), .moveUp)
        XCTAssertEqual(key(45, "n", empty: false), .pass, "plain n is typed")
    }

    func testCommandCommaAndQ() {
        XCTAssertEqual(key(43, command: true, ",", empty: true), .settings)
        XCTAssertEqual(key(12, command: true, "q", empty: false), .quit)
        XCTAssertEqual(key(12, command: true, "Q", empty: true), .quit, "Caps Lock")
        XCTAssertEqual(key(12, "q", empty: true), .pass, "plain q types")
        XCTAssertEqual(key(12, control: true, "q", empty: true), .pass)
    }
}
