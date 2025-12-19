//
//  CardToCardSheetViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI
import Combine

enum CardToCardStep:  Int, CaseIterable {
    case cardNumber = 1
    case amount = 2
    
    var title: String {
        switch self {
        case .cardNumber:  return "شماره کارت"
        case .amount: return "مبلغ"
        }
    }
}

class CardToCardSheetViewModel: ObservableObject {
    @Published var cardNumber: String = ""
    @Published var selectedAmount: Int?
    @Published var currentStep: CardToCardStep = .cardNumber
    @Published var showPaymentStatus = false
    @Published var paymentStatus: PaymentStatus = .success
    private let biometricAuth = BiometricAuthManager()
    
    var isCardNumberValid: Bool {
        return cardNumber.count == 16
    }
    
    var canProceed: Bool {
        switch currentStep {
        case . cardNumber:
            return isCardNumberValid
        case .amount:
            return selectedAmount != nil && selectedAmount! > 0
        }
    }
    
    func nextStep() {
        guard let nextStepRaw = CardToCardStep(rawValue: currentStep.rawValue + 1) else {
            return
        }
        currentStep = nextStepRaw
    }
    
    func previousStep() {
        guard let prevStepRaw = CardToCardStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prevStepRaw
    }
    
    func submitTransfer() {
        guard let amount = selectedAmount else { return }
        
        biometricAuth.authenticateForPayment(amount: amount.toCurrencyFormat()) { [weak self] result in
            switch result {
            case .success:
                self?.processTransfer()
            case .failure:
                self?.paymentStatus = .failed
                self?.showPaymentStatus = true
            }
        }
    }
    
    private func processTransfer() {
        print("کارت به کارت ثبت شد:")
        print("شماره کارت: \(cardNumber)")
        print("مبلغ: \(selectedAmount ?? 0) ریال")
        
        let isSuccess = Bool.random()
        
        paymentStatus = isSuccess ? .success : .failed
        showPaymentStatus = true
    }
    
    func getTransactionDetails() -> [TransactionDetail] {
        let formattedCard = formatCardForDisplay(cardNumber)
        
        return [
            TransactionDetail(
                title: "مبلغ",
                value:  selectedAmount?.toCurrencyFormat() ?? "0 ریال"
            ),
            TransactionDetail(
                title: "شماره کارت مقصد",
                value: formattedCard
            ),
            TransactionDetail(
                title: "نوع تراکنش",
                value: "کارت به کارت"
            )
        ]
    }
    
    private func formatCardForDisplay(_ card: String) -> String {
        var formatted = ""
        for (index, char) in card.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted += convertToPersianDigit(char)
        }
        return formatted
    }
    
    private func convertToPersianDigit(_ char:  Character) -> String {
        let englishToPersian = ["0": "۰", "1": "۱", "2":  "۲", "3": "۳", "4": "۴",
                               "5":  "۵", "6": "۶", "7": "۷", "8": "۸", "9": "۹"]
        return englishToPersian[String(char)] ?? String(char)
    }
}
