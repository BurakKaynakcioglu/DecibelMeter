	//
	//  deneme.swift
	//  DecibelMeter
	//
	//  Created by Burak on 24.07.2024.
	//

import SwiftUI
import DSWaveformImage
import DSWaveformImageViews


struct DetailedRecordView: View {
	@ObservedObject var audioPlayer: SharedAudioPlayer
	@State var soundData: SoundItem
	@State var url: URL
	
	@State private var progress: Float64 = 0
	
	@State private var totalWidth: CGFloat = 0
	@State private var fullWidth: CGFloat = UIScreen.screenWidth - 70
	@State private var timer: Timer?
	@State private var isAnimating = false
	@State private var divider: Int?

	@State private var configuration: Waveform.Configuration = Waveform.Configuration(
		style: .gradient([.red, .yellow]))
	@State private var offset: CGFloat = UIScreen.main.bounds.width
	
	var body: some View {
		NavigationStack {
			ZStack {
				Color.backgroundMain
					.ignoresSafeArea()
				VStack {
					GeometryReader { geometry in
						WaveformView(audioURL: url, configuration: configuration)
							.offset(x: offset, y: 50)
							.frame(height: geometry.size.height * 0.45)
							.padding(.vertical, 30)
					}
					.padding(.top, 30)

					
					RoundedRectangle(cornerRadius: 15)
						.fill(Color.white.opacity(0.11))
						.frame(height: 8)
						.padding(.horizontal, 35)
						.padding(.bottom, 5)
						.overlay(alignment: .leading) {
							RoundedRectangle(cornerRadius: 15)
								.fill(LinearGradient(
									gradient: Gradient(colors: [.homeIcon1, .homeIcon2]),
									startPoint: .leading,
									endPoint: .trailing
								))
								.offset(y: -2)
								.frame(width: totalWidth, height: 8)
								.padding(.horizontal, 35)
						}
					
					RoundedRectangle(cornerRadius: 15)
						.fill(.white.opacity(0.11))
						.frame(height: UIScreen.screenHeight < 790 ? 55 : 75)
						.padding(.horizontal, 35)
						.padding(.vertical, UIScreen.screenHeight < 790 ? 0 : 5)
						.overlay {
							HStack {
								Spacer()
								Spacer()
								decibelView(decibel: soundData.avgDecibel, label: "AVG")
								Spacer()
								decibelView(decibel: soundData.minDecibel, label: "Min")
								Spacer()
								decibelView(decibel: soundData.maxDecibel, label: "Max")
								Spacer()
								timeView()
								Spacer()
								Spacer()
							}
						}
					
					Button {
						if audioPlayer.currentPlayingURL == url {
							audioPlayer.togglePlayStop()
							toggleProgress()

						} else {
							if audioPlayer.isFinished ?? false {
								withAnimation(nil) {
									totalWidth = 0
									offset = UIScreen.main.bounds.width
								}
							}
							if audioPlayer.playPressedFirstTime {
								audioPlayer.togglePlayStop()
							} else {
								audioPlayer.play(url: url)
							}
							toggleProgress()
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
							.frame(width: 65, height: 65)
							.overlay {
								Image(systemName: isAnimating ? "pause" : "play.fill")
									.resizable()
									.aspectRatio(contentMode: .fit)
									.foregroundStyle(.white)
									.frame(width: 25, height: 25)
									.offset(x: isAnimating ? 0 : 3)
							}
					}
					.padding(.top, 10)
					.padding(.bottom, 30)

				}
			}
			.onAppear {
				audioPlayer.setAudioSession()
				Task {
					progress = await getDuration(url: url)
					divider = Int(progress * 10)
				}
			}
			.onDisappear {
				audioPlayer.stop()
			}
		}
		.navigationBarTitleDisplayMode(.inline)
		.toolbar {
			ToolbarItem(placement: .principal) {
				Text(convertDateString(dateString: getLastPathComponentWithoutExtension(from: url)))
					.font(.system(size: 30))
					.foregroundStyle(.white).bold()
			}
		}
		
	}
		
	func toggleProgress() {
		if isAnimating {
				// Pause the progress
			timer?.invalidate()
			isAnimating = false
		} else {
				// Start or continue the progress
			isAnimating = true
			timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
				withAnimation(.linear(duration: 0.1)) {
					if totalWidth < fullWidth - 2 {
						offset -= UIScreen.screenWidth / CGFloat(divider!)
						totalWidth += fullWidth / CGFloat(divider!) // Progress step
					} else {
						timer?.invalidate()
						isAnimating = false
					}
				}
			}
		}
	}
	
	func timeView() -> some View {
		VStack {
			Text(timeString(from: soundData.duration))
				.font(.system(size: UIScreen.screenHeight < 790 ? 21 : 25))
				.foregroundStyle(.white)
				.fontWeight(.heavy)
			Text("Time")
				.font(.system(size: UIScreen.screenHeight < 790 ? 13 : 15))
				.foregroundStyle(.settingsText).opacity(0.7)
				.fontWeight(.medium)
		}
	}
	
	func getDuration(url: URL) async -> Float64{
		let asset = AVAsset(url: url)
		
		do {
			let duration = try await asset.load(.duration)
			let seconds = CMTimeGetSeconds(duration)
			
			return seconds
		} catch {
			return 0
		}
	}

}


//#Preview {
//	vieww()
//}

