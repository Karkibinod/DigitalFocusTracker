import SwiftUI

/// Authentication view matching desktop version - Login and Signup
struct AuthView: View {
    @State private var loginEmail: String = ""
    @State private var loginPassword: String = ""
    @State private var signupEmail: String = ""
    @State private var signupPassword: String = ""
    @State private var authError: String = ""
    @State private var isLoading: Bool = false
    
    var onAuthSuccess: (String) -> Void // userId callback
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.indigo.opacity(0.1)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 0) {
                    // Title
                    Text("Digital Focus Tracker")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.primary)
                        .padding(.top, 40)
                        .padding(.bottom, 32)
                    
                    VStack(spacing: 24) {
                        // Sign In Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Sign In")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            VStack(spacing: 12) {
                                TextField("Email", text: $loginEmail)
                                    .textFieldStyle(AuthTextFieldStyle())
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                
                                SecureField("Password", text: $loginPassword)
                                    .textFieldStyle(AuthTextFieldStyle())
                                
                                Button(action: handleLogin) {
                                    HStack {
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Text("Sign In")
                                                .fontWeight(.semibold)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                                }
                                .disabled(isLoading)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 2)
                        
                        // Sign Up Section
                        VStack(alignment: .leading, spacing: 16) {
                            Divider()
                                .padding(.vertical, 8)
                            
                            Text("Sign Up")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            VStack(spacing: 12) {
                                TextField("Email", text: $signupEmail)
                                    .textFieldStyle(AuthTextFieldStyle())
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                
                                SecureField("Password", text: $signupPassword)
                                    .textFieldStyle(AuthTextFieldStyle())
                                
                                Button(action: handleSignup) {
                                    HStack {
                                        if isLoading {
                                            ProgressView()
                                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        } else {
                                            Text("Sign Up")
                                                .fontWeight(.semibold)
                                        }
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.green)
                                    .foregroundColor(.white)
                                    .cornerRadius(10)
                                }
                                .disabled(isLoading)
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 2)
                        
                        // Error Message
                        if !authError.isEmpty {
                            Text(authError)
                                .font(.system(size: 14))
                                .foregroundColor(.red)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
            }
        }
    }
    
    private func handleLogin() {
        guard !loginEmail.isEmpty && !loginPassword.isEmpty else {
            authError = "Please enter email and password"
            return
        }
        
        isLoading = true
        authError = ""
        
        // Simulate Firebase auth (replace with actual Firebase Auth)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // For now, simulate successful login
            // In production, use Firebase Auth here
            isLoading = false
            onAuthSuccess("user_\(loginEmail.replacingOccurrences(of: "@", with: "_"))")
        }
    }
    
    private func handleSignup() {
        guard !signupEmail.isEmpty && !signupPassword.isEmpty else {
            authError = "Please enter email and password"
            return
        }
        
        guard signupPassword.count >= 6 else {
            authError = "Password must be at least 6 characters"
            return
        }
        
        isLoading = true
        authError = ""
        
        // Simulate Firebase auth (replace with actual Firebase Auth)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // For now, simulate successful signup
            // In production, use Firebase Auth here
            isLoading = false
            onAuthSuccess("user_\(signupEmail.replacingOccurrences(of: "@", with: "_"))")
        }
    }
}

/// Custom text field style for auth forms
struct AuthTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
    }
}

