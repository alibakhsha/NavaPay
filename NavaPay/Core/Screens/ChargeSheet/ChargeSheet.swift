//
//  ChargeSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


//
//  ChargeSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

enum ChargeStep: Int, CaseIterable {
    case phoneNumber = 1
    case amount = 2
    
    var title:  String {
        switch self {
        case .phoneNumber: return "شماره موبایل"
        case .amount: return "مبلغ شارژ"
        }
    }
}

struct ChargeSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ChargeSheetViewModel()
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            
            
            HStack {
                HStack {
                    LottieView(animationName: "VoiceVisualization", color: .white)
                        .padding(. trailing, 8)
                    Image(.mic)
                        .frame(width: 32, height:  32)
                        .foregroundStyle(.secondary1)
                }
                .padding(.horizontal, 24)
                .background(Color.secondary1)
                .cornerRadius(24)
                .shadow(color: .primary1.opacity(0.1), radius: 10, x: 0, y: 4)
            }
            .frame(height: 64)
            .padding(.bottom, 48)
            
            HStack{
                Image(.infoCircle)
                    .frame(width: 32, height: 32)
                Spacer()
                Text("شارژ موبایل")
                    . font(.app(.Headline6))
                    .foregroundStyle(. primary1)
                    .padding(.bottom, 8)
                Spacer()
                Image(. backButton)
                    .frame(width: 24, height:  24)
                    .onTapGesture {
                        if viewModel.currentStep == .phoneNumber {
                            dismiss()
                        } else {
                            withAnimation {
                                viewModel.previousStep()
                            }
                        }
                    }
            }
            .padding(.bottom, 16)
            
            // Content based on current step
            switch viewModel.currentStep {
            case . phoneNumber:
                phoneNumberStepContent()
            case .amount:
                amountStepContent()
            }
            
            Spacer()
            
            // Navigation Buttons
            HStack(spacing: 12) {
                ButtonWidget(
                    label: viewModel.currentStep == .amount ? "پرداخت" : "تایید",
                    type:  viewModel.canProceed ?  .primary : .danger,
                    onTap: {
                        if viewModel.canProceed {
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
            }
        }
        .padding(.vertical,64)
        .padding(.horizontal,24)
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
        }
    }
}

// MARK: - Step Contents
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
            .padding(. bottom, 24)
            
            HStack {
                Text("اپراتور")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 8)
            
            HStack(spacing: 0) {
                ChipButton(
                    label:  "همراه اول",
                    isSelected: viewModel.selectedOperator == .mci
                )
                Spacer()
                ChipButton(
                    label: "ایرانسل",
                    isSelected: viewModel.selectedOperator == .irancell
                )
                Spacer()
                ChipButton(
                    label:  "رایتل",
                    isSelected: viewModel.selectedOperator == .rightel
                )
            }
            .padding(.bottom, 24)
            
            HStack{
                Text("عملیات قبلی")
                    .font(. app(.Sub1))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
                Spacer()
            }
            
            HStack{
                Text("شماره موبایل")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
                Text("09019999999".convertToPersianDigits())
                    .font(.app(. Sub1))
                    .foregroundStyle(.primary1)
            }
            .padding(.vertical, 16)
            .padding(. horizontal, 24)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(. secondary1, lineWidth: 1)
            )
        }
    }
    
    @ViewBuilder
    func amountStepContent() -> some View {
        VStack(spacing: 0) {
            HStack {
                Text("مبلغ شارژ (ریال):")
                    .font(.app(.Sub1))
                    . foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 16)
            
            PersianPriceTextField(
                amount: $viewModel.selectedAmount,
                isFocused:  $isFocused
            )
            .padding(.bottom, 24)
        }
    }
}

// MARK:  - Step Indicator Component
struct StepIndicator: View {
    let currentStep: ChargeStep
    let totalSteps: Int
    
    var body: some View {
        HStack(spacing:  8) {
            ForEach(1...totalSteps, id: \.self) { step in
                HStack(spacing:  4) {
                    Circle()
                        .fill(step <= currentStep.rawValue ? Color.secondary1 : Color.primary1.opacity(0.2))
                        .frame(width: 8, height: 8)
                    
                    if step < totalSteps {
                        Rectangle()
                            .fill(step < currentStep.rawValue ?  Color.secondary1 : Color.primary1.opacity(0.2))
                            .frame(height: 2)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
    }
}

// MARK: - Info Row Component
struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(. app(.Sub2))
                .foregroundStyle(. primary1.opacity(0.6))
            Spacer()
            Text(value)
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(Color.primary1.opacity(0.05))
        .cornerRadius(8)
    }
}

struct ChipButton: View {
    let label: String
    let isSelected: Bool
    
    init(
        label: String,
        isSelected: Bool = false
    ) {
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
            isSelected ? icon
                .frame(width: 24, height: 24)
                .foregroundStyle(isSelected ?  operatorColor : .primary1.opacity(0.2)) :
            Image(.majesticonsSimCardLine)
                .frame(width: 24, height: 24)
                .foregroundStyle(isSelected ?  operatorColor : .primary1.opacity(0.2))
            
            Text(label)
                .font(.app(.Sub2))
                .foregroundStyle(isSelected ? . primary1 : .primary1.opacity(0.2))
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
}
