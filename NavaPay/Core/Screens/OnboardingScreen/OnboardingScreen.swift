//
//  OnboardingScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

struct OnboardingScreen: View {
    @State private var step: OnboardingData = .firstPage
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    
    var body:   some View {
        ZStack {
            Color.bg
                . ignoresSafeArea()
            
            VStack(spacing: 0) {
                currentStepContent()
            }
        }
    }
}

extension OnboardingScreen {
    @ViewBuilder
    private func currentStepContent() -> some View {
        VStack(spacing: 0) {
            onboardingAppBar()
                .padding(.bottom, 40)
            
            VStack(spacing: 24) {
                Spacer()
                step.image
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: UIScreen.screenHeight / 3.38)
                    .padding(.bottom, 24)
                
                Text(step.mainText)
                    .font(.app(.Headline2))
                    .foregroundStyle(.primary1)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 16)
                
                Text(step.bodyText)
                    .font(.app(.Sub4))
                    . foregroundStyle(.primary1)
                    .multilineTextAlignment(. center)
                    .lineSpacing(8)
                    . padding(.horizontal, 24)
                
                Spacer()
                
                navigationButtons()
                    .padding(.bottom, 24)
            }
            . transition(.opacity)
            .animation(. easeInOut(duration: 0.3), value: step)
        }
        .padding(. horizontal, 24)
    }
    
    private func completeOnboarding() {
        hasSeenOnboarding = true // ✅ ذخیره می‌کنه که دیده شده
    }
    
    private func navigationButtons() -> some View {
        VStack(spacing:  16) {
            if step == .thirdPage {
                ButtonWidget(
                    label:  "شروع کنید",
                    type: .primary,
                    onTap: {
                        completeOnboarding() // ✅ ذخیره و رفتن به HomeScreen
                    }
                )
            } else {
                ButtonWidget(
                    label: "بعدی",
                    type: .primary,
                    onTap:   {
                        withAnimation {
                            step = step.next()
                        }
                    }
                )
            }
        }
    }
    
    private func onboardingAppBar() -> some View {
        HStack(alignment:  .center) {
            Spacer()
            HStack(spacing: 8) {
                ForEach(OnboardingData.allCases) { page in
                    ZStack {
                        if page == step {
                            Capsule()
                                .fill(Color.secondary1)
                                . frame(width: 32, height: 8)
                        } else {
                            Circle()
                                .fill(Color.secondary1)
                                .frame(width: 8, height: 8)
                        }
                    }
                    .animation(. easeInOut, value: step)
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingScreen()
}
