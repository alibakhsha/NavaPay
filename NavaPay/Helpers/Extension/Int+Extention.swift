//
//  Int+Extention.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//



import Foundation
import SwiftUI

extension String {
    func toCurrencyFormat() -> String {
        // تبدیل String به Decimal برای پشتیبانی اعداد بزرگ
        guard let number = Decimal(string: self) else {
            return "\(self) ریال"
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.locale = Locale(identifier: "fa_IR")
        
        guard let formatted = formatter.string(from: number as NSDecimalNumber) else {
            return "\(self) ریال"
        }
        
        let persianFormatted = formatted.convertToPersianDigits()
        return "\(persianFormatted) ریال"
    }
    
    func toCurrencyFormatStyled() -> AttributedString {
        // تبدیل String به Decimal برای پشتیبانی اعداد بزرگ
        guard let number = Decimal(string: self) else {
            return AttributedString("\(self) ریال")
        }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.locale = Locale(identifier: "fa_IR")
        
        guard let formatted = formatter.string(from: number as NSDecimalNumber) else {
            return AttributedString("\(self) ریال")
        }
        
        let persianFormatted = formatted.convertToPersianDigits()
        
        var attributedString = AttributedString(persianFormatted)
        var currency = AttributedString(" ریال")
        
        currency.foregroundColor = .white
        currency.font = .custom("YekanBakh-Regular", size: 16)
        
        attributedString.append(currency)
        return attributedString
    }
    
    func convertToPersianDigits() -> String {
        let englishDigits = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
        let persianDigits = ["۰", "۱", "۲", "۳", "۴", "۵", "۶", "۷", "۸", "۹"]
        
        var result = self
        for (index, digit) in englishDigits.enumerated() {
            result = result.replacingOccurrences(of: digit, with: persianDigits[index])
        }
        return result
    }
}

extension Double {
    func toCurrencyFormat() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.maximumFractionDigits = 0
        
        guard let formatted = formatter.string(from: NSNumber(value: self)) else {
            return "\(Int(self)) ریال"
        }
        
        let persianFormatted = formatted.convertToPersianDigits()
        return "\(persianFormatted) ریال"
    }
}


extension Int {
    func toCurrencyFormat() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.locale = Locale(identifier: "fa_IR")
        
        guard let formatted = formatter.string(from: NSNumber(value:  self)) else {
            return "\(self) ریال"
        }
        
        let persianFormatted = formatted.convertToPersianDigits()
        return "\(persianFormatted) ریال"
    }
    
    func toCurrencyFormatStyled() -> AttributedString {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.locale = Locale(identifier: "fa_IR")
        
        guard let formatted = formatter.string(from: NSNumber(value: self)) else {
            return AttributedString("\(self) ریال")
        }
        
        let persianFormatted = formatted.convertToPersianDigits()
        
        var attributedString = AttributedString(persianFormatted)
        var currency = AttributedString(" ریال")
        
        currency.foregroundColor = . primary
        currency.font = .custom("YekanBakh-Regular", size: 16)
        
        attributedString.append(currency)
        return attributedString
    }
}
