import SwiftUI
import AVFoundation
import UIKit

struct PhotoView: View {
	@ObservedObject var camera = CameraModel()
	@ObservedObject var decibelRecorder = DecibelRecorder()
	@Binding var selectedTab: Tab
	
	@State private var firstTime = true
	@State private var maxDecibel: Int = 0
	@State private var minDecibel: Int = 0
	
	@State private var finalDecibel: Int = 0
	@State private var finalMaxDecibel: Int = 0
	@State private var finalMinDecibel: Int = 0
	
	@State private var image: UIImage?
	
	@State private var readyToShow = false
	
	var body: some View {
		ZStack {
			if !readyToShow {
				CircularLoaderView()
			} else {
				GeometryReader { proxy in
					let size = proxy.size
					CameraPreview(camera: camera, size: size)
				}
				
				VStack {
					DecibelLabel(decibel: decibelRecorder.decibel, maxDecibel: maxDecibel, minDecibel: minDecibel)
					
					Spacer()
					
					HStack {
						if !camera.isTaken {
							Button {
								decibelRecorder.pauseClick()
								camera.takePic()
							} label: {
								ZStack {
									Circle()
										.fill(.white)
										.frame(width: 65, height: 65)
									Circle()
										.stroke(.white, lineWidth: 2)
										.frame(width: 70, height: 70)
								}
								.padding(.bottom, 10)
							}
						}
					}
				}
				
				HStack {
					Button {
						selectedTab = .Home
						camera.session.stopRunning()
					} label: {
						Text("Back")
							.foregroundStyle(.black)
							.fontWeight(.semibold)
							.padding(.vertical, 10)
							.padding(.horizontal, 20)
							.background(.white)
							.clipShape(Capsule())
							.padding(.leading)
							.padding(.bottom, 10)
					}
					Spacer()
				}
				.frame(maxHeight: .infinity, alignment: .bottom)
				
				if camera.dataTaken {
					let image = UIImage(data: camera.picData)!
					
					ZStack {
						GeometryReader { proxy in
							let size = proxy.size
							
							Image(uiImage: image)
								.resizable()
								.scaledToFill()
								.frame(width: size.width, height: size.height)
								.clipped()
								.onAppear {
									self.image = image
								}
						}
						
						VStack {
							DecibelLabel(decibel: decibelRecorder.decibel, maxDecibel: maxDecibel, minDecibel: minDecibel)
							
							if camera.isTaken {
								HStack {
									Spacer()
									
									Button {
										camera.reTake()
										decibelRecorder.recordClick()
										firstTime = true
										camera.dataTaken = false
										maxDecibel = 0
										minDecibel = 0
									} label: {
										Image(systemName: "arrow.triangle.2.circlepath.camera")
											.foregroundStyle(.black)
											.padding()
											.background(.white)
											.clipShape(Circle())
											.padding(.trailing)
											.padding(.top, 10)
									}
								}
							}
							Spacer()
						}
						
						HStack {
							Button {
								selectedTab = .Home
								camera.session.stopRunning()
							} label: {
								Text("Back")
									.foregroundStyle(.black)
									.fontWeight(.semibold)
									.padding(.vertical, 10)
									.padding(.horizontal, 20)
									.background(.white)
									.clipShape(Capsule())
									.padding(.leading)
									.padding(.bottom, 10)
							}
							Spacer()
							
							Button {
								camera.saveCombinedImage(view: self.contentToSave)
							} label: {
								Text(camera.isSaved ? "Saved" : "Save")
									.foregroundStyle(.black)
									.fontWeight(.semibold)
									.padding(.vertical, 10)
									.padding(.horizontal, 20)
									.background(.white)
									.clipShape(Capsule())
									.padding(.trailing)
									.padding(.bottom, 10)
							}
						}
						.frame(maxHeight: .infinity, alignment: .bottom)
					}
				}
			}
		}
		.onDisappear {
			print("PhotoView disappeared")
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
		}
		.task {
			camera.Check()
			decibelRecorder.setAudioSession()
			decibelRecorder.recordClick()
			readyToShow = true
		}
	}
	
	var contentToSave: some View {
		ZStack {
			Image(uiImage: image!)
				.resizable()
				.scaledToFill()
				.ignoresSafeArea()
			
			VStack {
				DecibelLabel(decibel: decibelRecorder.decibel, maxDecibel: maxDecibel, minDecibel: minDecibel)
				Spacer()
			}
		}
	}
}


struct DecibelLabel: View {
	var decibel: Int
	var maxDecibel: Int
	var minDecibel: Int
	
	var body: some View {
		HStack {
			Text(String(decibel))
				.font(.system(size: 75))
				.fontWeight(.bold)
				.foregroundStyle(.white)
				.padding(.leading, 25)
			Text("dB")
				.font(.system(size: 35))
				.fontWeight(.semibold)
				.foregroundStyle(.white)
			
			Spacer()
			
			VStack(alignment: .leading) {
				Group {
					Text("MIN: \(minDecibel)")
					Text("MAX: \(maxDecibel)")
				}
				.font(.system(size: 24))
				.fontWeight(.semibold)
				.foregroundStyle(.white)
			}
			.padding(.trailing, 20)
			
		}
		.padding(.vertical, 5)
		.background(.black.opacity(0.6))
	}
}
