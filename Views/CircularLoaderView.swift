//
//  denemeee.swift
//  DecibelMeter
//
//  Created by Burak on 6.08.2024.
//

import SwiftUI



#Preview {
	CircularLoaderView()
}

struct CircularLoaderView: View {
	@State private var animate = false
	
	let gradient = LinearGradient(
		stops: [
			Gradient.Stop(color: .homeIcon1, location: 0.1),
			Gradient.Stop(color: .homeIcon1.opacity(0.8), location: 0.4),
			Gradient.Stop(color: .homeIcon1.opacity(0.4), location: 0.8)
		],
		startPoint: .leading,
		endPoint: .trailing
	)
	
	var body: some View {
		Circle()
			.stroke(gradient, lineWidth: 6)
			.frame(width: 40, height: 40)
			.rotationEffect(Angle(degrees: animate ? 360 : 0))
			.animation(
				.linear(duration: 1)
				.repeatForever(autoreverses: false),
				value: animate
			)
			.onAppear {
				withAnimation {
					animate.toggle()
				}
			}
	}
}
