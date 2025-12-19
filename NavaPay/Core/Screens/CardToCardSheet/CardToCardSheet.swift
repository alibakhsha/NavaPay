//
//  CardToCardSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI
import Combine

struct CardToCardSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CardToCardSheetViewModel()
    @EnvironmentObject var voiceManager: VoiceRecognitionManager
    @FocusState private var isFocused: Bool
    
    @State private var cancellables = Set<AnyCancellable>()
    @State private var shouldAutoSubmit = false
    
    @State private var showErrorAlert = false
    @State private var errorAlertMessage = ""
    
    var body: some View {
        VStack(spacing: 0) {
            VoiceButton(voiceManager: voiceManager)
                .frame(height: 64)
                .padding(.bottom, 24)
            
            HStack {
                Image(. infoCircle)
                    .frame(width: 32, height: 32)
                Spacer()
                Text("کارت به کارت")
                    . font(.app(. Headline6))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
                Spacer()
                Image(.backButton)
                    .frame(width: 24, height: 24)
                    .onTapGesture {
                        if viewModel.currentStep == .cardNumber {
                            dismiss()
                        } else {
                            withAnimation {
                                viewModel.previousStep()
                            }
                        }
                    }
            }
            .padding(.bottom, 16)
            
            switch viewModel.currentStep {
            case .cardNumber:
                cardNumberStepContent()
            case .amount:
                amountStepContent()
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                ButtonWidget(
                    label: viewModel.currentStep == .amount ? "پرداخت" : "تایید",
                    type: viewModel.canProceed ? .primary : .danger,
                    onTap: {
                        if viewModel.canProceed {
                            withAnimation {
                                if viewModel.currentStep == .amount {
                                    viewModel.submitTransfer()
                                } else {
                                    viewModel.nextStep()
                                    voiceManager.startFieldInput(for: .amount)
                                }
                            }
                        }
                    }
                )
            }
        }
        .padding(. vertical, 64)
        .padding(.horizontal, 24)
        .background(. bg)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = false
        }
        .sheet(isPresented: $viewModel.showPaymentStatus) {
            PaymentStatusView(
                status: viewModel.paymentStatus,
                serviceTitle: "کارت به کارت",
                transactionDetails: viewModel.getTransactionDetails(),
                transactionId: "۵۴۶۶۴۶۰۵۸",
                date: "جمعه، ۲۱ آذر ۱۴۰۳"
            )
        }
        .alert("خطا در دریافت اطلاعات", isPresented: $showErrorAlert) {
            Button("باشه", role: .cancel) {
                dismiss()
            }
        } message: {
            Text(errorAlertMessage)
        }
        .onAppear {
            setupVoiceFieldListener()
            setupVoiceErrorListener()
            voiceManager.startFieldInput(for: .cardNumber)
        }
        .onDisappear {
            voiceManager.resetContext()
        }
    }
    
    private func setupVoiceFieldListener() {
        NotificationCenter.default.publisher(for: . voiceFieldInput)
            .compactMap { $0.userInfo }
            .sink { userInfo in
                guard let fieldTypeString = userInfo["fieldType"] as? String,
                      let value = userInfo["value"] as?  String else {
                    return
                }
                
                DispatchQueue.main.async {
                    handleVoiceInput(fieldType: fieldTypeString, value: value)
                }
            }
            .store(in: &cancellables)
    }
    
    private func setupVoiceErrorListener() {
        NotificationCenter.default.publisher(for: .voiceFieldInputError)
            .sink { notification in
                DispatchQueue.main.async {
                    print("❌ Voice field input error detected, dismissing sheet")
                    
                    errorAlertMessage = "خطا در دریافت اطلاعات از سرور.  لطفاً دوباره تلاش کنید."
                    showErrorAlert = true
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleVoiceInput(fieldType: String, value: String) {
        print("🎯 Handling voice input - Field: \(fieldType), Value: \(value)")
        
        switch fieldType {
        case FieldType.cardNumber.rawValue:
            let cleanValue = value.replacingOccurrences(of: " ", with:  "")
                                  .replacingOccurrences(of: "-", with: "")
            
            guard cleanValue.count == 16 else {
                print("⚠️ Invalid card number length: \(cleanValue.count)")
                
                errorAlertMessage = "شماره کارت باید ۱۶ رقم باشد.\nشماره دریافت شده: \(cleanValue.count) رقم"
                showErrorAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
                return
            }
            
            viewModel.cardNumber = cleanValue
            print("✅ Card number set:  \(cleanValue)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if viewModel.canProceed {
                    withAnimation {
                        viewModel.nextStep()
                        voiceManager.startFieldInput(for: .amount)
                        shouldAutoSubmit = true
                    }
                }
            }
            
        case FieldType.amount.rawValue:
            let cleanValue = value.replacingOccurrences(of: ",", with: "")
                                  .replacingOccurrences(of: " ", with: "")
            
            guard let amount = Int(cleanValue), amount > 0 else {
                print("⚠️ Invalid amount: \(cleanValue)")
                
                errorAlertMessage = "مبلغ وارد شده نامعتبر است.\nلطفاً یک عدد صحیح وارد کنید."
                showErrorAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
                return
            }
            
            viewModel.selectedAmount = amount
            print("✅ Amount set: \(amount)")
            
            if shouldAutoSubmit && viewModel.currentStep == .amount {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    print("🚀 Auto-submitting payment...")
                    viewModel.submitTransfer()
                }
            }
            
        default:
            break
        }
    }
}

// MARK: - Step Contents
extension CardToCardSheet {
    @ViewBuilder
    func cardNumberStepContent() -> some View {
        VStack(spacing: 0) {
            PersianCardNumberTextField(
                text: $viewModel.cardNumber,
                isFocused: $isFocused
            )
            .padding(.bottom, 24)
            
            HStack {
                Text("تراکنش‌های قبلی")
                    . font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                    .padding(. bottom, 8)
                Spacer()
            }
            
            VStack(spacing: 12) {
                RecentCardRow(cardNumber: "6037991234567890")
                RecentCardRow(cardNumber: "6219861234567890")
            }
        }
    }
    
    @ViewBuilder
    func amountStepContent() -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("مبلغ انتقال (ریال):")
                    .font(.app(.Sub1))
                    . foregroundStyle(.primary1)
                Spacer()
            }
            . padding(.bottom, 16)
            
            PersianPriceTextField(
                amount: $viewModel.selectedAmount,
                isFocused: $isFocused
            )
            .padding(.bottom, 24)
        }
    }
}

// MARK: - Recent Card Row
struct RecentCardRow: View {
    let cardNumber: String
    
    private var formattedCard: String {
        var formatted = ""
        for (index, char) in cardNumber.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted += convertToPersianDigit(char)
        }
        return formatted
    }
    
    private func convertToPersianDigit(_ char: Character) -> String {
        let englishToPersian = ["0":  "۰", "1": "۱", "2": "۲", "3": "۳", "4": "۴",
                               "5": "۵", "6": "۶", "7": "۷", "8":  "۸", "9": "۹"]
        return englishToPersian[String(char)] ?? String(char)
    }
    
    var body: some View {
        HStack {
            Image(systemName: "creditcard")
                .foregroundStyle(.secondary1)
            
            Text(formattedCard)
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
            
            Spacer()
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 24)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(. secondary1, lineWidth: 1)
        )
    }
}

#Preview {
    CardToCardSheet()
        .environmentObject(VoiceRecognitionManager())
}
