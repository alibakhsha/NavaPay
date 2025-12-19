//
//  BillSheetViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI
import Combine

// MARK: - Enums
enum BillStep:  Int, CaseIterable {
    case billType = 1
    case phoneNumberOrBillId = 2
    case confirmation = 3
    
    var title: String {
        switch self {
        case . billType:  return "نوع قبض"
        case .phoneNumberOrBillId: return "اطلاعات قبض"
        case .confirmation: return "تایید و پرداخت"
        }
    }
}

enum BillType: String, CaseIterable {
    case mobile = "تلفن همراه"
    case gas = "گاز"
    case mokh = "مخابرات"
    case water = "آب"
    case electricity = "برق"
    case tamin = "تامین اجتماعی"
    
    var icon: ImageResource {
        switch self {
        case .mobile: return .mobile
        case .gas: return . gaz
        case .mokh: return .mokh
        case . water: return .ab
        case .electricity: return . bargh
        case .tamin: return .tamin
        }
    }
    
    var color: Color {
        switch self {
        case .electricity: return Color(hex: "#F59E0B")
        case .water: return Color(hex: "#3B82F6")
        case .gas: return Color(hex: "#EF4444")
        case .mokh: return Color(hex:  "#8B5CF6")
        case .mobile: return Color(hex: "#10B981")
        case .tamin: return Color(hex: "#EC4899")
        }
    }
    
    var label: String {
        switch self {
        case .electricity: return "برق"
        case .water: return "آب"
        case .gas: return "گاز"
        case .mokh: return "مخابرات"
        case . mobile: return "موبایل"
        case . tamin: return "تامین اجتماعی"
        }
    }
    
    var title: String {
        switch self {
        case .electricity: return "قبض برق"
        case . water: return "قبض آب"
        case .gas: return "قبض گاز"
        case .mokh: return "قبض مخابرات"
        case .mobile: return "قبض موبایل"
        case .tamin: return "قبض تامین اجتماعی"
        }
    }
    
    var needsPhoneNumber: Bool {
        return self == .mobile
    }
    
    static func from(voiceCommand: VoiceCommand) -> BillType? {
        switch voiceCommand {
        case .billWater:
            return .water
        case .billTelecom:
            return .mokh
        case .billGas:
            return .gas
        case .billElectricity:
            return .electricity
        case .billSocialSecurity:
            return .tamin
        default:
            return nil
        }
    }
}

class BillSheetViewModel: ObservableObject {
    @Published var phoneNumber: String = ""
    @Published var selectedOperator: MobileOperator = .unknown
    @Published var selectedBillType: BillType?
    @Published var billId:  String = ""
    @Published var paymentId: String = ""
    @Published var billAmount: Int = 0
    @Published var currentStep: BillStep = .billType
    @Published var showPaymentStatus = false
    @Published var paymentStatus: PaymentStatus = .success
    
    private let biometricAuth = BiometricAuthManager()
    
    init(initialCommand: VoiceCommand?  = nil) {
        if let command = initialCommand,
           let billType = BillType.from(voiceCommand: command) {
            self.selectedBillType = billType
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                withAnimation {
                    self?.nextStep()
                }
            }
            
            print("✅ BillSheetViewModel initialized with:  \(billType.rawValue)")
        } else {
            print("ℹ️ BillSheetViewModel initialized without command")
        }
    }
    
    var sheetTitle: String {
        if let billType = selectedBillType, currentStep != .billType {
            return billType.title
        }
        return "سرویس قبض"
    }
    
    var isPhoneNumberValid: Bool {
        let cleanNumber = phoneNumber.replacingOccurrences(of:  " ", with: "")
        let digitsOnly = cleanNumber.filter { $0.isNumber }
        return digitsOnly.count == 11 && digitsOnly.hasPrefix("09") && selectedOperator != .unknown
    }
    
    var isBillIdValid: Bool {
        return billId.count >= 10
    }

    var canProceed: Bool {
        switch currentStep {
        case .billType:
            return selectedBillType != nil
        case .phoneNumberOrBillId:
            if selectedBillType?.needsPhoneNumber == true {
                return isPhoneNumberValid
            } else {
                return billId.count >= 10
            }
        case .confirmation:
            return billAmount > 0
        }
    }
    
    var buttonLabel: String {
        switch currentStep {
        case .billType, .phoneNumberOrBillId:
            if currentStep == .phoneNumberOrBillId && selectedBillType?.needsPhoneNumber == false {
                return "استعلام"
            }
            return "تایید"
        case .confirmation:
            return "پرداخت"
        }
    }
    
    func updatePhoneNumber(_ number: String) {
        phoneNumber = number
        selectedOperator = MobileOperator.detect(from: number)
    }
    
    func nextStep() {
        if currentStep == .phoneNumberOrBillId && selectedBillType?.needsPhoneNumber == false {
            fetchBillAmount()
        }
        
        guard let nextStepRaw = BillStep(rawValue: currentStep.rawValue + 1) else {
            return
        }
        currentStep = nextStepRaw
    }
    
    func previousStep() {
        guard let prevStepRaw = BillStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prevStepRaw
    }
    
    func submitBill() {
        guard let billType = selectedBillType else { return }
        
        print("🔐 Requesting Face ID for bill payment...")
        
        biometricAuth.authenticateForPayment(amount: billAmount.toCurrencyFormat()) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                print("✅ Face ID successful, processing bill payment...")
                self.processBillPayment()
                
            case .failure(let error):
                print("❌ Face ID failed: \(error.errorDescription ??  "")")
                self.paymentStatus = .failed
                self.showPaymentStatus = true
            }
        }
    }
    
    private func processBillPayment() {
        guard let billType = selectedBillType else { return }
        
        print("قبض ثبت شد:")
        print("نوع قبض: \(billType.rawValue)")
        if billType.needsPhoneNumber {
            print("شماره:  \(phoneNumber)")
        } else {
            print("شناسه قبض: \(billId)")
            print("شناسه پرداخت: \(paymentId)")
        }
        print("مبلغ: \(billAmount) ریال")
        
        let isSuccess = Bool.random()
        
        paymentStatus = isSuccess ? .success : .failed
        showPaymentStatus = true
    }
    
    func getTransactionDetails() -> [TransactionDetail] {
        guard let billType = selectedBillType else { return [] }
        
        var details: [TransactionDetail] = [
            TransactionDetail(
                title: "مبلغ",
                value: billAmount.toCurrencyFormat()
            ),
            TransactionDetail(
                title: "نوع قبض",
                value: billType.rawValue
            )
        ]
        
        if billType.needsPhoneNumber {
            details.append(TransactionDetail(
                title: "شماره موبایل",
                value: phoneNumber.convertToPersianDigits()
            ))
            details.append(TransactionDetail(
                title: "اپراتور",
                value: selectedOperator.rawValue
            ))
        } else {
            details.append(TransactionDetail(
                title: "شناسه قبض",
                value: billId.convertToPersianDigits()
            ))
        }
        
        return details
    }
    
    func fetchBillAmount() {
        billAmount = Int.random(in: 50000..<500001)
    }
}
