//
//  ChargeSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI
import Combine

enum ChargeStep:  Int, CaseIterable {
    case phoneNumber = 1
    case amount = 2
    
    var title: String {
        switch self {
        case .phoneNumber:  return "شماره موبایل"
        case .amount: return "مبلغ شارژ"
        }
    }
}

struct ChargeSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ChargeSheetViewModel()
    @EnvironmentObject var voiceManager: VoiceRecognitionManager
    @FocusState private var isFocused: Bool
    
    @StateObject private var audioPlayer = AudioPlayerManager()
    
    @State private var cancellables = Set<AnyCancellable>()
    @State private var shouldAutoSubmit = false
    @State private var showErrorAlert = false
    @State private var errorAlertMessage = ""
    @State private var isPaymentButtonEnabled = false
    
    var body: some View {
        VStack(spacing: 0) {
            VoiceButton(voiceManager: voiceManager)
                .frame(height: 64)
                .padding(.bottom, 24)
            
            HStack {
                Image(.infoCircle)
                    .frame(width: 32, height: 32)
                Spacer()
                Text("شارژ موبایل")
                    .font(.app(.Headline6))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
                Spacer()
                Image(.backButton)
                    .frame(width: 24, height: 24)
                    .onTapGesture {
                        if viewModel.currentStep == .phoneNumber {
                            dismiss()
                        } else {
                            withAnimation {
                                viewModel.previousStep()
                                isPaymentButtonEnabled = true
                            }
                        }
                    }
            }
            .padding(.bottom, 16)
            
            switch viewModel.currentStep {
            case .phoneNumber:
                phoneNumberStepContent()
            case .amount:
                amountStepContent()
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                ButtonWidget(
                    label: viewModel.currentStep == .amount ? "پرداخت" : "تایید",
                    type: (viewModel.canProceed && isPaymentButtonEnabled) ? .primary : .danger,
                    onTap: {
                        if viewModel.canProceed && isPaymentButtonEnabled {
                            withAnimation {
                                if viewModel.currentStep == .amount {
                                    viewModel.submitCharge()
                                } else {
                                    viewModel.nextStep()
                                }
                            }
                        }
                    }
                )
                .disabled(!isPaymentButtonEnabled)
            }
        }
        .padding(.vertical, 64)
        .padding(.horizontal, 24)
        .background(.bg)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = false
        }
        .sheet(isPresented: $viewModel.showPaymentStatus) {
            PaymentStatusView(
                status: viewModel.paymentStatus,
                serviceTitle: "شارژ",
                transactionDetails: viewModel.getTransactionDetails(),
                transactionId: "۵۴۶۶۴۶۰۵۸",
                date: "جمعه، ۲۱ آذر ۱۴۰۳"
            )
            .environmentObject(voiceManager)
        }
        .alert("خطا در دریافت اطلاعات", isPresented: $showErrorAlert) {
            Button("باشه", role: .cancel) {
                dismiss()
            }
        } message: {
            Text(errorAlertMessage)
        }
        .onAppear {
            audioPlayer.voiceManager = voiceManager
            setupVoiceFieldListener()
            setupVoiceErrorListener()
            voiceManager.startFieldInput(for: .phoneNumber)
        }
        .onDisappear {
            voiceManager.resetContext()
            audioPlayer.stopAudio()
        }
        .onChange(of: viewModel.currentStep) { oldStep, newStep in
            if newStep == .amount && oldStep != .amount {
                isPaymentButtonEnabled = false
                playPaymentAmountPrompt()
            } else if newStep == .phoneNumber {
                isPaymentButtonEnabled = true
            }
        }
    }
    
    private func playPaymentAmountPrompt() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            audioPlayer.playWelcomeSound(fileName: "paymentAmount", fileExtension: "mp3")
            
            voiceManager.startFieldInput(for: .amount)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                isPaymentButtonEnabled = true
            }
        }
    }
    
    private func setupVoiceFieldListener() {
        NotificationCenter.default.publisher(for: .voiceFieldInput)
            .compactMap { $0.userInfo }
            .sink { userInfo in
                guard let fieldTypeString = userInfo["fieldType"] as? String,
                      let value = userInfo["value"] as? String else {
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
                    errorAlertMessage = "خطا در دریافت اطلاعات از سرور. لطفاً دوباره تلاش کنید."
                    showErrorAlert = true
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleVoiceInput(fieldType: String, value: String) {
        print("🎯 Handling voice input - Field: \(fieldType), Value: \(value)")
        
        switch fieldType {
        case FieldType.phoneNumber.rawValue:
            guard value.count == 11, value.hasPrefix("09") else {
                print("⚠️ Invalid phone number: \(value)")
                
                errorAlertMessage = "شماره موبایل نامعتبر است.\nشماره باید ۱۱ رقم و با ۰۹ شروع شود."
                showErrorAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
                return
            }
            
            viewModel.phoneNumber = value
            viewModel.updatePhoneNumber(value)
            print("✅ Phone number set: \(value)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if viewModel.canProceed {
                    withAnimation {
                        viewModel.nextStep()
                        shouldAutoSubmit = true
                    }
                }
            }
            
        case FieldType.amount.rawValue:
            let cleanValue = value.replacingOccurrences(of: ",", with: "")
                                  .replacingOccurrences(of: " ", with: "")
            
            guard let amount = Int(cleanValue), amount > 0 else {
                print("⚠️ Invalid amount: \(cleanValue)")
                
                errorAlertMessage = "مبلغ وارد شده نامعتبر است."
                showErrorAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
                return
            }
            
            viewModel.selectedAmount = amount
            print("✅ Amount set: \(amount)")
            
            if shouldAutoSubmit && viewModel.currentStep == .amount {
                DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                    if isPaymentButtonEnabled {
                        print("🚀 Auto-submitting payment...")
                        viewModel.submitCharge()
                    }
                }
            }
            
        default:
            break
        }
    }
}

