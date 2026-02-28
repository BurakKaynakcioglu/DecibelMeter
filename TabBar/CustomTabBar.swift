//
//  TabBar.swift
//  DecibelMeter
//
//  Created by Burak on 28.04.2024.
//

import SwiftUI

enum Tab: String, CaseIterable {
	case Camera = "Camera"
	case Records = "Records"
	case Home = "Home"
	case Test = "Test"
	case Settings = "Settings"
}

let tabIcons = ["Camera", "Records", "Home", "Test", "Settings"]

struct CustomTabBar: View {
	@Binding var selectedTab: Tab
	
	var body: some View {
		HStack {
			TabBarIcon(tab: .Camera, selectedTab: $selectedTab)
			TabBarIcon(tab: .Records, selectedTab: $selectedTab)
			TabBarIcon(tab: .Home, selectedTab: $selectedTab)
			TabBarIcon(tab: .Test, selectedTab: $selectedTab)
			TabBarIcon(tab: .Settings, selectedTab: $selectedTab)
		}
		.padding(.top)
		.padding(.bottom, 5)
		.background(.tabBar)
		.shadow(radius: 10)
	}

}

struct TabBarIcon: View {
	var tab: Tab
	@Binding var selectedTab: Tab

	var body: some View {
		Button {
			withAnimation {
				selectedTab = tab
			}
		} label: {
			Spacer()
			if tab == .Home {
				ZStack {
					Circle()
						.fill(
							LinearGradient(
								gradient: Gradient(colors: [.homeIcon1, .homeIcon2]),
								startPoint: .top,
								endPoint: .bottomTrailing
							)
						)
						.frame(width: 66, height: 66)
						.overlay {
							Image(tab.rawValue)
						}
						.offset(y: selectedTab == tab ? -8 : 0)
					
					RoundedRectangle(cornerRadius: 33)
						.stroke(selectedTab == tab ? .white : .clear, lineWidth: 1.0)
						.frame(width: 66, height: 66)
						.offset(y: selectedTab == tab ? -8 : 0)
				}
			} else {
				Image(tab.rawValue)
					.resizable()
					.renderingMode(.template)
					.foregroundStyle(selectedTab == tab ? .homeIcon1 : .tabBarText)
					.frame(width: 28, height: 28)
			}
			Spacer()
		}
	}
}

#Preview {
	CustomTabBar(selectedTab: .constant(.Home))
}
