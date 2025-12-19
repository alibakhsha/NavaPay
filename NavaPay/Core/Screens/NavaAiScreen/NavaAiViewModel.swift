//
//  NavaAiViewModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import Foundation
import Combine

class NavaAiViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isRecordingVoice = false
    @Published var voiceLevel: Float = 0.0
    
    private let chatRepository: ChatRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    init(chatRepository: ChatRepositoryProtocol = ChatRepository()) {
        self.chatRepository = chatRepository
    }
    
    func sendMessage(_ text: String) {
        let userMessage = Message(text: text, isUser: true)
        messages.append(userMessage)
        
        isLoading = true
        errorMessage = nil
        
        chatRepository.sendMessage(text)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    print("❌ Chat error: \(error.localizedDescription)")
                    self?.errorMessage = "خطا در ارسال پیام"
                    
                    let errorMsg = Message(text: "متأسفم، خطایی رخ داد. لطفاً دوباره تلاش کنید.", isUser: false)
                    self?.messages.append(errorMsg)
                }
            } receiveValue: { [weak self] response in
                print("✅ AI Response: \(response.modelResponseMessage)")
                
                let aiMessage = Message(text: response.modelResponseMessage, isUser: false)
                self?.messages.append(aiMessage)
            }
            .store(in: &cancellables)
    }
    
    func sendVoiceMessage(audioData: Data) {
        let voiceMessage = Message(text: "🎤 پیام صوتی", isUser: true)
        messages.append(voiceMessage)
        
        isLoading = true
        isRecordingVoice = false
        errorMessage = nil

        chatRepository.sendVoiceMessage(audioData: audioData)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                
                if case .failure(let error) = completion {
                    print("❌ Voice chat error: \(error.localizedDescription)")
                    self?.errorMessage = "خطا در پردازش پیام صوتی"
                    
                    let errorMsg = Message(text: "متأسفم، در پردازش پیام صوتی مشکلی پیش آمد.", isUser: false)
                    self?.messages.append(errorMsg)
                }
            } receiveValue: { [weak self] response in
                print("✅ Voice AI Response: \(response.modelResponseMessage)")
                
                let aiMessage = Message(text: response.modelResponseMessage, isUser: false)
                self?.messages.append(aiMessage)
            }
            .store(in: &cancellables)
    }
    
    func clearMessages() {
        messages.removeAll()
    }
    
    func updateVoiceLevel(_ level: Float) {
        voiceLevel = level
    }
    
    func startRecording() {
        isRecordingVoice = true
        voiceLevel = 0.5 
    }
    
    func stopRecording() {
        isRecordingVoice = false
        voiceLevel = 0.0
    }
    func startVoiceRecording(_ voiceManager: VoiceRecognitionManager) {
        isRecordingVoice = true
        voiceManager.startManualRecording()
    }

    func stopVoiceRecording(_ voiceManager: VoiceRecognitionManager) {
        voiceManager.stopManualRecording()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if let url = voiceManager.lastRecordedAudioURL,
               let data = try? Data(contentsOf: url) {
                self.sendVoiceMessage(audioData: data)
            }
        }
    }

}
