import SwiftUI

struct AuthView: View {
    @State var mode: AuthMode
    @State private var email = ""
    @State private var password = ""
    @State private var errors: [AuthField: String] = [:]
    @State private var checked = false
    @FocusState private var focus: AuthField?
    @Environment(\.features) private var features

    var body: some View {
        Page {
            Wordmark(height: 44)
            PageTitle(text: (mode == .login ? Destination.login : .signup).title)
            Notice(text: "Accounts aren’t connected in this preview. Nothing you type here is sent or saved.")

            FormField(label: "Email", error: errors[.email]) {
                TextField("Email", text: $email, prompt: Text(""))
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .email)
                    .submitLabel(.next)
                    .onSubmit { focus = .password }
                    .inputBox(invalid: errors[.email] != nil)
                    .accessibilityLabel("Email")
            }
            FormField(label: "Password", hint: passwordHint, error: errors[.password]) {
                // No password content type until accounts are connected: iOS would offer to save
                // a password for an account that does not exist.
                SecureField("Password", text: $password, prompt: Text(""))
                    .focused($focus, equals: .password)
                    .submitLabel(.go)
                    .onSubmit(submit)
                    .inputBox(invalid: errors[.password] != nil)
                    .accessibilityLabel("Password")
                    .accessibilityHint(passwordHint ?? "")
            }

            Button(action: submit) {
                Text(mode == .login ? "Log in" : "Create account").primaryAction()
            }
            .buttonStyle(.plain)
            if checked {
                Notice(text: result)
            }

            VStack(alignment: .leading, spacing: 0) {
                Button(action: switchMode) {
                    link(mode == .login ? "Don’t have an account? Sign up" : "Already have an account? Log in")
                }
                if features.reporting {
                    NavigationLink(value: Destination.report) {
                        link("File a report without an account")
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .onChange(of: email) {
            errors[.email] = nil
            checked = false
        }
        .onChange(of: password) {
            errors[.password] = nil
            checked = false
        }
    }

    private var passwordHint: String? {
        mode == .signup ? "At least 8 characters." : nil
    }

    private var result: String {
        let outcome = mode == .login ? "you haven’t been signed in" : "no account was created"
        return "This preview isn’t connected to accounts, so \(outcome). Your email and password were not sent or saved."
    }

    private func link(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Brand.rust)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
    }

    private func submit() {
        errors = AuthForm.errors(email: email, password: password, mode: mode)
        checked = errors.isEmpty
        let first = AuthField.allCases.first { errors[$0] != nil }
        focus = first
        let message = first.flatMap { errors[$0] } ?? result
        AccessibilityNotification.Announcement(message).post()
    }

    private func switchMode() {
        mode = mode == .login ? .signup : .login
        password = ""
        errors = [:]
        checked = false
    }
}
