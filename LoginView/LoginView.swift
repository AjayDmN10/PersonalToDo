import SwiftUI
import LocalAuthentication

struct LoginView: View {
    @AppStorage("isLoggedIn") var isLoggedIn = false
    @AppStorage("username") private var storedUsername = ""
    
    @State private var username = ""
    @State private var password = ""
    @State private var showError = false
    
    // Greeting animation state
    @State private var showGreeting = false
    @State private var moveToHeader = false
    @Namespace private var animationNamespace

    var body: some View {
        ZStack {
            VStack(spacing: 40) {
                Text("Welcome!")
                    .font(.largeTitle)
                    .bold()

                TextField("Username", text: $username)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                SecureField("Password", text: $password)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                Button("Login") {
                    if username == "Admin" && password == "1234" {
                        triggerLoginSuccess()
                    } else {
                        showError = true
                    }
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)

                Button("Use FaceID") {
                    authenticate()
                }
            }
            .alert(isPresented: $showError) {
                Alert(
                    title: Text("Invalid Credentials"),
                    message: Text("Try Again"),
                    dismissButton: .default(Text("Ok"))
                )
            }

            // Greeting overlay with blur + fade
            if showGreeting {
                ZStack {
                    // Subtle blurred background
                    Color.black.opacity(0.001) // Needed to host background blur
                        .background(.ultraThinMaterial) // iOS system blur
                        .ignoresSafeArea()
                        .transition(.opacity)

                    VStack {
                        if moveToHeader {
                            HStack {
                                Text("👋 Hello, \(username.isEmpty ? "User" : username)!")
                                    .font(.headline)
                                    .matchedGeometryEffect(id: "greeting", in: animationNamespace)
                                Spacer()
                            }
                            .padding()
                        } else {
                            Spacer()
                            Text("👋 Hello, \(username.isEmpty ? "User" : username)!")
                                .font(.largeTitle.bold())
                                .matchedGeometryEffect(id: "greeting", in: animationNamespace)
                            Spacer()
                        }
                    }
                }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            moveToHeader = false
                        }
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        withAnimation {
                            showGreeting = false
                            storedUsername = username
                            isLoggedIn = true
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers
    private func triggerLoginSuccess() {
        withAnimation(.spring()) {
            showGreeting = true
            moveToHeader = false
        }
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Log in with FaceID"
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    if success {
                        triggerLoginSuccess()
                    }
                }
            }
        }
    }
}
