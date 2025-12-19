import Foundation
import Speech
import AVFoundation
import Combine

class VoiceRecognitionManager:  NSObject, ObservableObject {
    
    // MARK: - Published Properties
    @Published var isListening = false
    @Published var isRecording = false
    @Published var isUploading = false
    @Published var isPlaying = false
    @Published var errorMessage:  String?
    @Published var lastRecordedAudioURL: URL?
    @Published var currentContext: VoiceContext = .navigation
    @Published var isWaitingForFieldInput = false
    
    // MARK: - Private Properties
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    private var audioRecorder: AVAudioRecorder?
    private var audioPlayer: AVAudioPlayer?
    private var recordingTimer: Timer?
    private var audioFileURL: URL?
    private var isManualRecording = false
    
    private let voiceRepository:  VoiceRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Constants
    private let hotword = "hey"
    
    // ✅ Dynamic recording duration بر اساس context
    private var dynamicRecordingDuration: TimeInterval {
        switch currentContext {
        case .navigation:
            return 5.0
        case .fieldInput(let fieldType):
            return fieldType.recordingDuration
        }
    }
    
    // MARK: - Initialization
    init(voiceRepository: VoiceRepositoryProtocol = VoiceRepository()) {
        self.voiceRepository = voiceRepository
        super.init()
        requestAuthorization()
    }
    
    deinit {
        stopListening()
        stopPlaying()
        cancellables.removeAll()
    }
}

// MARK: - Authorization
extension VoiceRecognitionManager {
    
    func requestAuthorization() {
        requestSpeechAuthorization()
        requestMicrophoneAuthorization()
    }
    
    private func requestSpeechAuthorization() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    print("✅ Speech recognition authorized")
                case .denied:
                    self?.errorMessage = "دسترسی به تشخیص گفتار رد شد"
                case .restricted:
                    self?.errorMessage = "تشخیص گفتار محدود شده است"
                case .notDetermined:
                    self?.errorMessage = "دسترسی به تشخیص گفتار تعیین نشده"
                @unknown default:
                    self?.errorMessage = "خطای نامشخص در احراز هویت گفتار"
                }
            }
        }
    }
    
    private func requestMicrophoneAuthorization() {
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if granted {
                    print("✅ Microphone access granted")
                } else {
                    self?.errorMessage = "دسترسی به میکروفون رد شد"
                }
            }
        }
    }
}

// MARK: - Context Management
extension VoiceRecognitionManager {
    
    func setContext(_ context: VoiceContext) {
        self.currentContext = context
        print("🎯 Voice context changed to: \(context)")
    }
    
    func startFieldInput(for fieldType: FieldType) {
        // ✅ اول باید hotword detection را متوقف کنیم
        if isListening {
            print("🛑 Stopping hotword detection for field input")
            stopListening()
        }
        
        setContext(.fieldInput(fieldType))
        isWaitingForFieldInput = true
        print("🎤 Ready for field input:  \(fieldType.placeholder)")
        print("⏱️ Recording duration: \(fieldType.recordingDuration) seconds")
        
        // ✅ شروع خودکار ضبط بعد از 1 ثانیه
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.startManualRecording()
        }
    }
    
    func resetContext() {
        setContext(.navigation)
        isWaitingForFieldInput = false
        print("🔄 Context reset to navigation")
        
        // ✅ بعد از reset، دوباره hotword detection را شروع کنیم
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.startListeningForHey()
        }
    }
}

// MARK: - Hotword Detection
extension VoiceRecognitionManager {
    
    func startListeningForHey() {
        guard !isListening else {
            print("⚠️ Already listening")
            return
        }
        
        do {
            try startHotwordDetection()
            isListening = true
            print("👂 Listening for '\(hotword)'...")
        } catch {
            handleError("خطا در شروع تشخیص", error: error)
        }
    }
    
    func stopListening() {
        guard isListening else { return }
        
        stopAudioEngine()
        cancelRecognition()
        
        isListening = false
        print("🛑 Stopped listening")
    }
    
