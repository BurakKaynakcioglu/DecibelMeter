//
//  SaveAlert.swift
//  DecibelMeter
//
//  Created by Burak on 6.08.2024.
//

import SwiftUI

struct SaveAlert: View {
	@Binding var showAlert: Bool
	@Binding var showPaywall: Bool

    var body: some View {
		ZStack {
			Color.black.opacity(0.6)
				.ignoresSafeArea()
			
			VStack {
				Group {
					Text("Be ") +
					Text("PRO ").fontWeight(.heavy) +
					Text("to save more record")
				}
					.foregroundStyle(.white)
					.font(.system(size: 21))
					.fontWeight(.medium)
					.padding(.horizontal, 7)
				
				RoundedRectangle(cornerRadius: 15)
					.fill(.tabBarText)
					.frame(maxWidth: .infinity, maxHeight: 2)
				
				Button {
					withAnimation(.linear.speed(4)) {
						showPaywall = true
						showAlert = false
					}
				} label: {
					Text("Tap to be PRO")
						.foregroundStyle(
							LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .bottom, endPoint: .top)
						)
						.font(.system(size: 24))
						.fontWeight(.bold)
						.padding(.vertical, 12)
						.frame(maxWidth: .infinity)
				}
				
				RoundedRectangle(cornerRadius: 15)
					.fill(.tabBarText)
					.frame(maxWidth: .infinity, maxHeight: 2)
				
				Button {
					showAlert = false
				} label: {
					Text("Close")
						.foregroundStyle(.settingsText)
						.font(.system(size: 20))
						.fontWeight(.bold)
						.padding(.vertical, 12)
						.frame(maxWidth: .infinity)
				}
			}
			.padding(.vertical)
			.background {
				RoundedRectangle(cornerRadius: 10)
					.fill(.backgroundMain)
					.shadow(radius: 8)
				
			}
			.padding(.horizontal, 30)
		}
	}
}

#Preview {
	SaveAlert(showAlert: .constant(false), showPaywall: .constant(false))
}
