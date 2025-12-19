//
//  BiometricAuthManager.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import Foundation
import LocalAuthentication
import SwiftUI
import Combine

enum BiometricType {
    case none
    case faceID
    case touchID
}

enum AuthenticationError: LocalizedError {
    case biometricNotAvailable
    case biometricNotEnrolled
    case biometricLockout
    case failed
    case cancelled
    case fallback
    case invalidCredentials
    case unknown
    
    var errorDescription: String?  {
        switch self {
        case .biometricNotAvailable:
            return "دستگاه شما از احراز هویت بیومتریک پشتیبانی نمی‌کند"
        case .biometricNotEnrolled:
            return "احراز هویت بیومتریک تنظیم نشده است"
        case .biometricLockout:
            return "احراز هویت بیومتریک قفل شده است.  لطفا رمز عبور دستگاه را وارد کنید"
        case .failed:
            return "احراز هویت ناموفق بود"
        case .cancelled:
            return "احراز هویت لغو شد"
        case .fallback:
            return "استفاده از روش جایگزین"
        case . invalidCredentials:
            return "پین وارد شده صحیح نیست"
        case .unknown:
            return "خطای نامشخص رخ داد"
        }
    }
}

class BiometricAuthManager: ObservableObject {
    @Published var isAuthenticated = false
    @Published var errorMessage:  String?
    @Published var biometricType: BiometricType = .none
    
    private let context = LAContext()
    
    init() {
        checkBiometricType()
    }
    
    func checkBiometricType() {
        var error: NSError?
        
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            biometricType = .none
            return
        }
        
        switch context.biometryType {
        case .faceID:
            biometricType = .faceID
        case . touchID:
            biometricType = .touchID
        case .none:
            biometricType = .none
        @unknown default:
            biometricType = .none
        }
    }
    
    // ✅ متد برای ورود به اپ (Login)
    func authenticateWithBiometrics(completion: @escaping (Result<Void, AuthenticationError>) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        // بررسی دسترسی به بیومتریک
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(self.handleLAError(error)))
                } else {
                    completion(.failure(. biometricNotAvailable))
                }
            }
            return
        }
        
        let reason = biometricType == . faceID ?
            "برای ورود به نواپی از Face ID استفاده کنید" :
            "برای ورود به نواپی از Touch ID استفاده کنید"
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
            DispatchQueue.main.async {
                if success {
                    self.isAuthenticated = true
                    completion(. success(()))
                } else {
                    if let error = error as? NSError {
                        completion(.failure(self.handleLAError(error)))
                    } else {
                        completion(. failure(.failed))
                    }
                }
            }
        }
    }
    
    // ✅ متد جدید برای تایید پرداخت (Payment)
    func authenticateForPayment(
        amount: String,
        completion: @escaping (Result<Void, AuthenticationError>) -> Void
    ) {
        // ✅ ساخت context جدید برای هر پرداخت
        let paymentContext = LAContext()
        var error: NSError?
        
        // بررسی دسترسی به بیومتریک
        guard paymentContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(self.handleLAError(error)))
                } else {
                    completion(.failure(.biometricNotAvailable))
                }
            }
            return
        }
        
        // ✅ پیام مخصوص پرداخت
        let reason = "برای تایید پرداخت \(amount)"
        
        print("🔐 Requesting Face ID for payment:  \(amount)")
        
        paymentContext.evaluatePolicy(. deviceOwnerAuthenticationWithBiometrics, localizedReason:  reason) { success, error in
            DispatchQueue.main.async {
                if success {
                    print("✅ Face ID authentication successful for payment")
                    completion(.success(()))
                } else {
                    if let error = error as? NSError {
                        print("❌ Face ID failed: \(error.localizedDescription)")
                        completion(.failure(self.handleLAError(error)))
                    } else {
                        completion(.failure(.failed))
                    }
                }
            }
        }
    }
    
    private func handleLAError(_ error:  NSError) -> AuthenticationError {
        switch error.code {
        case LAError.biometryNotAvailable.rawValue:
            return . biometricNotAvailable
        case LAError.biometryNotEnrolled.rawValue:
            return .biometricNotEnrolled
        case LAError.biometryLockout.rawValue:
            return .biometricLockout
        case LAError.userCancel.rawValue:
            return .cancelled
        case LAError.userFallback.rawValue:
            return . fallback
        case LAError.authenticationFailed.rawValue:
            return .failed
        default:
            return .unknown
        }
    }
    
    func authenticateWithPIN(_ pin:  String, completion: @escaping (Result<Void, AuthenticationError>) -> Void) {
        // دریافت PIN ذخیره شده
        guard let savedPIN = UserDefaults.standard.string(forKey: "userPIN") else {
            completion(.failure(.invalidCredentials))
            return
        }
        
        if pin == savedPIN {
            isAuthenticated = true
            completion(. success(()))
        } else {
            completion(.failure(.invalidCredentials))
        }
    }
    
    func savePIN(_ pin: String) {
        UserDefaults.standard.set(pin, forKey: "userPIN")
    }
    
    func hasPIN() -> Bool {
        return UserDefaults.standard.string(forKey: "userPIN") != nil
    }
    
    func logout() {
        isAuthenticated = false
    }
}
