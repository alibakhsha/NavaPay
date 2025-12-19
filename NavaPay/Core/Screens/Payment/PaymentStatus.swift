//
//  PaymentStatus.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.

import SwiftUI

enum PaymentStatus {
    case success
    case failed
    case pending
    
    var title: String {
        switch self {
        case .success: return "تراکنش موفق"
        case .failed: return "تراکنش ناموفق"
        case .pending: return "در حال پردازش"
        }
    }
    
    var color: Color {
        switch self {
        case . success: return Color(hex: "#10B981")
        case . failed: return Color(hex: "#EF4444")
        case .pending: return Color(hex: "#F59E0B") 
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .success: return Color(hex: "#10B981").opacity(0.1)
        case .failed: return Color(hex: "#EF4444").opacity(0.1)
        case .pending: return Color(hex: "#F59E0B").opacity(0.1)
        }
    }
}

struct TransactionDetail {
    let title: String
    let value: String
}
