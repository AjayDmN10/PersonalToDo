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
    @State private var greetingOpacity: Double = 0.0 // Controls the greeting fade
    @State private var formOpacity: Double = 1.0 // Controls the login form fade
    @Namespace private var animationNamespace

    var body: some View {
        ZStack {
            // Main Content
            VStack(spacing: 20) {
                
                // --- HEADER ---
                Text("Welcome Back!")
                    .font(.largeTitle.bold())
                    .padding(.bottom, 20)

                // --- USERNAME FIELD ---
                HStack {
                    Image(systemName: "person.fill")
                        .foregroundColor(.secondary)
                    TextField("Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(Capsule())

                // --- PASSWORD FIELD ---
                HStack {
                    Image(systemName: "lock.fill")
                        .foregroundColor(.secondary)
                    SecureField("Password", text: $password)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(Capsule())

                // --- LOGIN AND FACE ID BUTTONS ---
                HStack {
                    // Face ID Button
                    Button(action: authenticate) {
                        Image(systemName: "faceid")
                            .font(.title)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .clipShape(Circle())
                    }
                    
                    Spacer()
                    
                    // New Login Arrow Button
                    Button(action: handleLogin) {
                        Image(systemName: "arrow.right")
                            .font(.title.bold())
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.blue)
                            .clipShape(Circle())
                            .shadow(radius: 5)
                    }
                }
                .padding(.top)

            }
            .padding(30)
            .opacity(formOpacity) // Apply opacity to the login form
            .alert(isPresented: $showError) {
                Alert(
                    title: Text("Invalid Credentials"),
                    message: Text("Please try again."),
                    dismissButton: .default(Text("OK"))
                )
            }
            .allowsHitTesting(!showGreeting) // Disable interaction behind the overlay

            // Greeting overlay
            if showGreeting {
                ZStack {
                    Color.black.opacity(0.001)
                        .background(.ultraThinMaterial)
                        .ignoresSafeArea()
                    
                    VStack {
                        if !username.isEmpty {
                            Text("👋 Hello, \(username)!")
                                .font(.largeTitle.bold())
                                .matchedGeometryEffect(id: "greeting", in: animationNamespace)
                        }
                    }
                }
                .opacity(greetingOpacity) // Control visibility with opacity
                .onAppear {
                    // Use a Task for the full animation sequence
                    Task {
                        // 1. Animate fade-in of greeting
                        withAnimation(.easeInOut(duration: 0.5)) {
                            greetingOpacity = 1.0
                        }
                        
                        // 2. Wait 1 second
                        try? await Task.sleep(nanoseconds: 1_000_000_000)
                        
                        // 3. Animate fade-out of BOTH the greeting and the form
                        withAnimation(.easeInOut(duration: 0.5)) {
                            greetingOpacity = 0.0
                            formOpacity = 0.0 // Fade out the form
                        }
                        
                        // 4. Wait for the fade-out to finish
                        try? await Task.sleep(nanoseconds: 500_000_000)
                        
                        // 5. Now, log the user in
                        storedUsername = username
                        isLoggedIn = true
                    }
                }
            }
        }
    }

    // MARK: - Helper Functions
    private func handleLogin() {
        if username == "Admin" && password == "1234" {
            triggerLoginSuccess()
        } else {
            showError = true
        }
    }
    
    private func triggerLoginSuccess() {
        showGreeting = true
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "Log in with FaceID"
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, _ in
                DispatchQueue.main.async {
                    if success {
                        self.username = "User"
                        triggerLoginSuccess()
                    }
                }
            }
        }
    }
}
