import SwiftUI

struct HomeScreen: View {
    @Binding var hasPlayedWelcomeInSession: Bool
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject var voiceManager: VoiceRecognitionManager
    
    @StateObject private var audioPlayer = AudioPlayerManager()
//    @AppStorage("hasPlayedWelcomeEver") private var hasPlayedWelcomeEver = false
    @Environment(\.scenePhase) private var scenePhase
//    @State private var hasPlayedInCurrentSession = false
    
    var body: some View {
        ZStack {
            Color.bg
                .ignoresSafeArea()
            
            VStack {
                VoiceButton(voiceManager: voiceManager)
                    .frame(height: 64)
                    .padding(. bottom, 16)
                
                walletCardSection()
                    .padding(.bottom, 16)
                
                featuresSection()
                    .padding(.bottom, 16)
                
                HStack {
                    Text("سرویس ها")
                        .font(.app(. Headline6))
                        .foregroundStyle(.primary1)
                    Spacer()
                }
                .padding(.bottom, 16)
                
                servicesSection()
                Spacer()
            }
            .padding(. top, 64)
            .padding(.horizontal, 24)
        }
        .ignoresSafeArea(.keyboard)
        .ignoresSafeArea()
        .fullScreenCover(isPresented: $viewModel.showChargeSheet) {
            ChargeSheet()
                .environmentObject(voiceManager)
                .ignoresSafeArea(. keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showInternetSheet) {
            InternetSheet()
                .environmentObject(voiceManager)
                .ignoresSafeArea(.keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showBillSheet) {
            BillSheet(selectedCommand: viewModel.selectedBillCommand)
                .id(viewModel.billSheetId)
                .environmentObject(voiceManager)
                .environment(\.layoutDirection, .rightToLeft)
                .onDisappear {
                    viewModel.selectedBillCommand = nil
                }
        }
        .fullScreenCover(isPresented:  $viewModel.showCardToCardSheet) {
            CardToCardSheet()
                .environmentObject(voiceManager)
                .ignoresSafeArea(.keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .onAppear {
            if !hasPlayedWelcomeInSession {
                print("🎵 Playing welcome sound")
                audioPlayer.voiceManager = voiceManager
                audioPlayer.playWelcomeSound()
                hasPlayedWelcomeInSession = true
            } else {
                print("ℹ️ Already played - starting voice detection")
                voiceManager.startListeningForHey()
            }
        }
        .onChange(of: scenePhase) { newPhase in
            if newPhase == .background {
                hasPlayedWelcomeInSession = false
                audioPlayer.stopAudio()
            }
        }
        .onDisappear {
            audioPlayer.stopAudio()
        }
    }
    
    func walletCardSection() -> some View {
        ZStack {
            Image(.cardBg)
            
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("کیف پول")
                        .font(.app(.Headline4))
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                . padding(.bottom, 16)
                
                Text("موجودی :")
                    .font(.app(.Sub2))
                    .foregroundStyle(Color.white)

                Text("100000".toCurrencyFormatStyled())
                    .font(. app(.Title2))
                    .foregroundStyle(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: . leading)
            }
            . padding(24)
        }
        .frame(height: UIScreen.screenHeight / 6.31)
    }
    
    func featuresSection() -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 24),
                GridItem(.flexible(), spacing: 24),
                GridItem(.flexible(), spacing: 24),
            ],
            alignment:  .center,
            spacing: 24
        ) {
            FeatureCard(
                icon:  .cardSend,
                title: "افزایش موجودی"
            )
            FeatureCard(
                icon: .cardRecive,
                title: "برداشت موجودی"
            )
            FeatureCard(
                icon: . card2,
                title: "گردش حساب"
            )
        }
        . frame(maxWidth: .infinity)
    }
    
    func servicesSection() -> some View {
        LazyVGrid(
            columns: [
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
            ],
            alignment: .center,
            spacing: 24
        ) {
            FeatureCard(
                icon: .convertCard,
                title: "کارت به کارت",
                onTap: {
                    viewModel.openCardToCardSheet()
                }
            )
            
            FeatureCard(
                icon: .receipt,
                title: "سرویس قبض",
                onTap:  {
                    viewModel.openBillSheet()
                }
            )
            
            FeatureCard(
                icon: . wifi,
                title: "اینترنت",
                onTap: {
                    viewModel.openInternetSheet()
                }
            )
            
            FeatureCard(
                icon: .flash,
                title: "شارژ",
                onTap: {
                    viewModel.openChargeSheet()
                }
            )
        }
        .frame(maxWidth: .infinity, alignment: . leading)
    }
}

#Preview {
    HomeScreen(hasPlayedWelcomeInSession: .constant(false))
        .environmentObject(VoiceRecognitionManager())
}
