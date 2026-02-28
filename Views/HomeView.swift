	//
	//  HomeView.swift
	//  DecibelMeter
	//
	//  Created by Burak on 30.04.2024.
	//

import SwiftUI
import SwiftData
import DSWaveformImage
import DSWaveformImageViews


extension UIScreen{
	static let screenWidth = UIScreen.main.bounds.size.width
	static let screenHeight = UIScreen.main.bounds.size.height
	static let screenSize = UIScreen.main.bounds.size
}

struct HomeView: View {
	@Environment(\.modelContext) var modelContext
	@Query var soundDatas: [SoundItem]
	@ObservedObject var decibelRecorder = DecibelRecorder()
	@StateObject private var timerManager = TimerManager()
	@State var choice: Choice = .general
	@State private var presentSideMenu: Bool = false
	@State private var isPlayButtonOn = false
	@State private var saved = false
	@State private var resetButtonTapped = false
	@State private var saveAnimation = false
	
	@Binding var showPaywall: Bool
	@Binding var showAlert: Bool
	
	@State private var decibel = 0
	@State private var firstTime = true
	@State private var maxDecibel: Int = 0
	@State private var minDecibel: Int = 0
	@State private var avgDecibel: Int = 0
	@State private var avgDecibelDivider: Int = 0
	@State private var totalDecibels: Int = 0
	
	@StateObject private var audioRecorder = WaveformAudio()
	@State private var liveConfiguration: Waveform.Configuration = Waveform.Configuration(
		style: .gradient([.red, .yellow]), damping: Waveform.Damping(percentage: 0, sides: .both))
	
