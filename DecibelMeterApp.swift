//
//  DecibelMeterApp.swift
//  DecibelMeter
//
//  Created by Burak on 28.04.2024.
//

import SwiftUI
import SwiftData

@main
struct DecibelMeterApp: App {
	@StateObject var subscriptionManager = SubscriptionManager()
	let modelContainer: ModelContainer

	@AppStorage("ispro") static var isPro: Bool = false

	init() {
		do {
			modelContainer = try ModelContainer(for: SoundItem.self)
		} catch {
			fatalError("Could not initialize ModelContainer")
		}
	}
	
    var body: some Scene {
        WindowGroup {
            ContentView(subscriptionManager: subscriptionManager)
				.preferredColorScheme(.dark)
        }
		.modelContainer(modelContainer)
    }
}
