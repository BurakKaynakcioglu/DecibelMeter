	//
	//  TimerManager.swift
	//  DecibelMeter
	//
	//  Created by Burak on 5.07.2024.
	//

import Foundation
import Combine

class TimerManager: ObservableObject {
	@Published var secondsElapsed = 0
	var timer: Timer?
	var isRunning = false
	
	func start() {
		if isRunning { return }
		isRunning = true
		timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
			self.secondsElapsed += 1
		}
	}
	
	func stop() {
		timer?.invalidate()
		timer = nil
		isRunning = false
	}
	
	func reset() {
		secondsElapsed = 0
	}
}