extension ChargeSheet {
    @ViewBuilder
    func phoneNumberStepContent() -> some View {
        VStack(spacing: 0) {
            PersianPhoneTextField(
                text: $viewModel.phoneNumber,
                isFocused: $isFocused
            )
            .onChange(of: viewModel.phoneNumber) { _, newValue in
                viewModel.updatePhoneNumber(newValue)
            }
            .padding(.bottom, 24)
            
            HStack {
                Text("اپراتور")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 8)
            
            HStack(spacing: 0) {
                ChipButton(
                    label: "همراه اول",
                    isSelected: viewModel.selectedOperator == .mci
                )
                Spacer()
                ChipButton(
                    label: "ایرانسل",
                    isSelected: viewModel.selectedOperator == .irancell
                )
                Spacer()
                ChipButton(
                    label: "رایتل",
                    isSelected: viewModel.selectedOperator == .rightel
                )
            }
            .padding(.bottom, 24)
            
            HStack {
                Text("عملیات قبلی")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
                Spacer()
            }
            
            HStack {
                Text("شماره موبایل")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
                Text("09019999999".convertToPersianDigits())
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.secondary1, lineWidth: 1)
            )
        }
    }
    
    @ViewBuilder
    func amountStepContent() -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("مبلغ شارژ (ریال):")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 16)
            
            PersianPriceTextField(
                amount: $viewModel.selectedAmount,
                isFocused: $isFocused
            )
            .padding(.bottom, 24)
        }
    }
}

struct ChipButton: View {
    let label: String
    let isSelected: Bool
    
    init(label: String, isSelected: Bool = false) {
        self.label = label
        self.isSelected = isSelected
    }
    
    private var operatorColor: Color {
        switch label {
        case "رایتل":
            return Color(hex: "#7F2676")
        case "همراه اول":
            return Color(hex: "#7CC5CB")
        case "ایرانسل":
            return Color(hex: "#DDC026")
        default:
            return .primary1
        }
    }
    
    private var icon: Image {
        switch label {
        case "رایتل":
            return Image(.rightel1)
        case "همراه اول":
            return Image(.mci1)
        case "ایرانسل":
            return Image(.iransell1)
        default:
            return Image(.majesticonsSimCardLine)
        }
    }
    
    var body: some View {
        HStack(spacing: 8) {
            if isSelected {
                icon
                    .frame(width: 24, height: 24)
                    .foregroundStyle(operatorColor)
            } else {
                Image(.majesticonsSimCardLine)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color.primary1.opacity(0.2))
            }
            
            Text(label)
                .font(.app(.Sub2))
                .foregroundStyle(isSelected ? .primary1 : .primary1.opacity(0.2))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(isSelected ? operatorColor.opacity(0.1) : Color.primary1.opacity(0.0))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? operatorColor : Color.primary1.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview {
    ChargeSheet()
        .environmentObject(VoiceRecognitionManager())
}
