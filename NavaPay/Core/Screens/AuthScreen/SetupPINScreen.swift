//
//  SetupPINScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


import SwiftUI

struct SetupPINScreen: View {
    @StateObject private var authManager = BiometricAuthManager()
    @State private var enteredPIN = ""
    @State private var confirmPIN = ""
    @State private var step:  PINSetupStep = .enter
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isCompleted = false
    @FocusState private var isPINFocused: Bool
    
    enum PINSetupStep {
        case enter
        case confirm
    }
    
    var body:  some View {
        if isCompleted {
            MainScreen()
                .transition(.opacity)
        } else {
            ZStack {
                Color.bg
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    Image(.navaPayLogo)
                        .frame(width: 100, height: 100)
                        .padding(.bottom, 24)
                    
                    Text(step == .enter ? "پین ۴ رقمی خود را تعیین کنید" : "پین را تایید کنید")
                        .font(.app(.Headline4))
                        .foregroundStyle(.primary1)
                        .padding(.bottom, 8)
                    
                    Text("این پین برای ورود به اپلیکیشن استفاده می‌شود")
                        .font(.app(.Sub2))
                        .foregroundStyle(.primary1.opacity(0.6))
                        .padding(.bottom, 48)
                    
                    Spacer()
                    
                    HStack(spacing: 16) {
                        ForEach(0..<4, id: \.self) { index in
                            Circle()
                                .fill(index < currentPIN.count ? Color.secondary1 : Color.gray.opacity(0.3))
                                .frame(width: 20, height: 20)
                        }
                    }
                    .padding(.bottom, 48)
                    
                    TextField("", text: step == .enter ? $enteredPIN : $confirmPIN)
                        .keyboardType(.numberPad)
                        .focused($isPINFocused)
                        .opacity(0)
                        .frame(height: 1)
                        .onChange(of: step == .enter ? enteredPIN :  confirmPIN) { oldValue, newValue in
                            handlePINChange(newValue)
                        }
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            . alert("خطا", isPresented: $showError) {
                Button("باشه", role: .cancel) {
                    confirmPIN = ""
                    enteredPIN = ""
                    step = .enter
                    isPINFocused = true
                }
            } message:  {
                Text(errorMessage)
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isPINFocused = true
                }
            }
        }
    }
    
    private var currentPIN: String {
        step == .enter ? enteredPIN : confirmPIN
    }
    
    private func handlePINChange(_ newValue: String) {
        let filtered = newValue.filter { $0.isNumber }
        
        if step == .enter {
            if filtered.count > 4 {
                enteredPIN = String(filtered.prefix(4))
            } else {
                enteredPIN = filtered
            }
            
            if enteredPIN.count == 4 {
                isPINFocused = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation {
                        step = .confirm
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isPINFocused = true
                    }
                }
            }
        } else {
            if filtered.count > 4 {
                confirmPIN = String(filtered.prefix(4))
            } else {
                confirmPIN = filtered
            }
            
            if confirmPIN.count == 4 {
                isPINFocused = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    handlePINComplete()
                }
            }
        }
    }
    
    private func handlePINComplete() {
        if confirmPIN == enteredPIN {
            authManager.savePIN(enteredPIN)
            UserDefaults.standard.set(true, forKey: "hasPIN")
            
            withAnimation {
                isCompleted = true
            }
        } else {
            errorMessage = "پین‌ها یکسان نیستند.  دوباره تلاش کنید."
            showError = true
        }
    }
}

#Preview {
    SetupPINScreen()
}
