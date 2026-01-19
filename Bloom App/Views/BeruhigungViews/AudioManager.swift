//
//  AudioManager.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
//

import Foundation
import AVFoundation
import Combine

class AudioManager: ObservableObject {
    var player: AVAudioPlayer?
    
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var currentSound: Sound? // Speichert den aktiven Sound
    
    private var timer: Timer?

    func startPlayer(sound: Sound) {
        // Falls bereits dieser Sound spielt, nur Play/Pause
        if currentSound?.id == sound.id && player != nil {
            playPause()
            return
        }
        
        currentSound = sound
        let finalURL: URL?
        
        if let url = sound.fileURL {
            let _ = url.startAccessingSecurityScopedResource()
            finalURL = url
        } else {
            finalURL = Bundle.main.url(forResource: sound.fileName, withExtension: "mp3")
        }

        guard let url = finalURL else { return }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            duration = player?.duration ?? 0
            player?.play()
            isPlaying = true
            startTimer()
        } catch {
            print("Fehler beim Abspielen: \(error)")
        }
    }

    func playPause() {
        guard let player = player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            player.play()
            isPlaying = true
            startTimer()
        }
    }
    
    func skip(direction: Int, allTracks: [Sound]) {
        guard let current = currentSound,
              let currentIndex = allTracks.firstIndex(where: { $0.id == current.id }) else { return }
        
        let nextIndex = (currentIndex + direction + allTracks.count) % allTracks.count
        startPlayer(sound: allTracks[nextIndex])
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.currentTime = self?.player?.currentTime ?? 0
        }
    }
    
    func seek(to time: TimeInterval) {
        player?.currentTime = time
    }
}
