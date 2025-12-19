//
//  HomeScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import SwiftUI

struct HomeScreen: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        ZStack{
            Color.bg
                .ignoresSafeArea()
            
            VStack{
                
                //MARK: wallet Section
                walletCardSection()
                    .padding(.bottom,16)
                
                featuresSection()
                    .padding(.bottom,24)
                HStack{
                    Text("سرویس ها")
                        .font(.app(.Headline6))
                        .foregroundStyle(.primary1)
                    Spacer()
                }
                .padding(.bottom,24)
                
                servicesSection()
                Spacer()
                
                Circle()
                    .fill(.secondary1)
                    .frame(width: UIScreen.screenWidth / 6.14,height: UIScreen.screenHeight / 13.31)
                    .overlay {
                        Image(.mic)
                    }
                
//                Spacer()

            }
            .padding(.vertical, 16)
            .padding(.horizontal, 24)
        }
        .ignoresSafeArea(.keyboard)
        .fullScreenCover(isPresented: $viewModel.showChargeSheet) {
            ChargeSheet()
                .ignoresSafeArea(.keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showInternetSheet) {
            InternetSheet()
                .ignoresSafeArea(.keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showBillSheet) {
            BillSheet()
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showCardToCardSheet) {
             CardToCardSheet()
                .ignoresSafeArea(.keyboard)
                .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showTrafficSheet) {
            // TrafficSheet()
//            .environment(\.layoutDirection, .rightToLeft)
        }
        .fullScreenCover(isPresented: $viewModel.showCharitySheet) {
            // CharitySheet()
//            .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

extension HomeScreen{
    func walletCardSection() -> some View {
        ZStack{
            Image(.cardBg)
            
            VStack(alignment: .leading,spacing: 0){
                HStack {
                    Text("کیف پول")
                        .font(.app(.Headline4))
                        .foregroundStyle(Color.white)
                    Spacer()
                }
                .padding(.bottom,16)
                    Text("موجودی :")
                        .font(.app(.Sub2))
                        .foregroundStyle(Color.white)

                Text("100000".toCurrencyFormatStyled())
                        .font(.app(.Title2))
                        .foregroundStyle(Color.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.2)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(24)
        }
        .frame(height: UIScreen.screenHeight / 6.31)
    }
    
    func featuresSection() -> some View {
        
        LazyVGrid(
            columns: [
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
            ],
            alignment: .leading,
            spacing: 24
        ) {
            FeatureCard(
                icon: .cardSend,
                title: "افزایش موجودی",
            )
            
            FeatureCard(
                icon: .cardRecive,
                title: "برداشت موجودی",
            )
            
            FeatureCard(
                icon: .card2,
                title: "گردش حساب",
            )
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    func servicesSection() -> some View {
        LazyVGrid(
            columns: [
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
                GridItem(.fixed(68), spacing: 24),
            ],
            alignment: .leading,
            spacing: 24
        ) {
            FeatureCard(
                icon: .convertCard,
                title: "کارت به کارت",
                onTap: {
                    viewModel.openCardToCardSheet()
                }
            )
            
            FeatureCard(
                icon: .receipt,
                title: "سرویس قبض",
                onTap: {
                    viewModel.openBillSheet()
                }
            )
            
            FeatureCard(
                icon: .wifi,
                title: "اینترنت",
                onTap: {
                    viewModel.openInternetSheet()
                }
            )
            
            FeatureCard(
                icon: .flash,
                title: "شارژ",
                onTap: {
                    viewModel.openChargeSheet()
                }
            )
            
            FeatureCard(
                icon: .mingcuteCarLine,
                title: "خلافی خودرو",
                onTap: {
                    viewModel.openTrafficSheet()
                }
                
            )
            
            FeatureCard(
                icon: .lovely,
                title: "نیکوکاری",
                onTap: {
                    viewModel.openCharitySheet()
                }
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    HomeScreen()
}
