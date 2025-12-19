//
//  InternetSheet.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//


import SwiftUI

struct InternetSheet: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = InternetSheetViewModel()
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            
            HStack {
                HStack {
                    LottieView(animationName: "VoiceVisualization", color: .white)
                        .padding(. trailing, 8)
                    Image(.mic)
                        .frame(width: 32, height:  32)
                        .foregroundStyle(.secondary1)
                }
                .padding(.horizontal, 24)
                .background(Color.secondary1)
                . cornerRadius(24)
                .shadow(color: .primary1.opacity(0.1), radius: 10, x: 0, y: 4)
            }
            .frame(height: 64)
            .padding(.bottom, 48)
            
            
            // Header
            HStack {
                Image(.infoCircle)
                    .frame(width: 32, height: 32)
                Spacer()
                Text("بسته اینترنت")
                    .font(.app(. Headline6))
                    .foregroundStyle(.primary1)
                    . padding(.bottom, 8)
                Spacer()
                Image(.backButton)
                    .frame(width: 24, height:  24)
                    .onTapGesture {
                        if viewModel.currentStep == .phoneNumber {
                            dismiss()
                        } else {
                            withAnimation {
                                viewModel.previousStep()
                            }
                        }
                    }
            }
            .padding(.bottom, 16)
            
            // Content based on current step
            switch viewModel.currentStep {
            case . phoneNumber:
                phoneNumberStepContent()
            case .packageSelection:
                packageSelectionStepContent()
            }
            
            Spacer()
            
            // Navigation Button
            HStack(spacing: 12) {
                ButtonWidget(
                    label: viewModel.currentStep == .packageSelection ? "پرداخت" : "تایید",
                    type: viewModel.canProceed ? .primary : . danger,
                    onTap: {
                        if viewModel.canProceed {
                            withAnimation {
                                if viewModel.currentStep == .packageSelection {
                                    viewModel.submitInternet()
                                } else {
                                    viewModel.nextStep()
                                }
                            }
                        }
                    }
                )
            }
        }
        .padding(.vertical,64)
        .padding(.horizontal,24)
        .background(.bg)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = false
        }
        .sheet(isPresented: $viewModel.showPaymentStatus) {
            PaymentStatusView(
                status: viewModel.paymentStatus,
                serviceTitle: "بسته اینترنت",
                transactionDetails: viewModel.getTransactionDetails(),
                transactionId: "۵۴۶۶۴۶۰۵۸",
                date: "جمعه، ۲۱ آذر ۱۴۰۳"
            )
        }
    }
}

// MARK: - Step Contents
extension InternetSheet {
    @ViewBuilder
    func phoneNumberStepContent() -> some View {
        VStack(spacing: 0) {
            PersianPhoneTextField(
                text: $viewModel.phoneNumber,
                isFocused: $isFocused
            )
            .onChange(of: viewModel.phoneNumber) { _, newValue in
                viewModel.updatePhoneNumber(newValue)
            }
            .padding(.bottom, 24)
            
            HStack {
                Text("اپراتور")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
            }
            .padding(.bottom, 8)
            
            HStack(spacing: 0) {
                ChipButton(
                    label: "همراه اول",
                    isSelected: viewModel.selectedOperator == .mci
                )
                Spacer()
                ChipButton(
                    label: "ایرانسل",
                    isSelected: viewModel.selectedOperator == .irancell
                )
                Spacer()
                ChipButton(
                    label: "رایتل",
                    isSelected: viewModel.selectedOperator == .rightel
                )
            }
            .padding(.bottom, 24)
            
            HStack {
                Text("عملیات قبلی")
                    . font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                    .padding(.bottom, 8)
                Spacer()
            }
            
            HStack {
                Text("شماره موبایل")
                    .font(.app(.Sub1))
                    .foregroundStyle(.primary1)
                Spacer()
                Text("09019999999".convertToPersianDigits())
                    .font(.app(. Sub1))
                    .foregroundStyle(.primary1)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(. secondary1, lineWidth: 1)
            )
        }
    }
    
    @ViewBuilder
    func packageSelectionStepContent() -> some View {
        VStack(spacing: 16) {
            PackageCategorySelector(selectedCategory: $viewModel.selectedCategory)
                .padding(.bottom, 8)
                .onChange(of: viewModel.selectedCategory) { _, _ in

                    viewModel.selectedPackage = nil
                }
            
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(viewModel.getPackages(for: viewModel.selectedCategory)) { package in
                        InternetPackageCard(
                            package: package,
                            isSelected: viewModel.selectedPackage?.id == package.id,
                            onTap: {
                                viewModel.selectedPackage = package
                            }
                        )
                    }
                }
            }
        }
    }
}

// MARK: - Package Category Selector
struct PackageCategorySelector:  View {
    @Binding var selectedCategory: PackageCategory
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(PackageCategory.allCases, id: \.self) { category in
                CategoryTab(
                    title: category.rawValue,
                    isSelected: selectedCategory == category,
                    onTap: {
                        withAnimation(. easeInOut(duration: 0.2)) {
                            selectedCategory = category
                        }
                    }
                )
            }
        }
        .padding(4)
        .cornerRadius(8)
    }
}

// MARK: - Category Tab
struct CategoryTab: View {
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Text(title)
            .font(. app(.Sub2))
            .foregroundStyle(isSelected ? Color.white : .secondary1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.secondary1 : Color.clear)
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(isSelected ? Color.clear : Color.secondary1, lineWidth: 1)
            )
            .onTapGesture {
                onTap()
            }
    }
}

// MARK: - Internet Package Card
struct InternetPackageCard: View {
    let package: InternetPackage
    let isSelected:  Bool
    let onTap:  () -> Void
    
    private var volumeText: String {
        "\(package.volume) - \(package.validity)"
    }
    
    private var priceText: String {
        package.price.toCurrencyFormat()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(package.title)
                        .font(.app(.Sub1))
                        .foregroundStyle( isSelected ? .white : .primary1)
                }
                
                Spacer()
                
                Text(priceText)
                    .font(.app(.Sub1))
                    . foregroundStyle(isSelected ? .white : .secondary1)
            }
            
        }
        .padding(16)
        .background(isSelected ? Color.secondary1 : Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    Color.secondary1,
                    lineWidth: 1
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .onTapGesture {
            onTap()
        }
    }
}
#Preview {
    InternetSheet()
}
