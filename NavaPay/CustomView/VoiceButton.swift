//
//  VoiceButtom.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


//
//  VoiceButton. swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import SwiftUI

struct VoiceButton: View {
    @ObservedObject var voiceManager: VoiceRecognitionManager
    @State private var isExpanded = false
    @State private var pulseScale: CGFloat = 1.0
    
    var body:  some View {
        VStack(spacing: 8) {
            buttonContent
                .background(buttonBackground)
                .scaleEffect(isExpanded ? 1 :  0.8)
                .opacity(isExpanded ? 1 : 0)
                .shadow(color: shadowColor, radius: shadowRadius, x: 0, y: 4)
                .overlay(pulseOverlay)
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: voiceManager.isRecording)
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: voiceManager.isListening)
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isExpanded)
                .onAppear { animateAppearance() }
                .onChange(of: voiceManager.isRecording) { oldValue, newValue in
                    handleRecordingChange(oldValue, newValue)
                }
                .onTapGesture { handleTap() }
            
//            // ✨ Progress Bar
//            if voiceManager.isUploading {
//                ProgressView()
//                    .progressViewStyle(LinearProgressViewStyle(tint: . secondary1))
//                    .scaleEffect(x: 1, y: 0.5, anchor: .center)
//                    .transition(.opacity.combined(with: .scale))
//            }
        }
    }
}

// MARK:  - View Components
private extension VoiceButton {
    
    var buttonContent: some View {
        HStack(spacing: 8) {
            statusIndicator
            microphoneIcon
        }
        .padding(. horizontal, 24)
        .padding(.vertical, 16)
    }
    
    @ViewBuilder
    var statusIndicator:  some View {
        if voiceManager.isRecording {
            LottieView(animationName: "VoiceVisualization", color: . white)
                .frame(height: 40)
                .transition(.scale.combined(with: .opacity))
        } else if voiceManager.isListening {
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 8, height: 8)
                .transition(.scale.combined(with: .opacity))
        }
    }
    
    var microphoneIcon: some View {
        Image(.mic)
            .frame(width: 32, height: 32)
            .foregroundStyle(microphoneColor)
            .scaleEffect(pulseScale)
    }
    
    var microphoneColor: Color {
        voiceManager.isRecording ? . white : .secondary1
    }
}

// MARK: - Background & Effects
private extension VoiceButton {
    
    var buttonBackground: some View {
        Capsule()
            .fill(backgroundColor)
    }
    
    var backgroundColor: Color {
        voiceManager.isRecording ?
            Color.red.opacity(0.8) :
            Color.secondary1
    }
    
    var shadowColor: Color {
        voiceManager.isRecording ?
            Color.red.opacity(0.3) :
            Color.primary1.opacity(0.1)
    }
    
    var shadowRadius: CGFloat {
        voiceManager.isRecording ? 15 : 10
    }
    
    @ViewBuilder
    var pulseOverlay: some View {
        if voiceManager.isRecording {
            Capsule()
                .stroke(Color.white.opacity(0.5), lineWidth: 2)
                .scaleEffect(pulseScale)
                .opacity(2 - pulseScale)
        }
    }
}

// MARK: - Animations
private extension VoiceButton {
    
    func animateAppearance() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            isExpanded = true
        }
    }
    
    func handleRecordingChange(_ oldValue: Bool, _ newValue:  Bool) {
        print("🔄 Recording state: \(oldValue) → \(newValue)")
        
        if newValue {
            startPulseAnimation()
        } else {
            stopPulseAnimation()
        }
    }
    
    func startPulseAnimation() {
        withAnimation(
            .easeInOut(duration: 1.0)
            .repeatForever(autoreverses: true)
        ) {
            pulseScale = 1.15
        }
    }
    
    func stopPulseAnimation() {
        withAnimation(. spring(response: 0.3, dampingFraction: 0.7)) {
            pulseScale = 1.0
        }
    }
}

// MARK: - Actions
private extension VoiceButton {
    
    func handleTap() {
        triggerHapticFeedback()
        toggleRecording()
    }
    
    func triggerHapticFeedback() {
        let impact = UIImpactFeedbackGenerator(style:  .medium)
        impact.impactOccurred()
    }
    
    func toggleRecording() {
        if voiceManager.isRecording {
            print("🛑 Stopping manual recording")
            voiceManager.stopManualRecording()
        } else {
            print("▶️ Starting manual recording")
            voiceManager.startManualRecording()
        }
    }
}

// MARK:  - Preview
#Preview {
    VStack(spacing: 40) {
        VoiceButton(voiceManager: VoiceRecognitionManager())
        
        VoiceButton(voiceManager:  {
            let vm = VoiceRecognitionManager()
            vm.isUploading = true
            return vm
        }())
    }
    .padding()
}
