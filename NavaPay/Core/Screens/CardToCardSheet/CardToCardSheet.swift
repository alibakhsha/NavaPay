//
//  CardToCardSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

struct CardToCardSheet:  View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = CardToCardSheetViewModel()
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
                . cornerRadius(24)
                .shadow(color: .primary1.opacity(0.1), radius: 10, x: 0, y: 4)
            }
            .frame(height: 64)
            .padding(.bottom, 48)
            
            // Header
            HStack {
                Image(. infoCircle)
                    .frame(width: 32, height:  32)
                Spacer()
                Text("کارت به کارت")
                    .font(.app(. Headline6))
                    .foregroundStyle(.primary1)
                    . padding(.bottom, 8)
                Spacer()
                Image(. backButton)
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
            
            // Content based on current step
            switch viewModel.currentStep {
            case .cardNumber:
                cardNumberStepContent()
            case .amount:
                amountStepContent()
            }
            
            Spacer()
            
            // Navigation Button
            HStack(spacing: 12) {
                ButtonWidget(
                    label: viewModel.currentStep == .amount ? "پرداخت" : "تایید",
                    type: viewModel.canProceed ?  .primary : .danger,
                    onTap: {
                        if viewModel.canProceed {
                            withAnimation {
                                if viewModel.currentStep == .amount {
                                    viewModel.submitTransfer()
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
                serviceTitle: "کارت به کارت",
                transactionDetails: viewModel.getTransactionDetails(),
                transactionId: "۵۴۶۶۴۶۰۵۸",
                date: "جمعه، ۲۱ آذر ۱۴۰۳"
            )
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
                isFocused:  $isFocused
            )
            .padding(.bottom, 24)
            
            HStack {
                Text("تراکنش‌های قبلی")
                    .font(.app(. Sub1))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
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
        let englishToPersian = ["0": "۰", "1":  "۱", "2": "۲", "3": "۳", "4": "۴",
                               "5": "۵", "6": "۶", "7": "۷", "8": "۸", "9": "۹"]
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
}
