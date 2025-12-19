//
//  VoiceRecognitionManager.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//


import Foundation
import Speech
import AVFoundation
import Combine

class VoiceRecognitionManager: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var isListening = false
    @Published var isRecording = false
    @Published var errorMessage:  String?
    
    
    // MARK: - Private Properties
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private let recordingDuration: TimeInterval = 5.0
    private var audioFileURL: URL?
    private var isManualRecording = false
    
    // MARK:  - Initialization
    override init() {
        super.init()
        requestAuthorization()
    }
    
    // MARK: - Authorization
    func requestAuthorization() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    print("✅ Speech recognition authorized")
                case .denied:
                    self.errorMessage = "دسترسی به تشخیص گفتار رد شد"
                case .restricted:
                    self.errorMessage = "تشخیص گفتار محدود شده است"
                case .notDetermined:
                    self.errorMessage = "دسترسی به تشخیص گفتار تعیین نشده"
                @unknown default:
                    self.errorMessage = "خطای نامشخص"
                }
            }
        }
        
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            if granted {
                print("✅ Microphone access granted")
            } else {
                DispatchQueue.main.async {
                    self.errorMessage = "دسترسی به میکروفون رد شد"
                }
            }
        }
    }
    
    // MARK: - Start Listening for "Hey"
    func startListeningForHey() {
        guard !isListening else { return }
        
        do {
            try startHotwordDetection()
            isListening = true
            print("👂 Listening for 'hey'...")
        } catch {
            errorMessage = "خطا در شروع تشخیص:  \(error.localizedDescription)"
            print("❌ Error:  \(error)")
        }
    }
    
    // MARK: - Stop Listening
    func stopListening() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        recognitionRequest = nil
        recognitionTask = nil
        isListening = false
    }
    
    // MARK: - Manual Recording
    func startManualRecording() {
        guard !isRecording else { return }
        
        if isListening {
            stopListening()
        }
        
        isManualRecording = true
        startAudioRecording()
        
        print("🎤 Manual recording started")
    }
    
    func stopManualRecording() {
        guard isRecording && isManualRecording else { return }
        
        finishAudioRecording()
        
        print("⏹️ Manual recording stopped")
    }
    
    // MARK: - Hotword Detection
    private func startHotwordDetection() throws {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        recognitionTask?.cancel()
        recognitionTask = nil
        
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else {
            throw NSError(domain:  "VoiceRecognition", code: -1)
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            if let result = result {
                let transcription = result.bestTranscription.formattedString.lowercased()
                print("📝 Transcription: \(transcription)")
                
                if transcription.contains("hey") {
                    print("🎤 'Hey' detected!  Starting audio recording...")
                    
                    self.stopListening()
                    
                    DispatchQueue.main.async {
                        self.startAudioRecording()
                    }
                }
            }
            
            if let error = error {
                print("❌ Recognition error: \(error)")
            }
        }
        
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
            throw NSError(domain:  "VoiceRecognition", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Invalid audio format"
            ])
        }
        
        inputNode.installTap(onBus:  0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        print("🎧 Audio engine started successfully")
    }
    
    // MARK: - Audio Recording
    private func startAudioRecording() {
        guard !isRecording else { return }
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .default, options: . defaultToSpeaker)
            try audioSession.setActive(true)
            
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            audioFileURL = documentsPath.appendingPathComponent("voice_\(Date().timeIntervalSince1970).m4a")
            
            let settings:  [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            audioRecorder = try AVAudioRecorder(url: audioFileURL!, settings: settings)
            audioRecorder?.record()
            
            isRecording = true
            print("🎙️ Recording started for 5 seconds...")
            
            recordingTimer = Timer.scheduledTimer(withTimeInterval:  recordingDuration, repeats: false) { [weak self] _ in
                self?.finishAudioRecording()
            }
            
        } catch {
            print("❌ Failed to start recording: \(error)")
            errorMessage = "خطا در شروع ضبط"
        }
    }
    
    // MARK: - Finish Recording
    private func finishAudioRecording() {
        audioRecorder?.stop()
        isRecording = false
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        print("✅ Recording finished!")
        
        if let audioURL = audioFileURL {
            uploadAudioToServer(audioURL: audioURL)
        }
        
        if isManualRecording {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.isManualRecording = false
                self.startListeningForHey()
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.startListeningForHey()
            }
        }
    }
    
    // MARK:  - Upload to Server
    private func uploadAudioToServer(audioURL: URL) {
        print("📤 Uploading audio to server...")
        print("📁 Audio file: \(audioURL.path)")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.handleServerResponse("""
            {
                "command": "شارژ موبایل"
            }
            """)
        }
        
    }
    
    // MARK:  - Handle Server Response
    private func handleServerResponse(_ response: String) {
        DispatchQueue.main.async {
            guard let data = response.data(using: .utf8),
                  let json = try?  JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let command = json["command"] as? String else {
                print("❌ Failed to parse response")
                return
            }
            
            print("🎯 Command:  \(command)")
            
            if command.contains("شارژ") || command.contains("charge") {
                NotificationCenter.default.post(name: .openChargeSheet, object: nil)
            } else if command.contains("قبض") || command.contains("bill") {
                NotificationCenter.default.post(name: .openBillSheet, object: nil)
            } else if command.contains("کارت") || command.contains("card") {
                NotificationCenter.default.post(name: .openCardToCardSheet, object: nil)
            } else if command.contains("اینترنت") || command.contains("internet") {
                NotificationCenter.default.post(name: .openInternetSheet, object: nil)
            }
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let openChargeSheet = Notification.Name("openChargeSheet")
    static let openBillSheet = Notification.Name("openBillSheet")
    static let openCardToCardSheet = Notification.Name("openCardToCardSheet")
    static let openInternetSheet = Notification.Name("openInternetSheet")
}
