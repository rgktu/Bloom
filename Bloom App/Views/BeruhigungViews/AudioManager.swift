//
//  AudioManager.swift
//  Bloom App
//
//  Created by Göktu on 19.01.26.
// von Joshua bearbeitet 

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
            // Falls der Sound schon spielt -> Play/Pause
            if currentSound?.id == sound.id && player != nil {
                playPause()
                return
            }
            
            stopAndReset()
            currentSound = sound
            
            // Wir prüfen: Hat der Sound eine URL?
            guard let url = sound.fileURL else {
                // Falls keine URL da ist, suchen wir in den App-internen Dateien (Vögel, Regen etc.)
                if let bundleUrl = Bundle.main.url(forResource: sound.fileName, withExtension: "mp3") ??
                                   Bundle.main.url(forResource: sound.fileName, withExtension: "wav") {
                    loadAudio(from: bundleUrl)
                }
                return
            }

            // --- ENTSCHEIDUNG: STREAMING ODER LOKAL ---
            if url.absoluteString.hasPrefix("http") {
                // Szenario: Anderes Gerät oder App neu installiert -> STREAMING
                print("Streaming von Cloudinary...")
                DispatchQueue.global(qos: .userInitiated).async {
                    if let data = try? Data(contentsOf: url) {
                        DispatchQueue.main.async {
                            do {
                                self.player = try AVAudioPlayer(data: data)
                                self.setupAndPlay()
                            } catch { print("Streaming Fehler: \(error)") }
                        }
                    }
                }
            } else {
                // Szenario: Lied ist auf diesem Handy gespeichert -> LOKAL
                loadAudio(from: url)
            }
        }

        // Hilfsfunktion zum Laden lokaler Dateien
        private func loadAudio(from url: URL) {
            do {
                let isAccessing = url.startAccessingSecurityScopedResource()
                player = try AVAudioPlayer(contentsOf: url)
                if isAccessing { url.stopAccessingSecurityScopedResource() }
                setupAndPlay()
            } catch {
                print("Ladefehler: \(error)")
            }
        }

        // Hilfsfunktion zum Starten der Wiedergabe
        private func setupAndPlay() {
            player?.numberOfLoops = -1
            player?.prepareToPlay()
            duration = player?.duration ?? 0
            player?.play()
            isPlaying = true
            startTimer()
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
