//
//  PersianCardNumberTextField.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

struct PersianCardNumberTextField: View {
    @Binding var text: String
    @State private var displayText: String = ""
    @State private var isValid: Bool = true
    @FocusState.Binding var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("شماره کارت:")
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
            
            ZStack(alignment: .center) {
                TextField("", text: $text)
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .font(.app(.Sub1))
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .multilineTextAlignment(.center)
                    .onChange(of: text) { oldValue, newValue in
                        let filtered = formatCardNumber(newValue)
                        text = filtered
                        displayText = convertToPersianCardDisplay(filtered)
                        validateCardNumber()
                    }
                    . onChange(of: isFocused) { oldValue, newValue in
                        if !newValue {
                            validateCardNumber()
                        }
                    }
                    .padding()
                
                HStack(spacing: 0) {
                    Text(displayText.isEmpty ? "---- ---- ---- ----" : displayText)
                        . foregroundColor(displayText.isEmpty ? .gray : Color(hex: "#000000"))
                        .font(.app(.Sub1))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .center)
                .allowsHitTesting(false)
            }
            .background(Color(hex: "#F9FAFF"))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        !isValid ? Color.red : (isFocused ? Color(hex: "#2566ED") : Color.gray.opacity(0.3)),
                        lineWidth: 1
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            .animation(.easeInOut(duration: 0.2), value: isValid)
            .environment(\.layoutDirection, .leftToRight)
            
            if !isValid {
                Text("شماره کارت اشتباه است")
                    .font(.app(.Micro1))
                    .foregroundColor(.red)
                    .transition(.opacity)
            }
        }
    }
    
    func validateCardNumber() {
        if text.isEmpty {
            isValid = true
        } else {
            isValid = text.count == 16
        }
    }
    
    func formatCardNumber(_ input: String) -> String {
        let digitsOnly = input.filter { "0123456789".contains($0) }
        let limited = String(digitsOnly.prefix(16))
        return limited
    }
    
    func convertToPersianCardDisplay(_ input: String) -> String {
        var formatted = ""
        
        for (index, char) in input.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted += convertToPersianDigit(char)
        }
        
        return formatted
    }
    
    func convertToPersianDigit(_ char: Character) -> String {
        let englishToPersian = ["0":  "۰", "1": "۱", "2": "۲", "3": "۳", "4": "۴",
                               "5": "۵", "6": "۶", "7": "۷", "8": "۸", "9": "۹"]
        
        return englishToPersian[String(char)] ?? String(char)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var cardNumber:  String = ""
        @FocusState private var isFocused: Bool
        
        var body: some View {
            VStack {
                PersianCardNumberTextField(
                    text: $cardNumber,
                    isFocused:  $isFocused
                )
                
                Text("شماره کارت:  \(cardNumber)")
                    .font(.caption)
            }
            .padding()
        }
    }
    
    return PreviewWrapper()
}
