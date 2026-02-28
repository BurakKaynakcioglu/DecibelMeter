	//
	//  ContentView.swift
	//  DecibelMeter
	//
	//  Created by Burak on 28.04.2024.
	//

import SwiftUI

struct ContentView: View {
	@ObservedObject var subscriptionManager: SubscriptionManager
	@State private var selectedTab: Tab = .Home
	@State private var showPaywall = false
	@State private var showAlert = false
	
	
	var body: some View {
		ZStack {
			VStack(spacing: 0) {
				switch selectedTab {
					case .Camera:
						if DecibelMeterApp.isPro {
							PhotoView(selectedTab: $selectedTab)
								.transition(.identity)
						} else {
							NotProView(showPaywall: $showPaywall)
								.transition(.identity)
						}
					case .Records:
						RecordsView()
							.transition(.identity)
					case .Home:
						HomeView(showPaywall: $showPaywall, showAlert: $showAlert)
							.transition(.identity)
					case .Test:
						HearTestView()
							.transition(.identity)
					case .Settings:
						SettingsView()
							.transition(.identity)
				}
				
				if !(DecibelMeterApp.isPro && selectedTab == .Camera) {
					CustomTabBar(selectedTab: $selectedTab)
				}
			}
			
			if showPaywall {
				PaywallView(subscriptionManager: subscriptionManager, showPaywall: $showPaywall)
			}
			
			if showAlert {
				SaveAlert(showAlert: $showAlert, showPaywall: $showPaywall)
			}
		}
	}
}


#Preview {
	ContentView(subscriptionManager: SubscriptionManager())
}
