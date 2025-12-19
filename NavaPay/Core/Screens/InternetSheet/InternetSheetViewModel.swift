//
//  InternetSheetViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI
import Combine

enum InternetStep:  Int, CaseIterable {
    case phoneNumber = 1
    case packageSelection = 2
    
    var title: String {
        switch self {
        case .phoneNumber:  return "شماره موبایل"
        case .packageSelection: return "انتخاب بسته"
        }
    }
}


enum PackageCategory: String, CaseIterable {
    case daily = "روزانه"
    case weekly = "هفتگی"
    case monthly = "ماهانه"
    case longTerm = "بلند مدت"
}

class InternetSheetViewModel: ObservableObject {
    @Published var phoneNumber: String = ""
    @Published var selectedOperator: MobileOperator = .unknown
    @Published var selectedPackage: InternetPackage?
    @Published var selectedCategory: PackageCategory = .daily
    @Published var currentStep: InternetStep = . phoneNumber
    @Published var showPaymentStatus = false
    @Published var paymentStatus: PaymentStatus = .success
    private let biometricAuth = BiometricAuthManager()
    
    var isPhoneNumberValid: Bool {
        let cleanNumber = phoneNumber.replacingOccurrences(of:  " ", with: "")
        let digitsOnly = cleanNumber.filter { $0.isNumber }
        return digitsOnly.count == 11 && digitsOnly.hasPrefix("09") && selectedOperator != .unknown
    }
    
    var canProceed: Bool {
        switch currentStep {
        case .phoneNumber:
            return isPhoneNumberValid
        case .packageSelection:
            return selectedPackage != nil
        }
    }
    
    func updatePhoneNumber(_ number: String) {
        phoneNumber = number
        selectedOperator = MobileOperator.detect(from: number)
    }
    
    func nextStep() {
        guard let nextStepRaw = InternetStep(rawValue: currentStep.rawValue + 1) else {
            return
        }
        currentStep = nextStepRaw
    }
    
    func previousStep() {
        guard let prevStepRaw = InternetStep(rawValue: currentStep.rawValue - 1) else { return }
        currentStep = prevStepRaw
    }
    
    func submitInternet() {
        guard let package = selectedPackage else { return }
        
        print("🔐 Requesting Face ID for internet package...")
        
        biometricAuth.authenticateForPayment(amount: package.price.toCurrencyFormat()) { [weak self] result in
            guard let self = self else { return }
            
            switch result {
            case .success:
                print("✅ Face ID successful, processing internet purchase...")
                self.processInternetPurchase()
                
            case .failure(let error):
                print("❌ Face ID failed: \(error.errorDescription ?? "")")
                self.paymentStatus = .failed
                self.showPaymentStatus = true
            }
        }
    }
    
    private func processInternetPurchase() {
        guard let package = selectedPackage else { return }
        
        print("بسته اینترنت ثبت شد:")
        print("شماره:  \(phoneNumber)")
        print("اپراتور: \(selectedOperator.rawValue)")
        print("دسته:  \(selectedCategory.rawValue)")
        print("بسته: \(package.title)")
        print("مبلغ: \(package.price) ریال")
        
        let isSuccess = Bool.random()
        
        paymentStatus = isSuccess ? .success : . failed
        showPaymentStatus = true
    }
    
    func getTransactionDetails() -> [TransactionDetail] {
        guard let package = selectedPackage else { return [] }
        
        return [
            TransactionDetail(
                title: "مبلغ",
                value: package.price.toCurrencyFormat()
            ),
            TransactionDetail(
                title: "بسته اینترنت",
                value: package.title
            ),
            TransactionDetail(
                title: "شماره موبایل",
                value: phoneNumber.convertToPersianDigits()
            ),
        ]
    }
    
    func getPackages(for category: PackageCategory) -> [InternetPackage] {
        switch category {
        case .daily:
            return getDailyPackages()
        case .weekly:
            return getWeeklyPackages()
        case .monthly:
            return getMonthlyPackages()
        case .longTerm:
            return getLongTermPackages()
        }
    }
    
    private func getDailyPackages() -> [InternetPackage] {
        return [
            InternetPackage(
                title: "بسته نیم گیگ روزانه",
                volume:  "۵۰۰ مگابایت",
                validity: "۱ روز",
                price: 15000,
                description: "مناسب برای استفاده روزمره"
            ),
            InternetPackage(
                title:  "بسته یک گیگ روزانه",
                volume: "۱ گیگابایت",
                validity: "۱ روز",
                price: 25000,
                description: "مناسب برای استفاده متوسط"
            ),
            InternetPackage(
                title: "بسته دو گیگ روزانه",
                volume: "۲ گیگابایت",
                validity: "۱ روز",
                price: 45000,
                description: "مناسب برای استفاده سنگین"
            )
        ]
    }
    
    private func getWeeklyPackages() -> [InternetPackage] {
        return [
            InternetPackage(
                title: "بسته دو گیگ هفتگی",
                volume: "۲ گیگابایت",
                validity: "۷ روز",
                price: 80000,
                description: "مناسب برای استفاده هفتگی"
            ),
            InternetPackage(
                title: "بسته پنج گیگ هفتگی",
                volume:  "۵ گیگابایت",
                validity: "۷ روز",
                price:  150000,
                description: "مناسب برای استفاده متوسط هفتگی"
            ),
            InternetPackage(
                title: "بسته ده گیگ هفتگی",
                volume: "۱۰ گیگابایت",
                validity:  "۷ روز",
                price: 250000,
                description: "مناسب برای استفاده سنگین هفتگی"
            )
        ]
    }
    
    private func getMonthlyPackages() -> [InternetPackage] {
        return [
            InternetPackage(
                title: "بسته ده گیگ ماهانه",
                volume: "۱۰ گیگابایت",
                validity: "۳۰ روز",
                price: 320000,
                description: "مناسب برای استفاده ماهانه"
            ),
            InternetPackage(
                title: "بسته بیست گیگ ماهانه",
                volume:  "۲۰ گیگابایت",
                validity: "۳۰ روز",
                price: 580000,
                description: "مناسب برای استفاده متوسط ماهانه"
            ),
            InternetPackage(
                title: "بسته پنجاه گیگ ماهانه",
                volume:  "۵۰ گیگابایت",
                validity: "۳۰ روز",
                price: 1200000,
                description: "مناسب برای استفاده سنگین ماهانه"
            )
        ]
    }
    
    private func getLongTermPackages() -> [InternetPackage] {
        return [
            InternetPackage(
                title: "بسته سی گیگ سه ماهه",
                volume: "۳۰ گیگابایت",
                validity: "۹۰ روز",
                price: 850000,
                description: "مناسب برای استفاده بلند مدت"
            ),
            InternetPackage(
                title: "بسته هفتاد گیگ سه ماهه",
                volume: "۷۰ گیگابایت",
                validity: "۹۰ روز",
                price: 1800000,
                description: "مناسب برای استفاده متوسط بلند مدت"
            ),
            InternetPackage(
                title:  "بسته صد گیگ سه ماهه",
                volume:  "۱۰۰ گیگابایت",
                validity: "۹۰ روز",
                price: 2500000,
                description: "مناسب برای استفاده سنگین بلند مدت"
            )
        ]
    }
}

// MARK: - Internet Package Model
struct InternetPackage:  Identifiable, Equatable {
    let id = UUID()
    let title: String
    let volume: String
    let validity: String
    let price: Int
    let description: String?
    
    static func == (lhs: InternetPackage, rhs: InternetPackage) -> Bool {
        lhs.id == rhs.id
    }
}
