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
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()
                Image(.backButton)
                    .frame(width: 24, height: 24)
                    .onTapGesture {
                        dismiss()
                    }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            . padding(.bottom, 24)
            
            ScrollView {
                VStack(spacing: 24) {
                    // Status Card
                    VStack(spacing: 16) {
                        // Status Badge
                        Text(status.title)
                            .font(.app(.Sub1))
                            .foregroundStyle(. white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            . background(status.color)
                            .cornerRadius(8)
                        
                        // Service Title
                        Text(serviceTitle)
                            .font(.app(.Headline5))
                            .foregroundStyle(.primary1)
                        
                        // Transaction Details
                        VStack(spacing: 12) {
                            ForEach(transactionDetails.indices, id: \.self) { index in
                                TransactionRow(
                                    title: transactionDetails[index].title,
                                    value: transactionDetails[index].value
                                )
                            }
                            
                            Divider()
                                .background(Color.primary1.opacity(0.1))
                            
                            // Transaction ID
                            TransactionRow(
                                title:  "شماره پیگیری",
                                value: transactionId
                            )
                            
                            // Date
                            TransactionRow(
                                title: "تاریخ",
                                value: date
                            )
                        }
                        .padding(16)
                        .background(status.backgroundColor)
                        .cornerRadius(12)
                    }
                    . padding(24)
                    . background(. white)
                    .cornerRadius(16)
                    . shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                    
                    // Action Buttons
                    HStack(spacing: 12) {
                        // Share Button
                        Button(action:  {
                            // Share action
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundColor(status.color)
                                Text("اشتراک")
                                    .font(.app(.Sub1))
                                    .foregroundStyle(status.color)
                            }
                            .frame(maxWidth: .infinity)
                            . padding(.vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(status.color, lineWidth: 1)
                            )
                        }
                        
                        // Download Button
                        Button(action:  {
                            // Download action
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName:  "arrow.down.circle")
                                    .foregroundColor(status.color)
                                Text("ذخیره")
                                    .font(. app(.Sub1))
                                    .foregroundStyle(status.color)
                            }
                            .frame(maxWidth: . infinity)
                            .padding(. vertical, 14)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(status.color, lineWidth: 1)
                            )
                        }
                    }
                    .padding(. horizontal, 24)
                }
                .padding(.vertical, 24)
            }
            
            // Bottom Button
            ButtonWidget(
                label: "صفحه اصلی",
                type: .primary,
                onTap: {
                    dismiss()
                }
            )
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.bg)
        .ignoresSafeArea(edges: .top)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - Transaction Row Component
struct TransactionRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(. app(.Sub2))
                .foregroundStyle(. primary1.opacity(0.6))
            Spacer()
            Text(value)
                .font(.app(.Sub1))
                .foregroundStyle(. primary1)
        }
    }
}

#Preview {
    PaymentStatusView(
        status: .success,
        serviceTitle: "شارژ",
        transactionDetails: [
            TransactionDetail(title: "مبلغ", value: "۵,۹۹۶,۹۹۶ ریال"),
            TransactionDetail(title: "نوع شارژ", value: "عادی"),
            TransactionDetail(title: "شماره پیگیری", value: "۵۴۶۶۴۶۰۵۸")
        ],
        transactionId: "۵۴۶۶۴۶۰۵۸",
        date: "جمعه، ۲۱ آذر ۱۴۰۳"
    )
}
