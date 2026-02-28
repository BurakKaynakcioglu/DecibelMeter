//
//  HearTestView.swift
//  DecibelMeter
//
//  Created by Burak on 27.07.2024.
//

import SwiftUI

import SwiftUI
import AVFoundation

struct HearTestView: View {
	@StateObject private var audioPlayer = SharedAudioPlayer.shared
	@State private var currentTime: Double = 0.0
	@State private var isPlayButtonOn: Bool = false
	private let url = Bundle.main.url(forResource: "HearingTest", withExtension: ".mp3")
	
	var body: some View {
		NavigationStack {
			
			ZStack {
				Color.backgroundMain
					.ignoresSafeArea()
				VStack {
					
					Spacer()
					
					Spacer()
					
					RoundedRectangle(cornerRadius: 15)
						.fill(.white.opacity(0.11))
						.frame(height: UIScreen.screenHeight < 790 ? 180 : 190)
						.padding(.horizontal, UIScreen.screenHeight < 790 ? 30 : 35)
						.overlay {
							VStack {
								infoView("17,000Hz or more is average for a person in twenties.")
								infoView("16,000Hz is average for a person in thirties.")
								infoView("12,000Hz or more is average for a person in fifties.")
							}
						}
					
					
					
					RoundedRectangle(cornerRadius: 15)
						.fill(.white.opacity(0.11))
						.frame(height: UIScreen.screenHeight < 790 ? 75 : 80)
						.padding(.horizontal, UIScreen.screenHeight < 790 ? 30 : 35)
						.overlay {
							VStack {
								Text(String(format: "%.0f", currentTime * 333.325))
									.font(.system(size: UIScreen.screenHeight < 790 ? 28 : 32))
									.foregroundStyle(.white)
									.fontWeight(.heavy)
								
								Text("Hertz")
									.font(.system(size: UIScreen.screenHeight < 790 ? 16 : 18))
									.foregroundStyle(.settingsText).opacity(0.7)
									.fontWeight(.medium)
							}
						}
					
					
					Spacer()
					Button {
						if isPlayButtonOn {
							audioPlayer.stop()
						} else {
							audioPlayer.play(url: url!)
							startTimer()
						}
						withAnimation(nil) {
							isPlayButtonOn.toggle()
						}
					} label: {
						Circle()
							.fill(
								LinearGradient(
									gradient: Gradient(colors: [.homeIcon1, .homeIcon2]),
									startPoint: .top,
									endPoint: .bottomTrailing
								)
							)
							.frame(width: 95, height: 95)
							.overlay {
								Image(systemName: isPlayButtonOn == true ? "pause" : "play.fill")
									.resizable()
									.aspectRatio(contentMode: .fit)
									.foregroundStyle(.white)
									.frame(width: 38, height: 38)
									.offset(x: isPlayButtonOn == true ? 0 : 3)
							}
					}
					
					Spacer()
					
					
					
					
				}
			}
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .principal) {
					Text("Hearing Test")
						.font(.system(size: 30))
						.foregroundStyle(.white).bold()
				}
			}
		}
		.onAppear {
			audioPlayer.setAudioSession()
		}
		.onDisappear {
			audioPlayer.stop()
		}
	}
	
	func startTimer() {
		Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
			if let currentTime = audioPlayer.player?.currentTime() {
				self.currentTime = CMTimeGetSeconds(currentTime)
			}
		}
	}
	
	
	func infoView(_ str: String) -> some View {
		HStack {
			Circle()
				.fill(Color.settingsText)
				.frame(width: 7, height: 7)
			Text(str)
				.multilineTextAlignment(.leading)
				.foregroundStyle(.settingsText)
				.font(.system(size: 17))
				.fontWeight(.semibold)
		}
		.padding(.horizontal, 35)
	}
}



#Preview {
    HearTestView()
}
