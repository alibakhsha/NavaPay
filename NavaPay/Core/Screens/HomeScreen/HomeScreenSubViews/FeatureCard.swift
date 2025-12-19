//
//  FeatureCard.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

struct FeatureCard: View {
    let icon: ImageResource
    let title: String
    let iconColor: Color
    let onTap: () -> Void
    
    init(
        icon: ImageResource,
        title: String,
        iconColor: Color = Color(hex: "#2566ED"),
        onTap: @escaping () -> Void = {}
        
    ) {
        self.icon = icon
        self.title = title
        self.iconColor = iconColor
        self.onTap = onTap
    }
    
    var body: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: "#F9FAFF"))
                .frame(width: UIScreen.screenWidth / 6.33, height: UIScreen.screenHeight / 12.52)
                .overlay {
                    Image(icon)
                        .frame(width: 32, height: 32)
                        .foregroundStyle(iconColor)
                }
                .padding(.bottom, 4)
            
            Text(title)
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .frame(height: 32)
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: UIScreen.screenWidth / 6.33, maxHeight: UIScreen.screenHeight / 6.98, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        FeatureCard(
            icon: .card2,
            title: "گردش حساب"
        )
        
        FeatureCard(
            icon: .cardRecive,
            title: "انتقال وجه",
        )
        
        FeatureCard(
            icon: .cardSend,
            title: "پرداخت قبض طولانی",
            iconColor: Color(hex: "#ED2525"),
        )
    }
}
