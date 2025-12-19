//
//  PaymentStatusView.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

struct PaymentStatusView: View {
    @Environment(\.dismiss) var dismiss
    
    let status: PaymentStatus
    let serviceTitle: String
    let transactionDetails: [TransactionDetail]
    let transactionId: String
    let date: String
    
    var body: some View {
        ZStack {
            Color.bg
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing:  32) {
                        Spacer()
                        receiptCard()
                        

                    }
                    .padding(.bottom, 32)
                }
                
                ButtonWidget(
                    label: "صفحه اصلی",
                    type:  .primary,
                    onTap: {
                        dismiss()
                    }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
    
    // MARK: - Receipt Card
    @ViewBuilder
    private func receiptCard() -> some View {
        ZStack {
            Image(.factor)
                .resizable()
                .frame(height: UIScreen.screenHeight / 1.51)
                .shadow(color: .secondary1.opacity(0.25), radius: 12, x: 0, y:  0)

            
            VStack(spacing: 12) {
                
                Image(status == .failed ? .closeCircle : .checkCircle )
                    .frame(width: 64,height: 64)
                
                Text(status.title)
                    . font(.app(.Headline4))
                    .foregroundStyle(.primary1)
                Divider()
                    .background(Color.primary1.opacity(0.1))
                    .padding(.vertical, 8)
                VStack(spacing: 16) {
                    ForEach(transactionDetails.indices, id: \.self) { index in
                        ReceiptRow(
                            title: transactionDetails[index].title,
                            value: transactionDetails[index].value
                        )
                    }
                    
                    ReceiptRow(
                        title: "شماره پیگیری",
                        value:  transactionId
                    )
                    
                    ReceiptRow(
                        title: "تاریخ",
                        value: date
                    )
                    
                }
                Spacer()
                actionButtons()

            }
            .padding(.top,24)
            .padding(. horizontal, 24)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
    }
    
    // MARK: - Action Buttons
    @ViewBuilder
    private func actionButtons() -> some View {
        HStack(spacing: 16) {
            ActionButton(
                icon: Image(.gallery),
                title: "ذخیره",
                color: .secondary1
            ) {
                // TODO: ذخیره تصویر
            }
            
            ActionButton(
                icon: Image(.share),
                title: "اشتراک",
                color: .secondary1
            ) {
            }
        }
    }
}

// MARK: - Receipt Row Component
struct ReceiptRow: View {
    let title:  String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(. app(.Sub2))
                .foregroundStyle(. primary1.opacity(0.6))
            Spacer()
            Text(value)
                .font(.app(.Sub1))
                .foregroundStyle(.primary1)
        }
    }
}

// MARK: - Action Button Component
struct ActionButton: View {
    let icon: Image
    let title: String
    let color: Color
    let action:  () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                icon
                    .font(.system(size: 18))
                Text(title)
                    .font(.app(.Sub1))
            }
            .foregroundColor(color)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color, lineWidth: 1.5)
            )
        }
    }
}

#Preview {
    PaymentStatusView(
        status: .success,
        serviceTitle: "شارژ موبایل",
        transactionDetails: [
            TransactionDetail(title: "مبلغ", value: "۳۲۷,۰۰۰ ریال"),
            TransactionDetail(title: "شماره موبایل", value: "۰۹۰۱ ۹۹۹ ۹۹۹۹"),
            TransactionDetail(title:  "اپراتور", value: "ایرانسل")
        ],
        transactionId: "۵۳۶۴۳۳۵۰۸",
        date: "جمعه، ۲۱ آذر ۱۴۰۳"
    )
}