    private func startHotwordDetection() throws {
        stopAudioEngine()
        cancelRecognition()
        
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: . duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            throw NSError(domain:  "VoiceRecognition", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Failed to create recognition request"
            ])
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            self?.handleRecognitionResult(result, error:  error)
        }
        
        try setupAudioEngine(with: recognitionRequest)
    }
    
    private func setupAudioEngine(with request: SFSpeechAudioBufferRecognitionRequest) throws {
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        guard recordingFormat.sampleRate > 0, recordingFormat.channelCount > 0 else {
            throw NSError(domain:  "VoiceRecognition", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Invalid audio format"
            ])
        }
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            request.append(buffer)
        }
        
        audioEngine.prepare()
        try audioEngine.start()
        
        print("🎧 Audio engine started")
    }
    
    private func handleRecognitionResult(_ result: SFSpeechRecognitionResult?, error: Error?) {
        if let result = result {
            let transcription = result.bestTranscription.formattedString.lowercased()
            print("📝 Transcription: \(transcription)")
            
            if transcription.contains(hotword) {
                print("🎤 '\(hotword)' detected! Starting audio recording...")
                stopListening()
                
                DispatchQueue.main.async { [weak self] in
                    self?.startAudioRecording()
                }
            }
        }
        
        if let error = error {
            print("❌ Recognition error: \(error.localizedDescription)")
        }
    }
    
    private func stopAudioEngine() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
    }
    
    private func cancelRecognition() {
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask = nil
    }
}

// MARK: - Audio Recording
extension VoiceRecognitionManager {
    
    func startManualRecording() {
        guard !isRecording else {
            print("⚠️ Already recording")
            return
        }
        
        if isListening {
            stopListening()
        }
        
        isManualRecording = true
        startAudioRecording()
        print("🎤 Manual recording started")
    }
    
    func stopManualRecording() {
        guard isRecording, isManualRecording else {
            print("⚠️ Not in manual recording mode")
            return
        }
        
        finishAudioRecording()
        print("⏹️ Manual recording stopped")
    }
    
    private func startAudioRecording() {
        guard !isRecording else { return }
        
        do {
            try setupAudioSession()
            audioFileURL = generateAudioFileURL()
            
            guard let audioFileURL = audioFileURL else {
                throw NSError(domain: "VoiceRecognition", code: -3, userInfo: [
                    NSLocalizedDescriptionKey:  "Failed to generate audio file URL"
                ])
            }
            
            try startRecorder(at: audioFileURL)
            scheduleRecordingTimer()
            
        } catch {
            handleError("خطا در شروع ضبط", error: error)
        }
    }
    
    private func setupAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playAndRecord, mode: .default, options: . defaultToSpeaker)
        try audioSession.setActive(true)
    }
    
    private func generateAudioFileURL() -> URL? {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let timestamp = Date().timeIntervalSince1970
        return documentsPath.appendingPathComponent("voice_\(timestamp).m4a")
    }
    
    private func startRecorder(at url: URL) throws {
        let settings:  [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey:  44100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        audioRecorder = try AVAudioRecorder(url: url, settings:  settings)
        audioRecorder?.record()
        
        isRecording = true
    }
    
    private func scheduleRecordingTimer() {
        let duration = dynamicRecordingDuration
        recordingTimer = Timer.scheduledTimer(withTimeInterval:  duration, repeats: false) { [weak self] _ in
            self?.finishAudioRecording()
        }
        print("🎙️ Recording started for \(duration) seconds...")
    }
    
    private func finishAudioRecording() {
        audioRecorder?.stop()
        audioRecorder = nil
        
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        isRecording = false
        print("✅ Recording finished!")
        
        if let audioURL = audioFileURL {
            lastRecordedAudioURL = audioURL
            uploadAudioToServer(audioURL:  audioURL)
        }
        
        restartListeningAfterRecording()
    }
    
    private func restartListeningAfterRecording() {
        // ✅ اگر در حالت field input هستیم، context را reset نکن
        guard currentContext == .navigation else {
            print("ℹ️ Skipping restart listening (in field input mode)")
            return
        }
        
        let delay:  TimeInterval = isManualRecording ? 2.0 : 1.0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.isManualRecording = false
            self?.startListeningForHey()
        }
    }
}

