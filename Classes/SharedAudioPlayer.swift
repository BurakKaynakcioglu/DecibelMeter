//
//  SharedAudioPlayer.swift
//  DecibelMeter
//
//  Created by Burak on 24.07.2024.
//

import Foundation
import AVFoundation

class SharedAudioPlayer: ObservableObject {
	static let shared = SharedAudioPlayer()
	@Published var player: AVPlayer?
	private var timer: Timer?
	@Published var currentPlayingURL: URL?
	@Published var isFinished: Bool?
	
	@Published var playPressedFirstTime: Bool = false
	
	func setAudioSession() {
		let audioSession = AVAudioSession.sharedInstance()
		do {
			try audioSession.setCategory(.playback, mode: .default)
			try audioSession.setActive(true)
			print("Audio session set successfully.")
		} catch {
			print("Failed to set audio session: \(error.localizedDescription)")
		}
	}
	
	func play(url: URL) {
		stopTimer()
		player?.pause()
		player = nil
		
		player = AVPlayer(url: url)
		
		startTimer()
		
		player?.play()
		isFinished = false
		
		currentPlayingURL = url
		
		playPressedFirstTime = true
	}
	
	func togglePlayStop() {
		guard let player = self.player else { return }

		if player.timeControlStatus == .playing {
			player.pause()
			timer?.invalidate()
		} else {
			player.play()
			startTimer()
		}
	}
	
	func stop() {
		stopTimer()
		
		player?.pause()
		player = nil
		
		currentPlayingURL = nil
		playPressedFirstTime = false
	}
	
	
	private func startTimer() {
		timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
			guard let self = self else { return }
			
			if let duration = self.player?.currentItem?.duration, duration.isValid {
				let currentTime = self.player?.currentTime() ?? CMTime.zero
				if currentTime >= duration {
					self.stop()
					self.isFinished = true
				}
			}
		}
	}
	
	private func stopTimer() {
		timer?.invalidate()
		timer = nil
		
	}
}
