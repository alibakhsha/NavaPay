//
//  ChatRepository.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


import Foundation
import Combine
import Alamofire

protocol ChatRepositoryProtocol {
    func sendMessage(_ message: String) -> AnyPublisher<ChatMessageResponse, Error>
    func sendVoiceMessage(audioData: Data) -> AnyPublisher<ChatMessageResponse, Error>
}

class ChatRepository: ChatRepositoryProtocol {
    private let apiService: ApiServiceProtocol
    
    init(apiService: ApiServiceProtocol = ApiService()) {
        self.apiService = apiService
    }
    
    func sendMessage(_ message: String) -> AnyPublisher<ChatMessageResponse, Error> {
        let url = Constants.Urls.chatMessage
        let request = ChatMessageRequest(message: message)
        
        guard let requestBody = try? JSONEncoder().encode(request),
              let requestDict = try? JSONSerialization.jsonObject(with: requestBody) as? [String: Any] else {
            return Fail(error: NSError(domain: "ChatRepository", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Failed to encode request"
            ])).eraseToAnyPublisher()
        }
        
        return apiService.request(
            url,
            method: .post,
            body: requestDict,
            headers: nil,
            expecting: ChatMessageResponse.self
        )
    }
    
    func sendVoiceMessage(audioData: Data) -> AnyPublisher<ChatMessageResponse, Error> {
        let url = Constants.Urls.chatVoice
        
        let files:  [String: (data: Data, fileName: String, mimeType: String)] = [
            "audioFile": (
                data: audioData,
                fileName:  "voice_message.m4a",
                mimeType: "audio/m4a"
            )
        ]
        
        print("📤 Sending voice message to chat API")
        print("📊 Audio size: \(audioData.count) bytes")
        
        return apiService.multipartRequest(
            url,
            method: .post,
            parameters: nil,
            files: files,
            headers: nil,
            expecting: ChatMessageResponse.self
        )
        .handleEvents(
            receiveOutput: { response in
                print("✅ Chat voice response:  \(response.modelResponseMessage)")
            },
            receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("❌ Chat voice error: \(error.localizedDescription)")
                }
            }
        )
        .eraseToAnyPublisher()
    }
}
