//
//  SettingScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

struct SettingScreen: View {
    var body: some View {
        ZStack{
            Color.bg
                .ignoresSafeArea()
            Text("میرسیم خدمتتون!")
                .font(.app(.Headline1))
                .foregroundStyle(.primary1)
        }
    }
}

#Preview {
    SettingScreen()
}
