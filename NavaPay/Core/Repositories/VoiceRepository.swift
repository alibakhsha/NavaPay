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
        
        // ✨ نام فیلد:  audioFile
        let files:  [String: (data: Data, fileName: String, mimeType: String)] = [
            "audioFile": (data: audioData, fileName: fileName, mimeType: mimeType)
        ]
        
        print("📤 Sending file:  \(fileName)")
        print("📤 MIME type: \(mimeType)")
        print("📤 Endpoint: \(endpoint)")
        
        return apiService.multipartRequest(
            endpoint,
            method: .post,
            parameters: nil,
            files: files,
            headers: nil,
            expecting: VoiceCommandResponse.self
        )
        .map { response in
            print("✅ Transcription successful!")
            print("✅ Resolved Action: \(response.resolvedAction)")
            print("✅ Command: \(response.command.rawValue)")
            return response.command
        }
        .mapError { error in
            print("❌ Transcription failed:  \(error)")
            
            if let afError = error as? AFError {
                switch afError {
                case .responseValidationFailed(let reason):
                    print("❌ Validation failed: \(reason)")
                case .responseSerializationFailed(let reason):
                    print("❌ Serialization failed:  \(reason)")
                default:
                    print("❌ Other AF Error:  \(afError)")
                }
            }
            
            return VoiceError.transcriptionFailed(error)
        }
        .eraseToAnyPublisher()
    }
}

// MARK:  - Voice Errors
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
