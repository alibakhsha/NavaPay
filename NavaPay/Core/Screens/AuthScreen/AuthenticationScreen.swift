//
//  AuthenticationScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

struct AuthenticationScreen: View {
    @StateObject private var authManager = BiometricAuthManager()
    @State private var showPINEntry = false
    @State private var enteredPIN = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isAuthenticated = false
    @State private var isAnimating = false
    @FocusState private var isPINFocused: Bool
    
    var body: some View {
        if isAuthenticated {
            MainScreen()
                .transition(.opacity)
        } else {
            ZStack {
                Color.bg
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Spacer()
                    
                    // Logo
                    Image(.navaPayLogo)
                        . frame(width: 120, height: 120)
                        . padding(.bottom, 24)
                        .scaleEffect(isAnimating ? 1.0 : 0.8)
                        .opacity(isAnimating ?  1.0 : 0.0)
                    
                    Text("ورود به نواپی")
                        . font(.app(. Headline3))
                        . foregroundStyle(.primary1)
                        . padding(.bottom, 8)
                        .opacity(isAnimating ? 1.0 : 0.0)
                    
                    Text(authManager.biometricType == . faceID ? "از Face ID برای ورود استفاده کنید" : "برای ورود احراز هویت کنید")
                        .font(. app(.Sub1))
                        .foregroundStyle(.primary1.opacity(0.6))
                        .padding(.bottom, 48)
                        .opacity(isAnimating ? 1.0 : 0.0)
                    
                    Spacer()
                    
                    if !showPINEntry {
                        // دکمه Face ID / Touch ID
                        if authManager.biometricType != .none {
                            biometricButton
                                .padding(.bottom, 16)
                        }
                        
                        // دکمه ورود با PIN
                        pinButton
                            .padding(.bottom, 48)
                    } else {
                        // ورودی PIN
                        pinEntryView
                            .padding(.bottom, 48)
                    }
                }
                .padding(. horizontal, 24)
            }
            .alert("خطا", isPresented: $showError) {
                Button("باشه", role: .cancel) {
                    enteredPIN = ""
                }
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                withAnimation(. easeOut(duration: 0.6)) {
                    isAnimating = true
                }
                
                // اگر Face ID دارد، خودکار شروع کن
                if authManager.biometricType == .faceID {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        authenticateWithBiometric()
                    }
                }
            }
        }
    }
    
    private var biometricButton: some View {
        Button {
            authenticateWithBiometric()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: authManager.biometricType == .faceID ? "faceid" :  "touchid")
                    . font(.system(size: 24))
                
                Text(authManager.biometricType == . faceID ? "ورود با Face ID" : "ورود با Touch ID")
                    .font(.app(.Headline5))
            }
            .foregroundStyle(. white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.secondary1)
            .cornerRadius(12)
        }
    }
    
    private var pinButton:  some View {
        Button {
            withAnimation {
                showPINEntry = true
                isPINFocused = true
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "number")
                    .font(.system(size: 20))
                
                Text("ورود با پین")
                    .font(.app(. Headline5))
            }
            .foregroundStyle(.secondary1)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondary1, lineWidth: 1)
            )
        }
    }
    
    private var pinEntryView: some View {
        VStack(spacing: 24) {
            Text("پین ۴ رقمی خود را وارد کنید")
                .font(.app(.Headline6))
                .foregroundStyle(.primary1)
            
            // نمایش نقاط PIN
            HStack(spacing:  16) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(index < enteredPIN.count ? Color.secondary1 : Color.gray.opacity(0.3))
                        . frame(width: 20, height: 20)
                }
            }
            .padding(.bottom, 16)
            
            // TextField مخفی برای کیبورد
            TextField("", text: $enteredPIN)
                .keyboardType(.numberPad)
                .focused($isPINFocused)
                .opacity(0)
                .frame(height: 1)
                .onChange(of: enteredPIN) { oldValue, newValue in
                    // فقط اعداد و حداکثر 4 رقم
                    let filtered = newValue.filter { $0.isNumber }
                    if filtered.count > 4 {
                        enteredPIN = String(filtered.prefix(4))
                    } else {
                        enteredPIN = filtered
                    }
                    
                    // اگر 4 رقم شد، احراز هویت کن
                    if enteredPIN.count == 4 {
                        isPINFocused = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            authenticateWithPIN(enteredPIN)
                        }
                    }
                }
            
            Button {
                withAnimation {
                    showPINEntry = false
                    enteredPIN = ""
                    isPINFocused = false
                }
            } label: {
                Text("بازگشت")
                    .font(. app(.Sub1))
                    .foregroundStyle(.secondary1)
            }
            .padding(. top, 16)
        }
        .onAppear {
            // فوکوس خودکار روی TextField
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isPINFocused = true
            }
        }
    }
    
    private func authenticateWithBiometric() {
        authManager.authenticateWithBiometrics { result in
            switch result {
            case .success:
                withAnimation {
                    isAuthenticated = true
                }
            case .failure(let error):
                if error == . fallback || error == .cancelled {
                    withAnimation {
                        showPINEntry = true
                        isPINFocused = true
                    }
                } else {
                    errorMessage = error.errorDescription ?? "خطا در احراز هویت"
                    showError = true
                }
            }
        }
    }
    
    private func authenticateWithPIN(_ pin:  String) {
        authManager.authenticateWithPIN(pin) { result in
            switch result {
            case . success:
                withAnimation {
                    isAuthenticated = true
                }
            case .failure(let error):
                enteredPIN = ""
                errorMessage = error.errorDescription ?? "پین اشتباه است"
                showError = true
                
                // فوکوس دوباره برای تلاش مجدد
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isPINFocused = true
                }
            }
        }
    }
}

#Preview {
    AuthenticationScreen()
}
