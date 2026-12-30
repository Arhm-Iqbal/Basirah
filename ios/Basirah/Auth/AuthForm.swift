import Foundation

enum AuthMode {
    case login, signup
}

enum AuthField: Hashable, CaseIterable {
    case email, password
}

enum AuthForm {
    static func errors(email: String, password: String, mode: AuthMode) -> [AuthField: String] {
        var errors: [AuthField: String] = [:]
        let address = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if address.isEmpty {
            errors[.email] = "Enter your email address."
        } else if address.wholeMatch(of: #/[^@\s]+@[^@\s.]+(\.[^@\s.]+)+/#) == nil {
            errors[.email] = "Enter a valid email address, such as name@example.com."
        }
        if password.isEmpty {
            errors[.password] = mode == .login ? "Enter your password." : "Choose a password."
        } else if mode == .signup, password.count < 8 {
            errors[.password] = "Use at least 8 characters."
        }
        return errors
    }
}
