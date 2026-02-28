//
//  SoundData.swift
//  DecibelMeter
//
//  Created by Burak on 20.07.2024.
//

import Foundation
import SwiftData

@Model
class SoundItem {
	var fileName: String
	var avgDecibel: Int
	var maxDecibel: Int
	var minDecibel: Int
	var duration: Int

	init(fileName: String, avgDecibel: Int, maxDecibel: Int, minDecibel: Int, duration: Int) {
		self.fileName = fileName
		self.avgDecibel = avgDecibel
		self.maxDecibel = maxDecibel
		self.minDecibel = minDecibel
		self.duration = duration
	}
}
