//
//  NavaPayApp.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

@main
struct NavaPayApp: App {
    
    init() {
        UIView.appearance().semanticContentAttribute = .forceRightToLeft
    }
    
    var body: some Scene {
        WindowGroup {
            SplashScreen()
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}
