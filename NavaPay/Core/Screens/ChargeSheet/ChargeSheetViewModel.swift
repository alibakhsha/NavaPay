//
//  ChargeSheetViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI
import Combine

enum MobileOperator: String {
    case irancell = "ایرانسل"
    case mci = "همراه اول"
    case rightel = "رایتل"
    case unknown = ""
    
    var prefixes: [String] {
        switch self {
        case .irancell:
            return ["0901", "0902", "0903", "0905", "0930", "0933", "0935", "0936", "0937", "0938", "0939"]
        case .mci:
            return ["0910", "0911", "0912", "0913", "0914", "0915", "0916", "0917", "0918", "0919", "0990", "0991", "0992", "0993", "0994"]
        case .rightel:
            return ["0920", "0921", "0922", "0923"]
        case .unknown:
            return []
        }
    }
    
    static func detect(from phoneNumber: String) -> MobileOperator {
        let cleanNumber = phoneNumber.replacingOccurrences(of: " ", with: "")
        
        guard cleanNumber.count >= 4 else {
            return .unknown
        }
        
        let prefix = String(cleanNumber.prefix(4))
        
        return [MobileOperator.irancell, . mci, .rightel]
            .first { $0.prefixes.contains(prefix) } ?? .unknown
    }
}

class ChargeSheetViewModel:  ObservableObject {
    @Published var phoneNumber:  String = ""
    @Published var selectedOperator: MobileOperator = .unknown
    @Published var selectedAmount: Int?
    @Published var currentStep: ChargeStep = .phoneNumber
    @Published var showPaymentStatus = false
    @Published var paymentStatus: PaymentStatus = .success
    private let biometricAuth = BiometricAuthManager()
    
    var isPhoneNumberValid: Bool {
        let cleanNumber = phoneNumber.replacingOccurrences(of: " ", with: "")
        let digitsOnly = cleanNumber.filter { $0.isNumber }
        return digitsOnly.count == 11 && digitsOnly.hasPrefix("09") && selectedOperator != .unknown
    }
    
    var canProceed: Bool {
        switch currentStep {
        case .phoneNumber:
            return isPhoneNumberValid
        case .amount:
            return selectedAmount != nil && selectedAmount! > 0
        }
    }
    
    func updatePhoneNumber(_ number: String) {
        phoneNumber = number
        selectedOperator = MobileOperator.detect(from: number)
    }
    
    func nextStep() {
        guard let nextStepRaw = ChargeStep(rawValue: currentStep.rawValue + 1) else {
            return
        }
        currentStep = nextStepRaw
    }
    
    func previousStep() {
        guard let prevStepRaw = ChargeStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prevStepRaw
    }
    
    func submitCharge() {
        guard let amount = selectedAmount else { return }
        
        print("🔐 Requesting Face ID for charge payment...")
        
        biometricAuth.authenticateForPayment(amount: amount.toCurrencyFormat()) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case . success:
                print("✅ Face ID successful, processing charge payment...")
                self.processPayment()
                
            case .failure(let error):
                print("❌ Face ID failed: \(error.errorDescription ?? "")")
                self.paymentStatus = .failed
                self.showPaymentStatus = true
            }
        }
    }
    
    private func processPayment() {
        print("شارژ ثبت شد:")
        print("شماره:  \(phoneNumber)")
        print("اپراتور: \(selectedOperator.rawValue)")
        print("مبلغ: \(selectedAmount ?? 0) ریال")
        
        let isSuccess = Bool.random()
        
        paymentStatus = isSuccess ? .success : .failed
        showPaymentStatus = true
    }
    
    func getTransactionDetails() -> [TransactionDetail] {
        return [
            TransactionDetail(
                title: "مبلغ",
                value: selectedAmount?.toCurrencyFormat() ?? "0 ریال"
            ),
            TransactionDetail(
                title: "نوع شارژ",
                value:  "عادی"
            ),
            TransactionDetail(
                title: "شماره موبایل",
                value:  phoneNumber.convertToPersianDigits()
            ),
            TransactionDetail(
                title: "اپراتور",
                value: selectedOperator.rawValue
            )
        ]
    }
}
