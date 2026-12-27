import SwiftUI

struct LoginView: View {
    @Environment(AuthStore.self) private var authStore

    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage = ""
    @FocusState private var focusedField: Field?

    private enum Field {
        case username
        case password
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 28) {
                Spacer(minLength: 24)

                VStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)

                    Text("TaskFlow")
                        .font(.largeTitle.bold())
                        .accessibilityIdentifier(AccessibilityID.Login.title)

                    Text("把今天要完成的事，清楚地排好。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 14) {
                    TextField("帳號", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textContentType(.none)
                        .focused($focusedField, equals: .username)
                        .submitLabel(.next)
                        .onSubmit { focusedField = .password }
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .accessibilityIdentifier(AccessibilityID.Login.username)

                    passwordField
                        .focused($focusedField, equals: .password)
                        .submitLabel(.go)
                        .onSubmit(submit)
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .accessibilityIdentifier(AccessibilityID.Login.password)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityIdentifier(AccessibilityID.Login.error)
                    }

                    Button(action: submit) {
                        Text("登入")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier(AccessibilityID.Login.submit)
                }

                Text("測試帳號 demo / TaskFlow123")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier(AccessibilityID.Login.hint)

                Spacer()
            }
            .padding(.horizontal, 24)
            .background(Color(.systemGroupedBackground))
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(AccessibilityID.Login.screen)
        }
    }

    @ViewBuilder
    private var passwordField: some View {
        if LaunchConfiguration.isUITesting {
            // UI tests cannot reliably dismiss the system "Save Password" sheet.
            TextField("密碼", text: $password)
                .textContentType(.none)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        } else {
            SecureField("密碼", text: $password)
                .textContentType(.password)
        }
    }

    private func submit() {
        focusedField = nil
        if authStore.login(username: username, password: password) {
            errorMessage = ""
        } else {
            errorMessage = "帳號或密碼不正確"
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthStore())
}
