import Foundation
import AVFoundation
import AudioToolbox
import UIKit

class SoundManager {
    static let shared = SoundManager()

    private var audioEngine: AVAudioEngine?
    private var isMuted: Bool = false

    private init() {
        setupAudioSession()
    }

    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }

    // Play subtle touch click
    static func playClick() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        AudioServicesPlaySystemSound(1104) // iOS keyboard / tap sound
    }

    // Play lively bubble pop sound
    static func playPop() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        AudioServicesPlaySystemSound(1057) // Tock / pop sound
    }

    // Play magical sparkle sound
    static func playSparkle() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        AudioServicesPlaySystemSound(1016) // Tweet / sparkle chime
    }

    // Play celebration fanfare
    static func playFanfare() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
        AudioServicesPlaySystemSound(1025) // Fanfare fanfare chime
    }

    // Play toy whistle / cheer
    static func playWhistle() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        generator.impactOccurred()
        AudioServicesPlaySystemSound(1022) // Bell
    }

    // Play police / emergency siren
    static func playSiren() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
        AudioServicesPlaySystemSound(1005) // Alarm pulse
    }

    // Play xylophone note (0 to 7: C, D, E, F, G, A, B, C)
    static func playXylophone(note: Int) {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        
        // Map 8 notes to distinctive pleasant iOS system bells
        let soundIDs: [SystemSoundID] = [1052, 1053, 1054, 1055, 1103, 1104, 1105, 1016]
        let safeIndex = max(0, min(soundIDs.count - 1, note))
        AudioServicesPlaySystemSound(soundIDs[safeIndex])
    }
}
