import SwiftUI
import AuthenticationServices

struct AuthenticationView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.modelContext) private var modelContext
    @State private var isSignUp = false
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.orange.opacity(0.8), Color.red.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                VStack(spacing: 10) {
                    Image(systemName: "figure.strengthtraining.traditional")
                        .font(.system(size: 70))
                        .foregroundColor(.white)

                    Text("Workout Companion")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)

                    Text("Your personal fitness tracker")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.top, 60)

                VStack(spacing: 20) {
                    if isSignUp {
                        TextField("Name", text: $name)
                            .textFieldStyle(RoundedTextFieldStyle())
                    }

                    TextField("Email", text: $email)
                        .textFieldStyle(RoundedTextFieldStyle())
                        .textContentType(.emailAddress)
                        .autocapitalization(.none)
                        .keyboardType(.emailAddress)

                    SecureField("Password", text: $password)
                        .textFieldStyle(RoundedTextFieldStyle())
                        .textContentType(isSignUp ? .newPassword : .password)

                    if let errorMessage = authManager.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.white)
                            .font(.caption)
                            .padding(.horizontal)
                    }

                    Button(action: handleEmailAuth) {
                        Text(isSignUp ? "Sign Up" : "Sign In")
                            .font(.headline)
                            .foregroundColor(.orange)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                    }
                    .disabled(email.isEmpty || password.isEmpty || (isSignUp && name.isEmpty))

                    Button(action: { isSignUp.toggle() }) {
                        Text(isSignUp ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }

                    Text("OR")
                        .foregroundColor(.white.opacity(0.7))
                        .font(.subheadline)
                        .padding(.vertical, 10)

                    SignInWithAppleButton(.signIn) { request in
                        request.requestedScopes = [.email, .fullName]
                    } onCompletion: { result in
                        switch result {
                        case .success(let authorization):
                            authManager.signInWithApple(authorization: authorization, modelContext: modelContext)
                        case .failure(let error):
                            authManager.errorMessage = error.localizedDescription
                        }
                    }
                    .signInWithAppleButtonStyle(.white)
                    .frame(height: 50)
                    .cornerRadius(12)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
        }
    }

    private func handleEmailAuth() {
        if isSignUp {
            authManager.signUp(email: email, password: password, name: name, modelContext: modelContext)
        } else {
            authManager.signIn(email: email, password: password, modelContext: modelContext)
        }
    }
}

struct RoundedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white.opacity(0.9))
            .cornerRadius(12)
            .foregroundColor(.black)
    }
}