	var body: some View {
		ZStack {
			Color.backgroundMain
				.ignoresSafeArea()
			
			VStack {
				ZStack {
					Button {
						withAnimation {
							presentSideMenu.toggle()
						}
					} label: {
						Image(.sidebarIcon)
							.resizable()
							.aspectRatio(contentMode: .fit)
							.frame(width: 20, height: 20)
							.padding(.leading, 25)
						Spacer()
					}
					
					Spacer()
					
					HStack(spacing: 5) {
						Text("Decibel")
							.font(.system(size: 30))
							.foregroundStyle(.white).bold()
						Text("Meter")
							.font(.system(size: 28))
							.foregroundStyle(.mainColor1)
							.fontWeight(.light)
					}
				}
				
				Spacer()
				Spacer()
				
				CustomMeter(progress: CGFloat(decibel))
					.onChange(of: decibelRecorder.decibel) {
						withAnimation(Animation.default.speed(2.0)){
							decibel = decibelRecorder.decibel
						}
					}
				
				Spacer()
				
				RoundedRectangle(cornerRadius: 15)
					.fill(.white.opacity(0.11))
					.frame(height: UIScreen.screenHeight < 790 ? 55 : 75)
					.padding(.horizontal, 35)
					.padding(.vertical, UIScreen.screenHeight < 790 ? 0 : 5)
					.overlay {
						HStack {
							decibelView(decibel: avgDecibel, label: "AVG")
								.frame(width: 60)
							decibelView(decibel: minDecibel, label: "Min")
								.frame(width: 60)
							decibelView(decibel: maxDecibel, label: "Max")
								.frame(width: 60)
							timeView()
								.frame(width: 90)
						}
					}
				
				RoundedRectangle(cornerRadius: 15)
					.fill(.white.opacity(0.11))
					.frame(height: UIScreen.screenHeight < 790 ? 135 : 155)
					.padding(.horizontal, 35)
					.overlay {
						if !resetButtonTapped {
							WaveformLiveCanvas(
								samples: audioRecorder.samples,
								configuration: liveConfiguration,
								renderer: LinearWaveformRenderer(),
								shouldDrawSilencePadding: false
							)
							.padding(.vertical, 5)
							.padding(.horizontal, 35)
						}
					}
				
				Spacer()
				
				HStack(spacing: 30) {
					Button {
						if isPlayButtonOn {
							playButtonTapped()
						}
						reset()
						resetButtonTapped = true
					} label: {
						Circle()
							.fill(Color.white.opacity(0.2))
							.frame(width: 50, height: 50)
							.overlay {
								Image(systemName: "arrow.clockwise")
									.resizable()
									.aspectRatio(contentMode: .fit)
									.frame(width: 23, height: 23)
									.foregroundStyle(.mainColor1)
							}
					}
					
					Button {
						Task {
							playButtonTapped()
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
								Image(systemName: isPlayButtonOn == true ? "pause" : "play.fill")
									.resizable()
									.aspectRatio(contentMode: .fit)
									.foregroundStyle(.white)
									.frame(width: 25, height: 25)
									.offset(x: isPlayButtonOn == true ? 0 : 3)
							}
					}
					.animation(.easeInOut(duration: 0.05), value: isPlayButtonOn)
					
					Button {
						if DecibelMeterApp.isPro || soundDatas.isEmpty {
							if isPlayButtonOn {
								playButtonTapped()
							}
							
							if let url = decibelRecorder.url {
								if let fileName = moveFile(from: url, to: setAudioFileName()) {
									let data = SoundItem(fileName: fileName, avgDecibel: avgDecibel, maxDecibel: maxDecibel, minDecibel: minDecibel, duration: timerManager.secondsElapsed)
									modelContext.insert(data)
								}
							}else {
								return
							}
							
							saved = true
							saveAnimation = true
							DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
								withAnimation {
									saveAnimation = false
								}
							}
						} else {
							if isPlayButtonOn {
								playButtonTapped()
							}
							
							withAnimation(.linear.speed(4)) {
								showAlert = true
							}
						}
					} label: {
						Circle()
							.fill(Color.white.opacity(0.2))
							.frame(width: 50, height: 50)
							.overlay {
								if saveAnimation {
									Image(systemName: "checkmark")
										.resizable()
										.aspectRatio(contentMode: .fit)
										.frame(width: 23, height: 23)
										.foregroundStyle(.mainColor1)
								} else {
									Image(.downloadIcon)
										.resizable()
										.aspectRatio(contentMode: .fit)
										.frame(width: 23, height: 23)
										.foregroundStyle(.mainColor1)
								}
							}
					}
				}
				
				Spacer()
			}
			
			SideView(isShowing: $presentSideMenu, choice: $choice, showPaywall: $showPaywall, direction: .leading)
			
		}
		.onAppear {
			decibelRecorder.setAudioSession()
		}
		.onDisappear {
			print("HomeView disappeared")
			decibelRecorder.stopClick()
		}
		.onChange(of: decibelRecorder.decibel) {
			if decibelRecorder.decibel > maxDecibel {
				maxDecibel = decibelRecorder.decibel
				
				if firstTime {
					minDecibel = decibelRecorder.decibel
					firstTime = false
				}
			}
			if decibelRecorder.decibel < minDecibel {
				minDecibel = decibelRecorder.decibel
			}
			updateAverageDecibel(decibelRecorder.decibel)
		}
	}
	
	
	func timeView() -> some View {
		VStack {
			Text(timeString(from: timerManager.secondsElapsed))
				.font(.system(size: UIScreen.screenHeight < 790 ? 21 : 25))
				.foregroundStyle(.white)
				.fontWeight(.heavy)
			Text("Time")
				.font(.system(size: UIScreen.screenHeight < 790 ? 13 : 15))
				.foregroundStyle(.settingsText).opacity(0.7)
				.fontWeight(.medium)
		}
	}
	
	private func updateAverageDecibel(_ newValue: Int) {
		totalDecibels += newValue
		avgDecibelDivider += 1
		avgDecibel = totalDecibels / avgDecibelDivider
	}
	
	private func setAudioFileName() -> String {
		let date = Date()
		let dateFormatter = DateFormatter()
		dateFormatter.dateFormat = "dd-MM-yyyy_HH-mm-ss"
		let formattedDate = dateFormatter.string(from: date)
		
		return formattedDate + ".aiff"
	}
	
	func moveFile(from sourceURL: URL, to destinationFileName: String) -> String? {
		let fileManager = FileManager.default
		
		guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
			print("Documents directory not found.")
			return nil
		}
		
		let savedDirectory = documentsDirectory.appendingPathComponent("Saved")
		
		if !fileManager.fileExists(atPath: savedDirectory.path) {
			do {
				try fileManager.createDirectory(at: savedDirectory, withIntermediateDirectories: true, attributes: nil)
			} catch {
				print("Error creating folder: \(error)")
				return nil
			}
		}
		
		let destinationURL = savedDirectory.appendingPathComponent(destinationFileName)
		
		do {
			try fileManager.moveItem(at: sourceURL, to: destinationURL)
			print("File moved successfully: \(destinationURL.path)")
			return destinationFileName
		} catch {
			print("An error occurred while moving the file: \(error)")
			return nil
		}
	}
	
	func reset() {
		decibelRecorder.setAgain()
		timerManager.reset()
		firstTime = true
		maxDecibel = 0
		minDecibel = 0
		avgDecibel = 0
		avgDecibelDivider = 0
		totalDecibels = 0
		isPlayButtonOn = false
		decibel = 0
	}
	
	func playButtonTapped() {
		if saved {
			withAnimation(Animation.default.speed(2.0)){
				reset()
			}
			saved = false
		}
		resetButtonTapped = false
		withAnimation {
			isPlayButtonOn.toggle()
			audioRecorder.isRecording.toggle()
			if decibelRecorder.isRecording {
				decibelRecorder.pauseClick()
				timerManager.stop()
			} else {
				decibelRecorder.recordClick()
				timerManager.start()
			}
		}
	}
}

func timeString(from seconds: Int) -> String {
	let minutes = seconds / 60
	let remainingSeconds = seconds % 60
	return String(format: "%02d:%02d", minutes, remainingSeconds)
}

#Preview {
	HomeView(choice: .general, showPaywall: .constant(false), showAlert: .constant(false))
}

func decibelView(decibel: Int, label: String) -> some View {
	VStack {
		Text(String(decibel))
		.font(.system(size: UIScreen.screenHeight < 790 ? 21 : 25))
		.foregroundStyle(.white)
		.fontWeight(.heavy)
		Text(String(label))
		.font(.system(size: UIScreen.screenHeight < 790 ? 13 : 15))
		.foregroundStyle(.settingsText).opacity(0.7)
		.fontWeight(.medium)
	}
}
