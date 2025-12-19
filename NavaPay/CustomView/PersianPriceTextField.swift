//
//  PersianPriceTextField.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

struct PersianPriceTextField:  View {
    @Binding var amount:  Int?
    @State private var text: String = ""
    @State private var displayText: String = ""
    @FocusState.Binding var isFocused: Bool
    
    let placeholder: String
    
    init(
        amount: Binding<Int?>,
        isFocused: FocusState<Bool>.Binding,
        placeholder: String = "مبلغ مورد نظر را وارد کنید"
    ) {
        self._amount = amount
        self._isFocused = isFocused
        self.placeholder = placeholder
    }
    
    var body: some View {
        VStack(alignment:  .leading, spacing: 8) {
            ZStack {
                TextField("", text: $text)
                    .keyboardType(. numberPad)
                    .focused($isFocused)
                    .font(.app(.Sub1))
                    .foregroundStyle(.clear)
                    .tint(.clear)
                    . multilineTextAlignment(.center)
                    .onChange(of: text) { oldValue, newValue in
                        let filtered = filterDigits(newValue)
                        text = filtered
                        amount = Int(filtered)
                        displayText = formatToPersianCurrency(filtered)
                    }
                    // ✅ گوش دادن به تغییرات amount از بیرون (Voice Input)
                    .onChange(of: amount) { oldValue, newValue in
                        if let newAmount = newValue {
                            // ✅ فقط اگر مقدار جدید با text فعلی متفاوت باشد، آپدیت کن
                            let newText = "\(newAmount)"
                            if text != newText {
                                print("📝 Amount changed from outside: \(newAmount)")
                                text = newText
                                displayText = formatToPersianCurrency(newText)
                            }
                        } else {
                            // ✅ اگر amount به nil تبدیل شد
                            text = ""
                            displayText = ""
                        }
                    }
                    .padding()
                
                HStack(spacing: 0) {
                    Text(displayText.isEmpty ? placeholder :  displayText)
                        .foregroundColor(displayText.isEmpty ?  .gray : Color(hex: "#000000"))
                        .font(.app(.Sub1))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .center)
                .allowsHitTesting(false)
            }
            . background(Color(hex: "#F9FAFF"))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isFocused ? Color(hex: "#2566ED") : Color.gray.opacity(0.3),
                        lineWidth: 1
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            .environment(\.layoutDirection, .leftToRight)
            
            if let amount = amount, amount > 0 {
                let tomanAmount = amount / 10
                Text(convertNumberToWords(tomanAmount) + " تومان")
                    .font(.app(.Sub2))
                    .foregroundColor(.secondary1)
                    . transition(.opacity)
                    . animation(.easeInOut, value: amount)
            }
        }
        .onAppear {
            if let amount = amount {
                text = "\(amount)"
                displayText = formatToPersianCurrency("\(amount)")
            }
        }
    }
    
    func filterDigits(_ input: String) -> String {
        return input.filter { "0123456789".contains($0) }
    }
    
    func formatToPersianCurrency(_ input: String) -> String {
        guard !input.isEmpty, let number = Int(input) else { return "" }
        
        let formatter = NumberFormatter()
        formatter.numberStyle = . decimal
        formatter.groupingSeparator = ","
        
        guard let formatted = formatter.string(from: NSNumber(value: number)) else { return "" }
        
        return convertToPersianDigits(formatted)
    }
    
    func convertToPersianDigits(_ input: String) -> String {
        let englishToPersian = [
            "0": "۰", "1": "۱", "2": "۲", "3": "۳", "4":  "۴",
            "5": "۵", "6":  "۶", "7": "۷", "8": "۸", "9": "۹"
        ]
        
        var result = input
        for (english, persian) in englishToPersian {
            result = result.replacingOccurrences(of: english, with: persian)
        }
        
        return result
    }
    
    func convertNumberToWords(_ number: Int) -> String {
        if number == 0 { return "صفر" }
        
        let ones = ["", "یک", "دو", "سه", "چهار", "پنج", "شش", "هفت", "هشت", "نه"]
        let tens = ["", "", "بیست", "سی", "چهل", "پنجاه", "شصت", "هفتاد", "هشتاد", "نود"]
        let hundreds = ["", "یکصد", "دویست", "سیصد", "چهارصد", "پانصد", "ششصد", "هفتصد", "هشتصد", "نهصد"]
        let teens = ["ده", "یازده", "دوازده", "سیزده", "چهارده", "پانزده", "شانزده", "هفده", "هجده", "نوزده"]
        
        var result = ""
        var num = number
        
        if num >= 1_000_000_000 {
            let billions = num / 1_000_000_000
            result += convertNumberToWords(billions) + " میلیارد"
            num %= 1_000_000_000
            if num > 0 { result += " و " }
        }
        
        if num >= 1_000_000 {
            let millions = num / 1_000_000
            result += convertNumberToWords(millions) + " میلیون"
            num %= 1_000_000
            if num > 0 { result += " و " }
        }
        
        if num >= 1000 {
            let thousands = num / 1000
            result += convertNumberToWords(thousands) + " هزار"
            num %= 1000
            if num > 0 { result += " و " }
        }
        
        if num >= 100 {
            result += hundreds[num / 100]
            num %= 100
            if num > 0 { result += " و " }
        }
        
        if num >= 20 {
            result += tens[num / 10]
            num %= 10
            if num > 0 { result += " و " }
        } else if num >= 10 {
            result += teens[num - 10]
            num = 0
        }
        
        if num > 0 {
            result += ones[num]
        }
        
        return result
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var amount: Int? = nil
        @FocusState private var isFocused: Bool
        
        var body: some View {
            VStack(spacing:  24) {
                PersianPriceTextField(
                    amount: $amount,
                    isFocused: $isFocused
                )
                
                if let amount = amount {
                    Text("ریال:  \(amount)")
                        . font(.caption)
                    Text("تومان: \(amount / 10)")
                        . font(.caption)
                }
                
                HStack(spacing: 16) {
                    Button("پاک کردن") {
                        amount = nil
                    }
                    
                    // ✅ تست Voice Input
                    Button("شبیه‌سازی Voice (25000)") {
                        amount = 25000
                    }
                    . buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
    }
    
    return PreviewWrapper()
}
