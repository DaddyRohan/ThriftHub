import SwiftUI

struct LoginView: View {
    @ObservedObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var showingRegistration = false
    @State private var showingForgotPassword = false
    @State private var isShowingPassword = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Logo
                        VStack(spacing: 12) {
                            Image(systemName: "leaf.circle.fill")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 80, height: 80)
                                .foregroundColor(.Thrift.primaryFallback)
                            
                            Text("ThriftHub")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.Thrift.primaryFallback)
                            
                            Text("Sustainable Thrifting in Nepal")
                                .font(.system(size: 15))
                                .foregroundColor(.gray)
                                .padding(.bottom, 20)
                        }
                        .padding(.top, 40)
                        
                        // Error Message
                        if let errorMessage = authService.errorMessage {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                                .padding(.horizontal)
                        }
                        
                        // Login Form
                        VStack(spacing: 16) {
                            // Email
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Email")
                                    .font(.system(size: 14, weight: .medium))
                                
                                TextField("khadkarohan263@gmail.com", text: $email)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    .disableAutocorrection(true)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                    )
                            }
                            
                            // Password
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Password")
                                    .font(.system(size: 14, weight: .medium))
                                
                                ZStack(alignment: .trailing) {
                                    if isShowingPassword {
                                        TextField("Your password", text: $password)
                                            .padding()
                                            .background(Color.white)
                                            .cornerRadius(8)
                                            .disableAutocorrection(true)
                                            .autocapitalization(.none)
                                    } else {
                                        SecureField("Your password", text: $password)
                                            .padding()
                                            .background(Color.white)
                                            .cornerRadius(8)
                                            .disableAutocorrection(true)
                                            .autocapitalization(.none)
                                    }
                                    
                                    Button(action: {
                                        isShowingPassword.toggle()
                                    }) {
                                        Image(systemName: isShowingPassword ? "eye.slash.fill" : "eye.fill")
                                            .foregroundColor(.gray)
                                    }
                                    .padding(.trailing, 12)
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                                )
                            }
                            
                            // Forgot password
                            HStack {
                                Spacer()
                                Button {
                                    showingForgotPassword = true
                                } label: {
                                    Text("Forgot password?")
                                        .font(.system(size: 14))
                                        .foregroundColor(.Thrift.primaryFallback)
                                }
                            }
                            .padding(.top, -4)
                            
                            // Login Button
                            Button {
                                authService.login(email: email, password: password)
                            } label: {
                                Text("Log In")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.Thrift.primaryFallback)
                                    )
                                    .padding(.top, 10)
                            }
                        }
                        .padding(.horizontal, 24)
                        
                        // Divider
                        HStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                            
                            Text("OR")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 10)
                            
                            Rectangle()
                                .fill(Color.gray.opacity(0.3))
                                .frame(height: 1)
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 8)
                        
                        // Register Button
                        Button {
                            showingRegistration = true
                        } label: {
                            Text("Create an Account")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.Thrift.primaryFallback)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.Thrift.primaryFallback, lineWidth: 1)
                                )
                                .padding(.horizontal, 24)
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingRegistration) {
                RegistrationView(authService: authService)
            }
            .sheet(isPresented: $showingForgotPassword) {
                ForgotPasswordView(authService: authService)
            }
        }
    }
}

// Placeholder for RegistrationView
struct RegistrationView: View {
    @ObservedObject var authService: AuthService
    @Environment(\.presentationMode) var presentationMode
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Create Account")
                            .font(.system(size: 28, weight: .bold))
                            .padding(.top, 20)
                        
                        // Form fields would go here
                        VStack(spacing: 16) {
                            // Username
                            inputField(title: "Username", value: $username, placeholder: "Your username")
                            
                            // Email
                            inputField(title: "Email", value: $email, placeholder: "user@example.com", keyboardType: .emailAddress)
                            
                            // Password
                            inputField(title: "Password", value: $password, placeholder: "Your password", isSecure: true)
                            
                            // Confirm Password
                            inputField(title: "Confirm Password", value: $confirmPassword, placeholder: "Confirm your password", isSecure: true)
                            
                            // Register Button
                            Button {
                                if !username.isEmpty && !email.isEmpty && !password.isEmpty && password == confirmPassword {
                                    authService.register(username: username, email: email, password: password)
                                    presentationMode.wrappedValue.dismiss()
                                }
                            } label: {
                                Text("Create Account")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(Color.Thrift.primaryFallback)
                                    )
                                    .padding(.top, 10)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.Thrift.textFallback)
                    }
                }
            }
        }
    }
    
    private func inputField(title: String, value: Binding<String>, placeholder: String, isSecure: Bool = false, keyboardType: UIKeyboardType = .default) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
            
            if isSecure {
                SecureField(placeholder, text: value)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            } else {
                TextField(placeholder, text: value)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            }
        }
    }
}

// Placeholder for ForgotPasswordView
struct ForgotPasswordView: View {
    @ObservedObject var authService: AuthService
    @Environment(\.presentationMode) var presentationMode
    @State private var email = ""
    @State private var submitted = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 20) {
                    Text("Reset Password")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.top, 20)
                    
                    Text("Enter your email address and we'll send you a link to reset your password.")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.system(size: 14, weight: .medium))
                        
                        TextField("user@gmail.com", text: $email)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .disableAutocorrection(true)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 24)
                    
                    Button {
                        authService.resetPassword(email: email)
                        submitted = true
                    } label: {
                        Text("Send Reset Link")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.Thrift.primaryFallback)
                            )
                            .padding(.horizontal, 24)
                            .padding(.top, 10)
                    }
                    
                    if submitted {
                        Text("If your email is registered with us, you'll receive a password reset link shortly.")
                            .font(.system(size: 14))
                            .foregroundColor(.Thrift.primaryFallback)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .padding(.top, 10)
                    }
                    
                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.Thrift.textFallback)
                    }
                }
            }
        }
    }
} 
