//
//  Font+Extension.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import Foundation
import SwiftUI

enum AppFont {
    case Title1
    case Title2
    
    case Headline1
    case Headline2
    case Headline3
    case Headline4
    case Headline5
    case Headline6
    
    case Sub1
    case Sub2
    case Sub3
    case Sub4
    case Micro1
    case Micro2
}

extension Font {
    static func app(_ style: AppFont) -> Font {
        switch style {
        case .Title1:
            return .custom("YekanBakh-Bold", size: 32)
        case .Title2:
            return .custom("YekanBakh-SemiBold", size: 32)
            
        case .Headline1:
            return .custom("YekanBakh-Bold", size:  24)
        case .Headline2:
            return .custom("YekanBakh-Bold", size: 20)
        case .Headline3:
            return .custom("YekanBakh-Regular", size: 20)
        case .Headline4:
            return .custom("YekanBakh-SemiBold", size: 16)
        case .Headline5:
            return .custom("YekanBakh-SemiBold", size: 18)
        case .Headline6:
            return .custom("YekanBakh-Bold", size: 16)
            
        case .Sub1:
            return .custom("YekanBakh-Regular", size: 18)
        case .Sub2:
            return .custom("YekanBakh-Regular", size: 16)
        case .Sub3:
            return .custom("YekanBakh-Bold", size: 14)
        case .Sub4:
            return .custom("YekanBakh-Regular", size: 18)
            
        case .Micro1:
            return .custom("YekanBakh-Light", size: 12)
        case .Micro2:
            return .custom("YekanBakh-SemiBold", size: 12)
        }
    }
}