// MARK: - Audio Playback
extension VoiceRecognitionManager:  AVAudioPlayerDelegate {
    
    func playLastRecording() {
        guard let url = lastRecordedAudioURL else {
            print("❌ No recording to play")
            return
        }
        
        do {
            try setupPlaybackSession()
            try startPlayback(from: url)
        } catch {
            handleError("خطا در پخش صدا", error:  error)
        }
    }
    
    func stopPlaying() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            print("❌ Failed to deactivate audio session:  \(error.localizedDescription)")
        }
    }
    
    private func setupPlaybackSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.playback, mode: .default, options: [])
        try audioSession.setActive(true)
    }
    
    private func startPlayback(from url: URL) throws {
        audioPlayer = try AVAudioPlayer(contentsOf: url)
        audioPlayer?.delegate = self
        audioPlayer?.volume = 1.0
        audioPlayer?.prepareToPlay()
        audioPlayer?.play()
        
        isPlaying = true
        print("▶️ Playing recording from: \(url.lastPathComponent)")
    }
    
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            self?.audioPlayer = nil
            
            do {
                try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
                print("✅ Playback finished")
            } catch {
                print("❌ Failed to deactivate session: \(error.localizedDescription)")
            }
        }
    }
}

// MARK: - Server Communication
extension VoiceRecognitionManager {
    
    private func uploadAudioToServer(audioURL: URL) {
        print("📤 Uploading audio to server...")
        print("📁 Audio file: \(audioURL.lastPathComponent)")
        print("🎯 Context: \(currentContext)")
        
        isUploading = true
        
        switch currentContext {
        case .navigation:
            transcribeForNavigation(audioURL: audioURL)
            
        case .fieldInput(let fieldType):
            transcribeForField(audioURL: audioURL, fieldType:  fieldType)
        }
    }
    
    private func transcribeForNavigation(audioURL: URL) {
        voiceRepository.transcribeAudio(audioURL: audioURL)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.handleUploadCompletion(completion)
            } receiveValue: { [weak self] command in
                self?.handleVoiceCommand(command)
            }
            .store(in: &cancellables)
    }
    
    private func transcribeForField(audioURL: URL, fieldType: FieldType) {
        print("📤 Transcribing for field: \(fieldType.rawValue)")
        voiceRepository.transcribeFieldInput(audioURL: audioURL)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.handleUploadCompletion(completion)
                
                // ✅ اگر خطا رخ داد، به Home برگرد
                if case .failure(let error) = completion {
                    print("❌ Field input failed, closing sheets")
                    self?.handleFieldInputError(error, fieldType: fieldType)
                }
            } receiveValue: { [weak self] response in
                self?.handleFieldInput(response, fieldType: fieldType)
            }
            .store(in: &cancellables)
    }
    
    private func handleUploadCompletion(_ completion:  Subscribers.Completion<Error>) {
        isUploading = false
        
        switch completion {
        case . finished:
            print("✅ Upload completed successfully")
        case .failure(let error):
            handleError("خطا در آپلود", error: error)
        }
    }
    
    private func handleFieldInput(_ response: VoiceFieldResponse, fieldType: FieldType) {
        print("✅ Field input received: \(response.fieldValue)")
        
        // ✅ بررسی اینکه مقدار خالی نباشد
        guard !response.fieldValue.isEmpty else {
            print("⚠️ Empty field value received")
            handleFieldInputError(
                NSError(domain: "VoiceInput", code: -1, userInfo: [NSLocalizedDescriptionKey: "مقدار خالی دریافت شد"]),
                fieldType: fieldType
            )
            return
        }
        
        // ✅ ارسال Notification با داده
        let userInfo:  [String: Any] = [
            "fieldType": fieldType.rawValue,
            "value": response.fieldValue
        ]
        
        NotificationCenter.default.post(
            name: .voiceFieldInput,
            object: nil,
            userInfo: userInfo
        )
        
        // ✅ Reset context بعد از دریافت موفق
        resetContext()
    }
    
    // ✅ مدیریت خطای Field Input
    private func handleFieldInputError(_ error: Error, fieldType: FieldType) {
        print("❌ Field input error for \(fieldType.rawValue): \(error.localizedDescription)")
        
        // ✅ ارسال Notification برای بستن Sheets
        NotificationCenter.default.post(
            name: .voiceFieldInputError,
            object: nil,
            userInfo: [
                "fieldType": fieldType.rawValue,
                "error": error.localizedDescription
            ]
        )
        
        // ✅ بستن همه Sheets
        NotificationCenter.default.post(name: .closeAllSheets, object: nil, userInfo: nil)
        
        // ✅ Reset context
        resetContext()
        
        // ✅ نمایش پیام خطا
        errorMessage = "خطا در دریافت اطلاعات: \(error.localizedDescription)"
    }
}

