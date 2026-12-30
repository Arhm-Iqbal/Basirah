import XCTest
@testable import Basirah

final class AuthFormTests: XCTestCase {
    private func fields(_ email: String, _ password: String, _ mode: AuthMode) -> Set<AuthField> {
        Set(AuthForm.errors(email: email, password: password, mode: mode).keys)
    }

    func testBothFieldsAreRequired() {
        XCTAssertEqual(fields("", "", .login), [.email, .password])
        XCTAssertEqual(fields("  ", "", .signup), [.email, .password])
    }

    func testLogInAcceptsAnyPassword() {
        XCTAssertTrue(fields(" someone@example.com ", "x", .login).isEmpty)
    }

    func testSignUpNeedsEightCharacters() {
        XCTAssertEqual(fields("someone@example.com", "1234567", .signup), [.password])
        XCTAssertTrue(fields("someone@example.com", "12345678", .signup).isEmpty)
    }

    func testEmailShape() {
        for bad in ["someone", "someone@", "@example.com", "someone@example", "a b@example.com",
                    "a@b@c.com", "someone@example..com", "someone@.com"] {
            XCTAssertEqual(fields(bad, "12345678", .login), [.email], bad)
        }
        XCTAssertTrue(fields("first.last+tag@mail.example.co.uk", "12345678", .login).isEmpty)
    }
}
