//
//  MainScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

import SwiftUI

struct MainScreen:  View {
    @StateObject private var coordinator = Coordinator()
    @StateObject private var voiceManager = VoiceRecognitionManager()
    @State private var selectedTab:  TabBarItem = .home
    @State private var hasPlayedWelcomeInSession = false
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case .home:
                        HomeScreen(hasPlayedWelcomeInSession: $hasPlayedWelcomeInSession)
                            .tag(TabBarItem.home)
                    case .navaAi:
                        NavaAiScreen(selectedTab: $selectedTab)
                            .tag(TabBarItem.navaAi)
                    case .setting:
                        SettingScreen()
                            .tag(TabBarItem.setting)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: selectedTab)
                
                VStack {
                    if selectedTab != .navaAi {
                        Spacer()
                        CustomTabBar(selectedTab: $selectedTab)
                            .padding(.bottom, 16)
                            .padding(.horizontal, 24)
                    }

                }
            }
            .ignoresSafeArea(.keyboard)
        }
        .environmentObject(coordinator)
        .environmentObject(voiceManager)
        .onAppear {
            voiceManager.startListeningForHey()
        }
        .onDisappear {
            voiceManager.stopListening()
        }
    }
}
#Preview {
    MainScreen()
}