// MARK: - Command Handling
extension VoiceRecognitionManager {
    
    private func handleVoiceCommand(_ command: VoiceCommand) {
        print("🎯 Handling command: \(command.localizedTitle)")
        
        let userInfo = ["command": command]
        
        switch command {
        case . charge:
            print("📢 Posting notification: . openChargeSheet")
            postNotification(.openChargeSheet, userInfo: userInfo)
            
        case .billWater, .billGas, .billElectricity, .billTelecom, .billSocialSecurity:
            print("📢 Posting notification: .openBillSheet with command: \(command.rawValue)")
            postNotification(. openBillSheet, userInfo:  userInfo)
            
        case .transfer:
            print("📢 Posting notification: .openCardToCardSheet")
            postNotification(.openCardToCardSheet, userInfo:  userInfo)
            
        case .internet:
            print("📢 Posting notification: .openInternetSheet")
            postNotification(. openInternetSheet, userInfo:  userInfo)
        
        case .exit:
            print("📢 Posting notification: .closeAllSheets")
            postNotification(.closeAllSheets, userInfo: userInfo)
            
        case .withdrawal, .statement, .help, .paymentScreen:
            handleUnimplementedCommand(command)
            
        case .unknown:
            errorMessage = "دستور شناسایی نشد.  لطفا دوباره تلاش کنید."
            print("⚠️ Unknown command received")
        }
    }

    private func postNotification(_ name:  Notification.Name, userInfo: [String: Any]?  = nil) {
        print("📤 NotificationCenter. post(name: \(name.rawValue))")
        NotificationCenter.default.post(name: name, object: nil, userInfo: userInfo)
    }
    
    private func handleUnimplementedCommand(_ command: VoiceCommand) {
        print("⚠️ \(command.localizedTitle) - not implemented yet")
        errorMessage = "این قابلیت هنوز پیاده‌سازی نشده است"
    }
}

// MARK:  - Error Handling
extension VoiceRecognitionManager {
    
    private func handleError(_ message: String, error: Error) {
        print("❌ \(message): \(error.localizedDescription)")
        DispatchQueue.main.async { [weak self] in
            self?.errorMessage = "\(message): \(error.localizedDescription)"
        }
    }
}

// MARK: - Public Control Methods
extension VoiceRecognitionManager {
    
    /// متوقف کردن موقت hotword detection (برای پخش صدا)
    func pauseHotwordDetection() {
        guard isListening else { return }
        
        stopAudioEngine()
        cancelRecognition()
        isListening = false
        
        print("⏸️ Hotword detection paused")
    }
    
    /// شروع مجدد hotword detection
    func resumeHotwordDetection() {
        guard !isListening else { return }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.startListeningForHey()
        }
        
        print("▶️ Hotword detection will resume in 0.5s")
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let openChargeSheet = Notification.Name("openChargeSheet")
    static let openBillSheet = Notification.Name("openBillSheet")
    static let openCardToCardSheet = Notification.Name("openCardToCardSheet")
    static let openInternetSheet = Notification.Name("openInternetSheet")
    static let closeAllSheets = Notification.Name("closeAllSheets")
    static let voiceFieldInput = Notification.Name("voiceFieldInput")
    static let voiceFieldInputError = Notification.Name("voiceFieldInputError") 
}
