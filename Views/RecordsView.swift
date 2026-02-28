	//
	//  RecordsView.swift
	//  DecibelMeter
	//
	//  Created by Burak on 21.07.2024.
	//

import SwiftUI
import SwiftData

struct RecordsView: View {
	@Environment(\.modelContext) var modelContext
	@Query var soundDatas: [SoundItem]
	@StateObject private var audioPlayer = SharedAudioPlayer.shared
	
	@State private var editModeOn = false
	@State private var toDelete: [SoundItem] = []
	
	var body: some View {
		NavigationStack{
			ZStack {
				Color.backgroundMain
					.ignoresSafeArea()
				ScrollView {
					ForEach(soundDatas, id: \.fileName) { soundData in
						DataRowView(audioPlayer: audioPlayer, soundData: soundData)
							.overlay {
								if editModeOn {
									if toDelete.contains(soundData) {
										RoundedRectangle(cornerRadius: 0)
											.fill(.homeIcon1.opacity(0.3))
									} else {
										RoundedRectangle(cornerRadius: 0)
											.fill(.white.opacity(0.2))
									}
								}
							}
							.onTapGesture {
								if editModeOn {
									if let index = toDelete.firstIndex(of: soundData) {
										toDelete.remove(at: index)
									} else {
										toDelete.append(soundData)
									}
								}
							}
						
						divider()
					}
				}
			}
			.onAppear {
				audioPlayer.setAudioSession()
			}
			.onDisappear {
				audioPlayer.stop()
			}
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .principal) {
					Text("Records")
						.font(.system(size: 30))
						.foregroundStyle(.white).bold()
				}
				
				ToolbarItem(placement: .topBarTrailing) {
					Button {
						if editModeOn {
							toDelete.removeAll()
						}
						editModeOn.toggle()
					} label: {
						Image(systemName: "pencil")
							.font(.system(size: 20))
							.foregroundStyle(.white)
					}
				}
				
				if editModeOn {
					ToolbarItem(placement: .topBarLeading) {
						Button {
							if toDelete.count > 0{
								deleteItem(toDelete)
								toDelete.removeAll()
								editModeOn.toggle()
							}
						} label: {
							Image(systemName: "trash")
								.font(.system(size: 20))
								.foregroundStyle(toDelete.count > 0 ? .white : .white.opacity(0.3))
						}
					}
				}
			}
		}
		.tint(.mainColor1)
	}
	
	func deleteItem(_ soundItem: [SoundItem]) {
		for item in soundItem {
			modelContext.delete(item)
		}
	}
	
	func divider() -> some View {
		RoundedRectangle(cornerRadius: 10)
			.strokeBorder(Color.tabBarText, lineWidth: 1)
			.frame(height: 1)
			.padding(.horizontal)
	}
}

#Preview {
	RecordsView()
}

struct DataRowView: View {
	@ObservedObject var audioPlayer: SharedAudioPlayer
	@State var soundData: SoundItem
	var url: URL! {
		let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
		let savedDirectory = documentsDirectory.appendingPathComponent("Saved")
		let url = findFile(named: soundData.fileName, in: savedDirectory)
		
		return url
	}
	
	var body: some View {
		ZStack {
			Color.backgroundMain
				.ignoresSafeArea()
			HStack {
				Button {
					
					if audioPlayer.currentPlayingURL == url {
						audioPlayer.stop()
					} else {
						audioPlayer.play(url: url)
					}
					
				} label: {
					RoundedRectangle(cornerRadius: 10)
						.fill(.white.opacity(0.11))
						.frame(width: 55, height: 55)
						.overlay {
							Image(systemName: audioPlayer.currentPlayingURL == url ? "pause" : "play.fill")
								.resizable()
								.aspectRatio(contentMode: .fit)
								.foregroundStyle(.mainColor1)
								.frame(width: 23, height: 23)
								.offset(x: audioPlayer.currentPlayingURL == url ? 0 : 2)
						}
				}
				NavigationLink {
					DetailedRecordView(audioPlayer: audioPlayer, soundData: soundData, url: url)
				} label: {
					VStack (spacing: 6){
						Text(convertDateString(dateString: getLastPathComponentWithoutExtension(from: url)))
							.foregroundStyle(.white)
							.font(.system(size: UIScreen.screenHeight < 790 ? 18 : 20))
						
						HStack(spacing:0) {
							Text("Avg: ")
								.foregroundStyle(.settingsText).opacity(0.6)
								.fontWeight(.medium)
							Text(String(soundData.avgDecibel))
								.foregroundStyle(.mainColor1)
								.fontWeight(.medium)
							Text(", Min: ")
								.foregroundStyle(.settingsText).opacity(0.6)
								.fontWeight(.medium)
							Text(String(soundData.minDecibel))
								.foregroundStyle(.mainColor1)
								.fontWeight(.medium)
							Text(", Max: ")
								.foregroundStyle(.settingsText).opacity(0.6)
								.fontWeight(.medium)
							Text(String(soundData.maxDecibel))
								.foregroundStyle(.mainColor1)
								.fontWeight(.medium)
						}
						.font(.system(size: UIScreen.screenHeight < 790 ? 15 : 16))
					}
					.padding(.leading, 4)
					
					Spacer()
					
					VStack(alignment: .trailing) {
						Text(timeString(from: soundData.duration))
							.font(.system(size: UIScreen.screenHeight < 790 ? 16 : 17))
							.foregroundStyle(.settingsText).opacity(0.6)
							.fontWeight(.medium)
						
						Image("right_arrow")
					}
				}
			}
			.padding(.horizontal, 15)
			.padding(.vertical, 14)
			
		}
	}
}

func getLastPathComponentWithoutExtension(from url: URL) -> String {
	let lastPathComponent = url.lastPathComponent
	let fileNameWithoutExtension = (lastPathComponent as NSString).deletingPathExtension
	return fileNameWithoutExtension
}

func findFile(named fileName: String, in directory: URL) -> URL? {
	let fileManager = FileManager.default
	
	do {
		let files = try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
		
		for fileURL in files {
			if fileURL.lastPathComponent == fileName {
				return fileURL
			}
		}
	} catch {
		print("Error: \(error)")
	}
	
	return nil
}

func convertDateString(dateString: String) -> String {
	let inputFormatter = DateFormatter()
	inputFormatter.dateFormat = "dd-MM-yyyy_HH-mm-ss"
	
	let date = inputFormatter.date(from: dateString)!
	
	let outputFormatter = DateFormatter()
	outputFormatter.dateFormat = "d MMM yyyy HH:mm:ss"
	outputFormatter.locale = Locale(identifier: "en_US_POSIX")
	
	let outputDateString = outputFormatter.string(from: date)
	return outputDateString
}
