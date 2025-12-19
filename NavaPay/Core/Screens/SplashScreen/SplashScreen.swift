import SwiftUI

struct SplashScreen: View {
    @State private var isActive = false
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding:  Bool = false
    @AppStorage("hasPIN") private var hasPIN: Bool = false
    
    @State private var logoOpacity = 0.0
    @State private var logoScale = 0.5
    @State private var logoOffsetY:  CGFloat = -50
    
    @State private var titleOpacity = 0.0
    @State private var titleOffsetY: CGFloat = 20
    
    @State private var subtitleOpacity = 0.0
    @State private var subtitleOffsetY: CGFloat = 20
    
    var body: some View {
        if isActive {
            if !hasSeenOnboarding {
                OnboardingScreen()
            } else if !hasPIN {
                SetupPINScreen()
            } else {
                AuthenticationScreen()
            }
        } else {
            ZStack {
                Color.init(hex: "#0000FF")
                    .ignoresSafeArea()
                VStack {
                    Spacer()
                    
                    Image(.navaPayLogo)
                        .frame(width: UIScreen.screenWidth / 3.93, height: UIScreen.screenHeight / 7.6)
                        .padding(.bottom, 16)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        .offset(y: logoOffsetY)
                    
                    Text("نَواپِی")
                        .font(. app(.Title1))
                        .foregroundColor(.white)
                        .padding(.bottom, 24)
                        .opacity(titleOpacity)
                        .offset(y: titleOffsetY)
                    
                    Text("تو بگی قشنگ تره!")
                        .font(.app(. Headline4))
                        .foregroundColor(.white)
                        .opacity(subtitleOpacity)
                        . offset(y: subtitleOffsetY)
                    
                    Spacer()
                }
            }
            .onAppear {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.6, blendDuration: 0)) {
                    logoOpacity = 1.0
                    logoScale = 1.0
                    logoOffsetY = 0
                }
                
                withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                    titleOpacity = 1.0
                    titleOffsetY = 0
                }
                
                withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
                    subtitleOpacity = 1.0
                    subtitleOffsetY = 0
                }
                
                DispatchQueue.main.asyncAfter(deadline: . now() + 2.5) {
                    withAnimation(. easeOut(duration: 0.5)) {
                        self.isActive = true
                    }
                }
            }
        }
    }
}

#Preview {
    SplashScreen()
}
