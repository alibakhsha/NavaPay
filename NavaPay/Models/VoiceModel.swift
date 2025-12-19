//
//  VoiceModels.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import Foundation

// MARK: - Voice Command Response
struct VoiceCommandResponse: Decodable {
    let resolvedAction: String
    
    var command: VoiceCommand {
        return VoiceCommand(rawValue:  resolvedAction) ?? .unknown
    }
}

// MARK: - Voice Command Enum
enum VoiceCommand: String, Decodable {
    case charge = "CHARGE_COMMAND"
    case withdrawal = "WITHDRAWAL_COMMAND"
    case statement = "STATEMENT_COMMAND"
    case transfer = "TRANSFER_COMMAND"
    case billWater = "BILL_WATER_COMMAND"
    case billTelecom = "BILL_TELECOM_COMMAND"
    case billGas = "BILL_GAS_COMMAND"
    case billElectricity = "BILL_ELECTRICITY_COMMAND"
    case billSocialSecurity = "BILL_SOCIAL_SECURITY_COMMAND"
    case internet = "INTERNET_COMMAND"
    case help = "HELP_COMMAND"
    case exit = "EXIT_COMMAND"
    case unknown = "UNKNOWN_COMMAND"
    
    // ✨ اگر سرور PAYMENT_SCREEN برگردونه
    case paymentScreen = "PAYMENT_SCREEN"
    
    var localizedTitle: String {
        switch self {
        case .charge: return "شارژ موبایل"
        case . withdrawal: return "برداشت موجودی"
        case .statement: return "گردش حساب"
        case .transfer: return "کارت به کارت"
        case .billWater: return "قبض آب"
        case . billTelecom: return "قبض مخابرات"
        case . billGas: return "قبض گاز"
        case .billElectricity: return "قبض برق"
        case .billSocialSecurity: return "قبض تامین اجتماعی"
        case .internet: return "بسته اینترنت"
        case .help: return "راهنما"
        case . exit: return "خروج"
        case .paymentScreen: return "صفحه پرداخت"
        case .unknown: return "دستور نامشخص"
        }
    }
}
