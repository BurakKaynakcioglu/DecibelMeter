//
//  deneme.swift
//  DecibelMeter
//
//  Created by Burak on 30.04.2024.
//

import SwiftUI

struct CustomMeter : View {
	let colors = [Color(.orange),Color(.yellow)]
	var progress : CGFloat = 30
	
	var body: some View{
		ZStack {
			Meter(progress: progress)
			HStack(spacing: 3) {
				Text(String(format: "%.0f", progress))
					.font(.system(size: UIScreen.screenHeight < 790 ? 28 : 35))
					.foregroundStyle(.white)
					.fontWeight(.heavy)
				Text("dB")
					.font(.system(size: UIScreen.screenHeight < 790 ? 15 : 18))
					.foregroundStyle(.settingsText).opacity(0.7)
					.fontWeight(.medium)
					.offset(y: 5)
			}
			.offset(
				x: 5,
				y: UIScreen.screenHeight < 790 ? 92 : 110
			)
		}
	}
}


struct Meter : View {
	let colors = [Color(.homeIcon1),Color(.homeIcon2)]
	var progress : CGFloat
	
	var body: some View{
		
		ZStack{
			ZStack{
				Circle()
					.trim(from: 0, to: 0.8)
					.stroke(Color.white.opacity(0.2), style: StrokeStyle(lineWidth: 25, lineCap: .round))
					.frame(
						width: UIScreen.screenHeight < 790 ? 180 : 220,
						height: UIScreen.screenHeight < 790 ? 180: 220
					)
				
				Circle()
					.trim(from: 0, to: self.setProgress())
					.stroke(LinearGradient(gradient: .init(colors: self.colors), startPoint: .trailing, endPoint: .top), style: StrokeStyle(lineWidth: 25, lineCap: .round))
					.frame(
						width: UIScreen.screenHeight < 790 ? 180 : 220,
						height: UIScreen.screenHeight < 790 ? 180: 220
					)
			}
			.rotationEffect(.init(degrees: 126))
			
			ForEach(7..<54, id: \.self){ i in
				Rectangle()
					.fill(.settingsText)
					.frame(
						width: UIScreen.screenHeight < 790 ? 2 : 2,
						height: UIScreen.screenHeight < 790 ? 6: 8
					)
					.offset(y: UIScreen.screenHeight < 790 ? 70 : 85)
					.rotationEffect(.init(degrees: Double(i) * 6))
			}
			
			ForEach(1..<10, id: \.self){ i in
				Rectangle()
					.fill(.homeIcon1)
					.frame(
						width: UIScreen.screenHeight < 790 ? 3 : 3,
						height: UIScreen.screenHeight < 790 ? 7: 10
					)
					.offset(y: UIScreen.screenHeight < 790 ? 70 : 85)
					.rotationEffect(.init(degrees: Double(i) * 36))
			}
			
			ZStack(alignment: .bottom) {
				Circle()
					.fill(Color.white.opacity(0.2))
					.frame(width: 28, height: 28)
					.offset(y: 4)

				RoundedRectangle(cornerRadius: 10)
					.fill(self.colors[0])
					.frame(
						width: UIScreen.screenHeight < 790 ? 9 : 12,
						height: UIScreen.screenHeight < 790 ? 84: 101
					)
				
				Circle()
					.fill(self.colors[0])
					.frame(width: 20, height: 20)
				
				Circle()
					.fill(Color.white)
					.frame(width: 10, height: 20)
			}
			.offset(y: UIScreen.screenHeight < 790 ? -33 : -41)
			.rotationEffect(.init(degrees: -144))
			.rotationEffect(.init(degrees: self.setArrow()))
		}
	}
	
	func setProgress()->CGFloat{
		let temp = self.progress / 1.5
		return temp * 0.01
	}
	
	func setArrow()->Double{
		let temp = self.progress / 75
		return Double(temp * 180)
	}
}


#Preview {
	CustomMeter()
}
