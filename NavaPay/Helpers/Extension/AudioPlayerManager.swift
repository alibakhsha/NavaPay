//
//  AudioPlayerManager.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import Foundation
import AVFoundation
import Combine

class AudioPlayerManager: NSObject, ObservableObject {
    
    @Published var isPlaying = false
    @Published var errorMessage: String?
    
    private var audioPlayer: AVAudioPlayer?
    weak var voiceManager: VoiceRecognitionManager?
    
    override init() {
        super.init()
    }
    
    func playWelcomeSound(fileName: String = "welcome", fileExtension: String = "mp3", volume: Float = 1.0) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileExtension) else {
            print("❌ Audio file not found: \(fileName).\(fileExtension)")
            errorMessage = "فایل صوتی پیدا نشد"
            return
        }
        
        print("🎵 Found audio file: \(url.lastPathComponent)")
        playAudio(from: url, volume: volume)
    }
    
    func playAudio(from url: URL, volume: Float = 1.0, autoResumeVoice: Bool = true) {
        voiceManager?.pauseHotwordDetection()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.startPlayback(from: url, volume: volume, autoResumeVoice: autoResumeVoice)
        }
    }
    
    private func startPlayback(from url: URL, volume: Float, autoResumeVoice: Bool) {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            
            print("🔊 Current category before: \(audioSession.category.rawValue)")
            
            try audioSession.setCategory(
                .playback,
                mode: .default,
                options: [.duckOthers, .mixWithOthers]
            )
            try audioSession.setActive(true, options: [])
            
            print("🔊 Audio session configured for playback")
            
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.volume = volume
            
            let prepared = audioPlayer?.prepareToPlay() ?? false
            print("🎵 Audio prepared: \(prepared)")
            
            let playStarted = audioPlayer?.play() ?? false
            
            if playStarted {
                isPlaying = true
                print("▶️ Audio playing: \(url.lastPathComponent)")
                print("🔊 Duration: \(audioPlayer?.duration ?? 0) seconds")
                
                if autoResumeVoice {
                    let duration = audioPlayer?.duration ?? 3.0
                    DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.5) { [weak self] in
                        self?.voiceManager?.resumeHotwordDetection()
                    }
                }
            } else {
                print("❌ Failed to start audio playback")
                errorMessage = "خطا در شروع پخش صدا"
                voiceManager?.resumeHotwordDetection()
            }
            
        } catch let error as NSError {
            print("❌ Error playing audio: \(error.localizedDescription)")
            print("❌ Error domain: \(error.domain)")
            print("❌ Error code: \(error.code)")
            errorMessage = "خطا در پخش صدا"
            voiceManager?.resumeHotwordDetection()
        }
    }
    
    func stopAudio() {
        guard let player = audioPlayer else { return }
        
        player.stop()
        audioPlayer = nil
        isPlaying = false
        
        print("⏹️ Audio stopped")
    }
    
    func pauseAudio() {
        audioPlayer?.pause()
        isPlaying = false
        print("⏸️ Audio paused")
    }
    
    func resumeAudio() {
        audioPlayer?.play()
        isPlaying = true
        print("▶️ Audio resumed")
    }
}

extension AudioPlayerManager: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            print("✅ Audio finished playing successfully: \(flag)")
            
            self?.voiceManager?.resumeHotwordDetection()
        }
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            if let error = error {
                print("❌ Audio decode error: \(error.localizedDescription)")
                self?.errorMessage = "خطا در رمزگشایی صدا"
            }
            
            self?.voiceManager?.resumeHotwordDetection()
        }
    }
    
    func audioPlayerBeginInterruption(_ player: AVAudioPlayer) {
        print("⚠️ Audio interrupted")
    }
    
    func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int) {
        print("ℹ️ Audio interruption ended")
    }
}
