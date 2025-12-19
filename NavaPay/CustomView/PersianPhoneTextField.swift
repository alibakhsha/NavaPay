//
//  PersianPhoneTextField.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

struct PersianPhoneTextField: View {
    @Binding var text: String
    @State private var displayText: String = ""
    @State private var isValid: Bool = true
    @FocusState.Binding var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("شماره موبایل:")
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
            
            ZStack {
                TextField("", text: $text)
                    .keyboardType(.numberPad)
                    .focused($isFocused)
                    .font(.app(.Sub1))
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    .multilineTextAlignment(.center)
                    .onChange(of: text) { oldValue, newValue in
                        let filtered = formatPhoneNumber(newValue)
                        text = filtered
                        displayText = convertToPersianDisplay(filtered)
                        validatePhoneNumber()
                    }
                    .onChange(of: isFocused) { oldValue, newValue in
                        if !newValue {
                            validatePhoneNumber()
                        }
                    }
                    .padding()
                
                HStack(spacing: 0) {
                    Text(displayText.isEmpty ? "۰۹XX XXX XXXX" : displayText)
                        .foregroundColor(displayText.isEmpty ? .gray : Color(hex: "#000000"))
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
                Text("شماره تلفن اشتباه است")
                    .font(.app(.Micro1))
                    .foregroundColor(.red)
                    .transition(.opacity)
            }
        }
        .onAppear {
            displayText = convertToPersianDisplay(text)
        }
    }
    
    func validatePhoneNumber() {
        if text.isEmpty {
            isValid = true
        } else if text.count >= 2 {
            isValid = text.hasPrefix("09")
        } else if text.count == 1 {
            isValid = text.hasPrefix("0")
        } else {
            isValid = false
        }
    }
    
    func formatPhoneNumber(_ input: String) -> String {
        let digitsOnly = input.filter { "0123456789".contains($0) }
        let limited = String(digitsOnly.prefix(11))
        
        return limited
    }
    
    func convertToPersianDisplay(_ input: String) -> String {
        var formatted = ""
        
        for (index, char) in input.enumerated() {
            if index == 4 || index == 7 {
                formatted += " "
            }
            formatted += convertToPersianDigit(char)
        }
        
        return formatted
    }
    
    func convertToPersianDigit(_ char: Character) -> String {
        let englishToPersian = ["0": "۰", "1": "۱", "2": "۲", "3": "۳", "4": "۴",
                               "5": "۵", "6": "۶", "7": "۷", "8": "۸", "9": "۹"]
        
        return englishToPersian[String(char)] ?? String(char)
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var phoneNumber = ""
        @FocusState private var isFocused: Bool
        
        var body: some View {
            PersianPhoneTextField(
                text: $phoneNumber,
                isFocused: $isFocused
            )
            .padding()
        }
    }
    
    return PreviewWrapper()
}
