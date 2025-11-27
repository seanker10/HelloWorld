import SwiftUI
import AuthenticationServices
import SwiftData

class AuthenticationManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var errorMessage: String?

    private let userDefaults = UserDefaults.standard
    private let currentUserKey = "currentUserID"

    init() {
        checkAuthenticationStatus()
    }

    func checkAuthenticationStatus() {
        if let userID = userDefaults.string(forKey: currentUserKey) {
            isAuthenticated = true
        }
    }

    func signInWithApple(authorization: ASAuthorization, modelContext: ModelContext) {
        guard let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            errorMessage = "Failed to get Apple ID credentials"
            return
        }

        let userID = appleIDCredential.user
        let email = appleIDCredential.email ?? "apple.user@icloud.com"
        let fullName = appleIDCredential.fullName

        let name = [fullName?.givenName, fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespaces)

        let displayName = name.isEmpty ? "Apple User" : name

        // Check if user already exists
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { user in
                user.appleUserID == userID
            }
        )

        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if let existingUser = existingUsers.first {
                currentUser = existingUser
            } else {
                // Create new user
                let newUser = User(email: email, name: displayName, appleUserID: userID)
                modelContext.insert(newUser)
                try modelContext.save()
                currentUser = newUser
            }

            userDefaults.set(currentUser?.id.uuidString, forKey: currentUserKey)
            isAuthenticated = true
            errorMessage = nil
        } catch {
            errorMessage = "Failed to save user: \(error.localizedDescription)"
        }
    }

    func signIn(email: String, password: String, modelContext: ModelContext) {
        // In a real app, this would validate against a backend
        // For this demo, we'll create/fetch user by email
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { user in
                user.email == email
            }
        )

        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if let existingUser = existingUsers.first {
                currentUser = existingUser
            } else {
                // Create new user
                let name = email.components(separatedBy: "@").first ?? "User"
                let newUser = User(email: email, name: name)
                modelContext.insert(newUser)
                try modelContext.save()
                currentUser = newUser
            }

            userDefaults.set(currentUser?.id.uuidString, forKey: currentUserKey)
            isAuthenticated = true
            errorMessage = nil
        } catch {
            errorMessage = "Failed to sign in: \(error.localizedDescription)"
        }
    }

    func signUp(email: String, password: String, name: String, modelContext: ModelContext) {
        // Check if user already exists
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { user in
                user.email == email
            }
        )

        do {
            let existingUsers = try modelContext.fetch(descriptor)
            if !existingUsers.isEmpty {
                errorMessage = "User with this email already exists"
                return
            }

            let newUser = User(email: email, name: name)
            modelContext.insert(newUser)
            try modelContext.save()

            currentUser = newUser
            userDefaults.set(newUser.id.uuidString, forKey: currentUserKey)
            isAuthenticated = true
            errorMessage = nil
        } catch {
            errorMessage = "Failed to create account: \(error.localizedDescription)"
        }
    }

    func signOut() {
        currentUser = nil
        userDefaults.removeObject(forKey: currentUserKey)
        isAuthenticated = false
    }
}
