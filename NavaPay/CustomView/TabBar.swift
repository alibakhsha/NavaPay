//
//  TabBar.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


import Foundation
import SwiftUI

struct CustomTabBar: View {
    @Namespace var animation
    @Binding var selectedTab: TabBarItem
    @EnvironmentObject var coordinator: Coordinator
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            tabButton(.home)
            Spacer()
            tabButton(.navaAi)
            Spacer()
            tabButton(.setting)
            Spacer()
        }
        .frame(height: UIScreen.screenHeight / 13.3)
        .background(Color.secondary1)
        .cornerRadius(99)
    }
    
    @ViewBuilder
    private func tabButton(_ tab: TabBarItem) -> some View {
        Button {
            if !coordinator.path.isEmpty {
                coordinator.popToRoot()
            }
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tab
            }
        } label:  {
            ZStack {
                VStack(spacing:  4) {
                    tab.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(.white)
                    
                    Text(tab.label)
                        .font(.app(.Micro2))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 4)
            }
            .background(selectedTab == tab ? .white.opacity(0.2) : .clear)
            .cornerRadius(16)
        }
    }
}

enum TabBarItem:  Hashable {
    case home
    case navaAi
    case setting
    
    var image: Image {
        switch self {
        case .home:
            return Image(.home)
        case .navaAi:
            return Image(.navaAi)
        case .setting:
            return Image(.setting)
        }
    }
    
    var label: String {
        switch self {
        case .home:
            return "خانه"
        case .navaAi:
            return "نوا"
        case .setting:
            return "تنظیمات"
        }
    }
}

#Preview {
    CustomTabBar(selectedTab: .constant(.home))
        .environmentObject(Coordinator())
}
