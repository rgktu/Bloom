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
    @Published var currentSound: Sound?
    
    private var timer: Timer?

    func startPlayer(sound: Sound) {
        // Falls bereits dieser Sound spielt, nur Play/Pause
        if currentSound?.id == sound.id && player != nil {
            playPause()
            return
        }
        
        stopAndReset()
        currentSound = sound
        let finalURL: URL?
        
        if let url = sound.fileURL {
            let _ = url.startAccessingSecurityScopedResource()
            finalURL = url
        } else {
            // PRÜFUNG: Sucht erst nach .mp3, falls nicht gefunden nach .wav
            if let mp3Url = Bundle.main.url(forResource: sound.fileName, withExtension: "mp3") {
                finalURL = mp3Url
            } else if let wavUrl = Bundle.main.url(forResource: sound.fileName, withExtension: "wav") {
                finalURL = wavUrl
            } else {
                finalURL = nil
                print("Datei \(sound.fileName) wurde weder als mp3 noch als wav gefunden!")
            }
        }

        guard let url = finalURL else { return }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            
            // BONUS: Unendliche Wiedergabe aktivieren (ideal für Lagerfeuer/Regen)
            player?.numberOfLoops = -1
            
            player?.prepareToPlay()
            duration = player?.duration ?? 0
            currentTime = 0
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
        self.currentTime = 0
        startPlayer(sound: allTracks[nextIndex])
    }
    
    private func stopAndReset() {
        player?.stop()
        player = nil
        currentTime = 0
        timer?.invalidate()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.player else { return }
            self.currentTime = player.currentTime
        }
    }
    
    func seek(to time: TimeInterval) {
        player?.currentTime = time
        currentTime = time
    }
}
