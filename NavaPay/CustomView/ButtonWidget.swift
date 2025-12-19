//
//  ButtonWidget.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

enum ButtonType {
    case primary
    case danger
    
    var backgroundColor: Color {
        switch self {
        case .primary:
            return .secondary1
        case .danger:
            return .secondary1.opacity(0.4)
        }
    }
    
    var textColor: Color {
        switch self {
        case .primary:
            return .white
        case .danger:
            return .white
        }
    }
}

struct ButtonWidget: View {
    let label: String
    let type: ButtonType
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                Text(label)
                    .font(.app(.Sub1))
                    .foregroundStyle(type.textColor)
            }
            .frame(width: UIScreen.screenWidth - 48, height: 48)
            .background(type.backgroundColor)
            .cornerRadius(8)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ButtonWidget(
            label: "تایید",
            type: .primary,
            onTap: {
                print("Primary button tapped")
            }
        )
        
        ButtonWidget(
            label: "حذف",
            type: .danger,
            onTap: {
                print("Danger button tapped")
            }
        )
    }
}
