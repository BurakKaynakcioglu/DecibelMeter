//
//  SwiftUIView.swift
//  DecibelMeter
//
//  Created by Burak on 6.08.2024.
//

import SwiftUI

struct NotProView: View {
	@Binding var showPaywall: Bool

	var body: some View {
		ZStack {
			Color.backgroundMain
				.ignoresSafeArea()
			VStack {
				Spacer()
				
				Image(.proIcon)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.frame(width: UIScreen.screenWidth / 2.1)
				
				VStack(spacing: 5) {
					HStack(spacing: 4) {
						Text("be")
							.font(.system(size: UIScreen.screenHeight < 790 ? 25 : 28))
							.foregroundStyle(.white)
							.fontWeight(.semibold)
						Text("PRO")
							.font(.system(size: UIScreen.screenHeight < 790 ? 27 : 29))
							.fontWeight(.bold)
							.foregroundStyle(
								LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .bottom, endPoint: .top)
							)
					}
					
					Text("to Use the Camera")
						.font(.system(size: UIScreen.screenHeight < 790 ? 17 : 18))
						.foregroundStyle(.white)
						.fontWeight(.medium)
				}
				.offset(y: -10)
				
				Spacer()
				
				Button {
					withAnimation(.linear.speed(4)) {
						showPaywall = true
					}
				} label: {
					Text("Tap to be PRO")
						.font(.system(size: 20))
						.foregroundStyle(.white)
						.fontWeight(.bold)
						.padding(.vertical)
						.padding(.horizontal, 75)
						.background {
							RoundedRectangle(cornerRadius: 15)
								.fill(
									LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .top, endPoint: .bottom)
								)
						}
				}
				.padding(.bottom, 40)
				
			}
		}
	}
}

#Preview {
	NotProView(showPaywall: .constant(false))
}
