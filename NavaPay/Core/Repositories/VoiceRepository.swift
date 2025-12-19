//
//  VoiceRepository.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


import Foundation
import Combine
import Alamofire

protocol VoiceRepositoryProtocol {
    func transcribeAudio(audioURL: URL) -> AnyPublisher<VoiceCommand, Error>
    func transcribeFieldInput(audioURL: URL) -> AnyPublisher<VoiceFieldResponse, Error>
}

class VoiceRepository: VoiceRepositoryProtocol {
    
    private let apiService: ApiServiceProtocol
    
    init(apiService: ApiServiceProtocol = ApiService()) {
        self.apiService = apiService
    }

    func transcribeAudio(audioURL: URL) -> AnyPublisher<VoiceCommand, Error> {
        let endpoint = Constants.Urls.voice
        
        guard let audioData = try? Data(contentsOf: audioURL) else {
            return Fail(error: VoiceError.invalidAudioFile)
                .eraseToAnyPublisher()
        }
        
        print("📊 Audio file size: \(audioData.count) bytes")
        
        let fileName = audioURL.lastPathComponent
        let mimeType = "audio/m4a"
        
        let files:  [String: (data: Data, fileName: String, mimeType: String)] = [
            "audioFile": (data: audioData, fileName: fileName, mimeType: mimeType)
        ]
        
        print("📤 Sending to:  \(endpoint)")
        
        return apiService.multipartRequest(
            endpoint,
            method: .post,
            parameters: nil,
            files: files,
            headers: nil,
            expecting: VoiceCommandResponse.self
        )
        .map { response in
            print("✅ Navigation command:  \(response.command.rawValue)")
            return response.command
        }
        .mapError { error in
            print("❌ Navigation failed: \(error)")
            return VoiceError.transcriptionFailed(error)
        }
        .eraseToAnyPublisher()
    }
    

    func transcribeFieldInput(audioURL: URL) -> AnyPublisher<VoiceFieldResponse, Error> {
        let endpoint = Constants.Urls.voiceFieldInput
        
        guard let audioData = try? Data(contentsOf: audioURL) else {
            return Fail(error: VoiceError.invalidAudioFile)
                .eraseToAnyPublisher()
        }
        
        print("📊 Field input audio size: \(audioData.count) bytes")
        
        let fileName = audioURL.lastPathComponent
        let mimeType = "audio/m4a"
        
        let files: [String: (data: Data, fileName: String, mimeType: String)] = [
            "audioFile": (data: audioData, fileName: fileName, mimeType: mimeType)
        ]
        
        print("📤 Sending to field input API:  \(endpoint)")
        
        return apiService.multipartRequest(
            endpoint,
            method:  .post,
            parameters: nil,
            files: files,
            headers: nil,
            expecting: VoiceFieldResponse.self
        )
        .map { response in
            print("✅ Field value received: \(response.fieldValue)")
            return response
        }
        .mapError { error in
            print("❌ Field input failed: \(error)")
            return VoiceError.transcriptionFailed(error)
        }
        .eraseToAnyPublisher()
    }
}

// MARK: - Voice Errors
enum VoiceError: LocalizedError {
    case invalidAudioFile
    case transcriptionFailed(Error)
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidAudioFile:
            return "فایل صوتی نامعتبر است"
        case .transcriptionFailed(let error):
            return "خطا در تبدیل صدا به متن: \(error.localizedDescription)"
        case .networkError:
            return "خطا در اتصال به سرور"
        }
    }
}
