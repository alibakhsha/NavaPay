//
//  OnboardingData.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import Foundation
import SwiftUI

enum OnboardingData: Int, CaseIterable, Identifiable {
    
    case firstPage = 1
    case secondPage = 2
    case thirdPage = 3
    
    var id: Int {
        return self.rawValue
    }
    
    var image: Image {
        switch self {
        case .firstPage:
            return Image(.splsh3)
        case .secondPage:
            return Image(.splsh2)
        case .thirdPage:
            return Image(.splsh1)
        }
    }
    
    var mainText: String {
        switch self {
        case .firstPage:
            return "امن و قابل کنترل"
        case .secondPage:
            return "فقط با صدا"
        case . thirdPage:
            return "همچی ساده تره"
        }
    }
    
    var bodyText: String {
        switch self {
        case .firstPage:
            return "قبض و انتقال وجه بدون منوهای شلوغ و گیج‌کننده"
        case .secondPage:
            return "کافیه صحبت کنی\nNavaPay مرحله به مرحله راهنمایی ات میکنه"
        case .thirdPage:
            
            return "تأیید با Face ID \nبازگشت یا لغو در هر مرحله"
        }
    }
    
    func next() -> Self {
        let all = Self.allCases
        guard let currentIndex = all.firstIndex(of: self) else { return self }
        let nextIndex = all.index(after: currentIndex)
        return all[nextIndex == all.endIndex ? currentIndex : nextIndex]
    }
    
    func back() -> Self {
        let all = Self.allCases
        guard let currentIndex = all.firstIndex(of: self) else { return self }
        let prevIndex = all.index(before: currentIndex)
        return currentIndex == all.startIndex ? self : all[prevIndex]
    }
}
