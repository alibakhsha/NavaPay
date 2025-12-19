//
//  BillSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI
import Combine

struct BillSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel:  BillSheetViewModel
    @EnvironmentObject var voiceManager: VoiceRecognitionManager
    @FocusState private var isFocused: Bool
    
    @State private var cancellables = Set<AnyCancellable>()
    @State private var showErrorAlert = false
    @State private var errorAlertMessage = ""
    
    init(selectedCommand: VoiceCommand?  = nil) {
        _viewModel = StateObject(wrappedValue: BillSheetViewModel(initialCommand: selectedCommand))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VoiceButton(voiceManager:  voiceManager)
                .frame(height: 64)
                .padding(.bottom, 24)
            
            HStack {
                Image(.infoCircle)
                    .frame(width: 32, height: 32)
                Spacer()
                Text(viewModel.sheetTitle)
                    .font(.app(.Headline6))
                    .foregroundStyle(.primary1)
                    .padding(. bottom, 8)
                Spacer()
                Image(.backButton)
                    .frame(width: 24, height: 24)
                    .onTapGesture {
                        if viewModel.currentStep == . billType {
                            dismiss()
                        } else {
                            withAnimation {
                                viewModel.previousStep()
                                activateVoiceForCurrentStep()
                            }
                        }
                    }
            }
            .padding(.bottom, 16)
            
            switch viewModel.currentStep {
            case .billType:
                billTypeStepContent()
            case .phoneNumberOrBillId:
                phoneNumberOrBillIdContent()
            case .confirmation:
                confirmationContent()
            }
            
            Spacer()
            
            if viewModel.currentStep != .billType {
                HStack(spacing: 12) {
                    ButtonWidget(
                        label:  viewModel.buttonLabel,
                        type: viewModel.canProceed ? . primary : .danger,
                        onTap: {
                            if viewModel.canProceed {
                                withAnimation {
                                    if viewModel.currentStep == .confirmation {
                                        viewModel.submitBill()
                                    } else {
                                        viewModel.nextStep()
                                        activateVoiceForCurrentStep()
                                    }
                                }
                            }
                        }
                    )
                }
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
                status:  viewModel.paymentStatus,
                serviceTitle: viewModel.selectedBillType?.title ?? "سرویس قبض",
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
            if viewModel.currentStep == .phoneNumberOrBillId {
                activateVoiceForCurrentStep()
            }
        }
        .onDisappear {
            voiceManager.resetContext()
        }
    }
    
    private func activateVoiceForCurrentStep() {
        guard viewModel.currentStep == .phoneNumberOrBillId else {
            return
        }
        
        if viewModel.selectedBillType?.needsPhoneNumber == true {
            voiceManager.startFieldInput(for: .phoneNumber)
        } else {
            voiceManager.startFieldInput(for: .billId)
        }
    }
    
    private func setupVoiceFieldListener() {
        NotificationCenter.default.publisher(for: . voiceFieldInput)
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
                    errorAlertMessage = "خطا در دریافت اطلاعات از سرور.  لطفاً دوباره تلاش کنید."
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
                    }
                }
            }
            
        case FieldType.billId.rawValue:
            guard value.count >= 10 else {
                print("⚠️ Invalid bill ID:  \(value)")
                
                errorAlertMessage = "شناسه قبض نامعتبر است.\nشناسه باید حداقل ۱۰ رقم باشد."
                showErrorAlert = true
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    dismiss()
                }
                return
            }
            
            viewModel.billId = value
            print("✅ Bill ID set: \(value)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if viewModel.canProceed {
                    withAnimation {
                        viewModel.nextStep()
                    }
                }
            }
            
        default:
            break
        }
    }
}

