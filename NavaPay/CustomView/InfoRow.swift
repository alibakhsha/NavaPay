//
//  InfoRow.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

struct InfoRow:  View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(. app(. Sub2))
                .foregroundStyle(. primary1)
            Spacer()
            Text(value)
                .font(.app(.Sub2))
                .foregroundStyle(. primary1)
        }
        . padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

#Preview {
    InfoRow(title: "نوع قبض", value: "برق")
}
