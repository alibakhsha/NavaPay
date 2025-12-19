//
//  MainScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

struct MainScreen:  View {
    @StateObject private var coordinator = Coordinator()
    @State private var selectedTab: TabBarItem = .home
    
    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ZStack(alignment: .bottom) {
                TabView(selection: $selectedTab) {
                    HomeScreen()
                        .tag(TabBarItem.home)
                    
                    NavaAiScreen()
                        .tag(TabBarItem.navaAi)
                    
                    SettingScreen()
                        . tag(TabBarItem.setting)
                }
                .tabViewStyle(. page(indexDisplayMode: .never))
                
                VStack {
                    Spacer()
                    CustomTabBar(selectedTab: $selectedTab)
                        .padding(.bottom, 16)
                        .padding(.horizontal, 24)
                }
            }
            .ignoresSafeArea(. keyboard)
        }
        . environmentObject(coordinator)
    }
}

#Preview {
    MainScreen()
}