extension BillSheet {
    @ViewBuilder
    func billTypeStepContent() -> some View {
        VStack(spacing: 16) {
            LazyVGrid(
                columns: [
                    GridItem(.fixed(68), spacing: 24),
                    GridItem(.fixed(68), spacing: 24),
                    GridItem(.fixed(68), spacing: 24),
                    GridItem(.fixed(68), spacing: 24),
                ],
                alignment: .leading,
                spacing: 24
            ) {
                ForEach(BillType.allCases, id: \.self) { billType in
                    BillTypeCard(
                        billType: billType,
                        isSelected:  viewModel.selectedBillType == billType,
                        onTap: {
                            withAnimation {
                                viewModel.selectedBillType = billType
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation {
                                        viewModel.nextStep()
                                        activateVoiceForCurrentStep()
                                    }
                                }
                            }
                        }
                    )
                }
            }
        }
    }
    
    @ViewBuilder
    func phoneNumberOrBillIdContent() -> some View {
        VStack(spacing: 16) {
            if viewModel.selectedBillType?.needsPhoneNumber == true {
                mobilePhoneContent()
            } else {
                billIdContent()
            }
        }
    }
    
    @ViewBuilder
    func mobilePhoneContent() -> some View {
        VStack(spacing:  0) {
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
                    .font(. app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 8)
            
            HStack(spacing: 0) {
                ChipButton(
                    label: "همراه اول",
                    isSelected:  viewModel.selectedOperator == . mci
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
        }
    }
    
    @ViewBuilder
    func billIdContent() -> some View {
        VStack(spacing: 16) {
            PersianNumberTextField(
                text: $viewModel.billId,
                isFocused: $isFocused,
                placeholder: "شناسه قبض را وارد کنید",
                label: "شناسه قبض"
            )
        }
    }
    
    @ViewBuilder
    func confirmationContent() -> some View {
        VStack(spacing: 8) {
            VStack(spacing: 8) {
                InfoRow(
                    title: "نوع قبض",
                    value: viewModel.selectedBillType?.rawValue ?? ""
                )
                
                if viewModel.selectedBillType?.needsPhoneNumber == true {
                    InfoRow(
                        title: "شماره موبایل",
                        value: viewModel.phoneNumber.convertToPersianDigits()
                    )
                    InfoRow(
                        title: "اپراتور",
                        value: viewModel.selectedOperator.rawValue
                    )
                } else {
                    InfoRow(
                        title: "شناسه قبض",
                        value: viewModel.billId.convertToPersianDigits()
                    )
                }
                
                Divider()
                    .padding(.vertical, 8)
                
                HStack {
                    Text("مبلغ قابل پرداخت:")
                        .font(.app(.Sub2))
                        .foregroundStyle(.primary1)
                    Spacer()
                    Text(viewModel.billAmount.toCurrencyFormat())
                        .font(.app(. Headline5))
                        .foregroundStyle(.secondary1)
                }
            }
            .padding(16)
            .background(Color(hex: "#F9FAFF"))
            .cornerRadius(12)
        }
    }
}

struct BillTypeCard:  View {
    let billType:  BillType
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? billType.color.opacity(0.15) : Color(hex: "#F9FAFF"))
                .frame(width: UIScreen.screenWidth / 6.33, height: UIScreen.screenHeight / 12.52)
                .overlay {
                    Image(billType.icon)
                        .frame(width: 32, height: 32)
                        .foregroundStyle(isSelected ? billType.color : . primary1.opacity(0.4))
                }
                .overlay(
                    RoundedRectangle(cornerRadius:  16)
                        .stroke(isSelected ? billType.color : Color.clear, lineWidth: 2)
                )
                .padding(.bottom, 4)
            
            Text(billType.label)
                .font(.app(. Sub1))
                .foregroundStyle(isSelected ? . primary1 : .primary1.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: UIScreen.screenWidth / 6.33, maxHeight: UIScreen.screenHeight / 6.98, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}

struct PersianNumberTextField: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    let placeholder: String
    let label:  String
    
    @State private var displayText:  String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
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
                    .onChange(of: text) { _, newValue in
                        let filtered = newValue.filter { "0123456789".contains($0) }
                        text = filtered
                        displayText = filtered.convertToPersianDigits()
                    }
                    .padding()
                
                HStack {
                    Text(displayText.isEmpty ? placeholder : displayText)
                        .foregroundColor(displayText.isEmpty ? .gray : Color(hex: "#000000"))
                        .font(. app(.Sub1))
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
                        isFocused ? Color(hex: "#2566ED") : Color.gray.opacity(0.3),
                        lineWidth: 1
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
        }
    }
}

#Preview {
    BillSheet()
        .environmentObject(VoiceRecognitionManager())
}
