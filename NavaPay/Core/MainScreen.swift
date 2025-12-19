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
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case . home:
                        HomeScreen()
                            .transition(.opacity)
                    case .navaAi:
                        NavaAiScreen()
                            .transition(. opacity)
                    case .setting:
                        SettingScreen()
                            .transition(.opacity)
                    }
                }
                .animation(.easeInOut(duration: 0.2), value: selectedTab)
                
                VStack {
                    Spacer()
                    CustomTabBar(selectedTab: $selectedTab)
                        .padding(.bottom, 16)
                        .padding(.horizontal, 24)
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
