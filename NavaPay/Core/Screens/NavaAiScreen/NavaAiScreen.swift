//
//  NavaAiScreen.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//



import SwiftUI
import Combine

struct Message: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

struct SuggestedQuestion: Identifiable {
    let id = UUID()
    let text: String
}

struct NavaAiScreen: View {
    @StateObject private var viewModel = NavaAiViewModel()
    @State private var inputText = ""
    @State private var isRecording = false
    @FocusState private var isTextFieldFocused: Bool
    @State private var keyboardHeight: CGFloat = 0
    @Binding var selectedTab: TabBarItem
    @EnvironmentObject var voiceManager: VoiceRecognitionManager
    
    
    var body: some View {
        ZStack {
            Color.bg
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    Spacer()
                    Button(action: {
                        selectedTab = .home
                    }) {
                        Image(. backButton)
                            .foregroundColor(.primary1)
                    }
                }
                . padding()
                
                // Messages ScrollView
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 16) {
                            if viewModel.messages.isEmpty {
                                // Empty State
                                VStack(spacing: 24) {
                                    Spacer()
                                        .frame(height: 60)
                                    
                                    // Icon
                                    Image(.mingcuteChat4AiFill)
                                        .foregroundStyle(.secondary1)
                                    
                                    // Welcome Text
                                    VStack(spacing: 12) {
                                        Button(action: {
                                            sendMessage("برام حرکت کردن با صدا رو توضیح بده")
                                        }) {
                                            Text("برام حرکت کردن با صدا رو توضیح بده")
                                                .font(.app(. Sub2))
                                                .foregroundColor(.primary1)
                                                .multilineTextAlignment(.center)
                                                .padding(.vertical, 12)
                                                .padding(.horizontal, 16)
                                                .frame(maxWidth: .infinity)
                                                .background(. white)
                                                .cornerRadius(8)
                                                .shadow(color: Color(hex: "#031333").opacity(0.14), radius: 33, x: 0, y:  9)
                                        }
                                        
                                        Button(action: {
                                            sendMessage("چطوری میتونم پول انتقال بدم؟")
                                        }) {
                                            Text("چطوری میتونم پول انتقال بدم؟")
                                                .font(.app(.Sub2))
                                                .foregroundColor(.primary1)
                                                .multilineTextAlignment(.center)
                                                .padding(.vertical, 12)
                                                .padding(.horizontal, 16)
                                                .frame(maxWidth: .infinity)
                                                . background(.white)
                                                .cornerRadius(8)
                                                .shadow(color: Color(hex: "#031333").opacity(0.14), radius: 33, x: 0, y: 9)
                                        }
                                        
                                        Button(action: {
                                            sendMessage("تراکنش های ماه اخیرمو برام خلاصه کن و بفرست")
                                        }) {
                                            Text("تراکنش های ماه اخیرمو برام خلاصه کن و بفرست")
                                                . font(.app(.Sub2))
                                                .foregroundColor(. primary1)
                                                . multilineTextAlignment(.center)
                                                .padding(.vertical, 12)
                                                . padding(.horizontal, 16)
                                                .frame(maxWidth: .infinity)
                                                .background(.white)
                                                .cornerRadius(8)
                                                .shadow(color: Color(hex: "#031333").opacity(0.14), radius: 33, x: 0, y: 9)
                                        }
                                    }
                                    .padding(.horizontal, 24)
                                    
                                    Spacer()
                                }
                            } else {
                                // Messages
                                LazyVStack(spacing: 16) {
                                    ForEach(viewModel.messages) { message in
                                        MessageBubble(message: message)
                                            .id(message.id)
                                    }
                                    
                                    // Loading indicator
                                    if viewModel.isLoading {
                                        HStack {
                                            ProgressView()
                                                . progressViewStyle(CircularProgressViewStyle())
                                            Text("در حال پردازش...")
                                                . font(.app(.Sub2))
                                                .foregroundColor(.gray)
                                        }
                                        .padding()
                                    }
                                }
                                .padding()
                            }
                            
                            // Anchor for scrolling to bottom
                            Color.clear
                                .frame(height: 1)
                                .id("bottom")
                        }
                    }
                    .onChange(of: viewModel.messages.count) { _ in
                        withAnimation {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                    .onChange(of: keyboardHeight) { _ in
                        withAnimation {
                            proxy.scrollTo("bottom", anchor: .bottom)
                        }
                    }
                }
                
                // Input Area
                HStack(spacing: 12) {
                    // Send/Record Button
                    Button(action:  {
                        if inputText.isEmpty {
                            // ✅ Voice recording toggle
                            toggleVoiceRecording()
                        } else {
                            // ✅ Send text message
                            sendMessage(inputText)
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(isRecording ? Color.red : Color.secondary1)
                                .frame(width: 56, height: 56)
                            
                            if isRecording {
                                // ✅ نمایش انیمیشن ضبط
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.5), lineWidth: 2)
                                    .frame(width: 48, height: 48)
                                    .scaleEffect(viewModel.isRecordingVoice ? 1.2 : 1.0)
                                    .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses:  true), value: viewModel.isRecordingVoice)
                                
                                Image(systemName: "stop.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white)
                            } else {
                                Image(inputText.isEmpty ? . mic : .mingcuteSendLine)
                                    .font(. system(size: 20))
                                    .foregroundColor(.white)
                            }
                        }
                    }
                    .disabled(viewModel.isLoading)
                    
                    // Text Input with custom placeholder
                    ZStack(alignment: .leading) {
                        if inputText.isEmpty {
                            Text(isRecording ? "در حال ضبط صدا..." :  "هر چی دوست داری بپرس")
                                .font(.app(. Sub2))
                                .foregroundColor(.white.opacity(0.6))
                                .padding(.leading, 16)
                        }
                        
                        TextField("", text: $inputText, axis: .vertical)
                            .font(.app(.Sub2))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.leading)
                            .lineLimit(1...5)
                            .padding(.horizontal, 16)
                            . tint(.white)
                            .focused($isTextFieldFocused)
                            .disabled(isRecording) // ✅ غیرفعال کردن input در حین ضبط
                    }
                    .frame(minHeight: 56)
                    .background(isRecording ? Color.secondary1.opacity(0.7) : Color.secondary1)
                    .cornerRadius(12)
                }
                .padding()
                . padding(.bottom, keyboardHeight)
            }
            . padding(.horizontal, 24)
        }
        .onAppear {
            voiceManager.stopListening()
            
            NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { notification in
                let keyboardFrame = notification.userInfo? [UIResponder.keyboardFrameEndUserInfoKey] as?  CGRect ??  . zero
                withAnimation(. easeOut(duration: 0.3)) {
                    keyboardHeight = keyboardFrame.height - 34
                }
            }
            
            NotificationCenter.default.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { _ in
                withAnimation(.easeOut(duration: 0.3)) {
                    keyboardHeight = 0
                }
            }
        }
        .onDisappear {
            // ✅ اگر در حال ضبط بود، قطع کن
            if isRecording {
                stopVoiceRecording()
            }
            voiceManager.startListeningForHey()
        }
        .onTapGesture {
            hideKeyboard()
        }
        .alert("خطا", isPresented: .constant(viewModel.errorMessage != nil), actions: {
            Button("باشه") {
                viewModel.errorMessage = nil
            }
        }, message: {
            Text(viewModel.errorMessage ?? "")
        })
    }
    
    // MARK: - Helper Functions
    
    func sendMessage(_ text: String) {
        guard !text.trimmingCharacters(in: . whitespacesAndNewlines).isEmpty else {
            return
        }
        
        viewModel.sendMessage(text)
        inputText = ""
        isTextFieldFocused = false
    }
    
    func toggleVoiceRecording() {
        if isRecording {
            stopVoiceRecording()
        } else {
            startVoiceRecording()
        }
    }
    
    func startVoiceRecording() {
        print("🎤 Starting voice recording...")
        
        // ✅ بستن کیبورد
        hideKeyboard()
        
        // ✅ شروع ضبط
        withAnimation {
            isRecording = true
        }
        
        viewModel.startVoiceRecording(voiceManager)
    }
    
    func stopVoiceRecording() {
        print("⏹️ Stopping voice recording...")
        
        withAnimation {
            isRecording = false
        }
        
        viewModel.stopVoiceRecording(voiceManager)
    }
    
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct MessageBubble: View {
    let message: Message
    
    var body: some View {
        HStack {
            if !message.isUser {
                Spacer()
            }
            
            VStack(alignment: message.isUser ? .leading : . trailing, spacing: 8) {
                Text(message.text)
                    .font(.app(. Sub2))
                    .foregroundColor(message.isUser ?  .white : .primary1)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                    . background(message.isUser ? . secondary1 : Color(hex: "#F9FAFF"))
                    .cornerRadius(16)
                
                if !message.isUser {
                    HStack(spacing: 12) {
                        Button(action: {
                            // TODO: Regenerate response
                        }) {
                            Image(systemName: "arrow.clockwise")
                                .font(. system(size: 16))
                                .foregroundColor(.gray)
                        }
                        
                        Button(action: {
                            // TODO: Copy to clipboard
                            UIPasteboard.general.string = message.text
                        }) {
                            Image(systemName: "doc.on.doc")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        
                        Button(action: {
                            // TODO:  Thumbs up
                        }) {
                            Image(systemName: "hand.thumbsup")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        
                        Button(action: {
                            // TODO: Thumbs down
                        }) {
                            Image(systemName: "hand.thumbsdown")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            . frame(maxWidth: 280, alignment: message.isUser ? .leading : .trailing)
            
            if message.isUser {
                Spacer()
            }
        }
    }
}

#Preview {
    NavaAiScreen(selectedTab: .constant(.home))
        .environmentObject(VoiceRecognitionManager())
}
