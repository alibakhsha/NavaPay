//
//  VoiceContext.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import Foundation

enum VoiceContext:  Equatable {
    case navigation
    case fieldInput(FieldType)
    
    static func == (lhs:  VoiceContext, rhs:  VoiceContext) -> Bool {
        switch (lhs, rhs) {
        case (.navigation, .navigation):
            return true
        case (.fieldInput(let leftType), .fieldInput(let rightType)):
            return leftType == rightType
        default:
            return false
        }
    }
}

enum FieldType:  String, Equatable {
    case phoneNumber = "phoneNumber"
    case cardNumber = "cardNumber"
    case amount = "amount"
    case billId = "billId"
    case cvv2 = "cvv2"
    
    var recordingDuration: TimeInterval {
        switch self {
        case .phoneNumber:
            return 10.0
        case .cardNumber:
            return 12.0
        case .amount:
            return 8.0
        case . billId:
            return 10.0
        case .cvv2:
            return 5.0
        }
    }
    
    var placeholder: String {
        switch self {
        case .phoneNumber: return "شماره موبایل را بگویید"
        case .cardNumber: return "شماره کارت را بگویید"
        case .amount: return "مبلغ را بگویید"
        case .billId: return "شناسه قبض را بگویید"
        case .cvv2: return "CVV2 را بگویید"
        }
    }
}

struct VoiceFieldResponse: Decodable {
    let fieldValue: String
}
