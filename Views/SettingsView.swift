//
//  SettingsView.swift
//  DecibelMeter
//
//  Created by Burak on 29.04.2024.
//

import SwiftUI

struct SettingsView: View {
	@State private var exportData = false
	@State private var autoStartOnLaunch = false
	@State private var runInBackground = false
	@State private var autoSave = false
	
    var body: some View {
		NavigationStack{
			ZStack {
				Color.backgroundMain
					.ignoresSafeArea()
				
				ScrollView {
					VStack {
						NavigationLink {
							Color.red
						} label: {
							NavigationLinkLabel(image: "Vector 8", text: "Rate Decibel Meter")
						}
						.padding(.top, 10)
						NavigationLink {
							Color.red
						} label: {
							NavigationLinkLabel(image: "Vector 7", text: "Feedback")
						}
						
						CustomDivider()
					
						CustomLabel(text: "Export Data to Health App")
						ToggleLine(value: $exportData, image: "Vector 1", text: "Export Data")
						
						CustomDivider()
						
						CustomLabel(text: "Calibration")
						NavigationLink {
							Color.red
						} label: {
							NavigationLinkLabel(image: "Vector 2", text: "Profiles")
						}
						
						CustomDivider()
						
						CustomLabel(text: "Read About Decibel Meter")
						NavigationLink {
							Color.red
						} label: {
							NavigationLinkLabel(image: "Vector 3", text: "Articles")
						}
						
						CustomDivider()
						
						CustomLabel(text: "Settings")
						ToggleLine(value: $autoStartOnLaunch, image: "Vector 4", text: "Auto-Start on Launch")
						ToggleLine(value: $runInBackground, image: "Vector 5", text: "Run in Background")
						ToggleLine(value: $autoSave, image: "Vector 6", text: "Auto-Save (30min.)")
						NavigationLink {
							Color.red
						} label: {
							NavigationLinkLabel(image: "Vector", text: "Reset Daily Noise Dose")
								.padding(.top, -4)
						}
						.padding(.bottom, 20)
					}
				}
				.scrollIndicators(.hidden)
			}
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .principal) {
					Text("Settings")
						.font(.system(size: 30))
						.foregroundStyle(.white).bold()
				}
			}
		}
	}
}

struct NavigationLinkLabel: View {
	var image: String
	var text: String
	
	var body: some View {
		HStack {
			Image(image)
				.resizable()
				.frame(width: 20, height: 20)
			Text(text)
				.font(.system(size: 17))
				.fontWeight(.medium)
				.foregroundStyle(.white)
				.padding(.leading, 3)
			Spacer()
			Image("right_arrow")
		}
		.padding(.horizontal)
		.padding(.top, 20)
	}
}

struct ToggleLine: View {
	@Binding var value: Bool
	var image: String
	var text: String
	
	var body: some View {
		HStack {
			Image(image)
				.resizable()
				.frame(width: 20, height: 20)
			Text(text)
				.frame(width: 170, alignment: .leading)
				.font(.system(size: 17))
				.fontWeight(.medium)
				.foregroundStyle(.white)
				.padding(.leading, 3)
			Spacer()
			Toggle("", isOn: $value)
				.tint(.mainColor1)
		}
		.padding(.horizontal)
		.padding(.top, 10)
	}
}

struct CustomDivider: View {
	var body: some View {
		RoundedRectangle(cornerRadius: 10)
			.strokeBorder(Color.tabBarText, lineWidth: 1)
			.frame(height: 1)
			.padding(.horizontal)
			.padding(.vertical, 10)
	}
}

struct CustomLabel: View {
	var text: String
	var body: some View {
		Text(text)
			.frame(maxWidth: .infinity, alignment: .leading)
			.foregroundStyle(.settingsText)
			.font(.system(size: 16))
			.fontWeight(.semibold)
			.padding(.horizontal)
	}
}

#Preview {
	SettingsView()
		.preferredColorScheme(.dark)
}
