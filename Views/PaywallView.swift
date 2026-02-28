//
//  PaywallView.swift
//  DecibelMeter
//
//  Created by Burak on 1.08.2024.
//

import SwiftUI
import StoreKit

private enum choice : String, CaseIterable {
	case week = "week"
	case month = "month"
	case year = "year"
}


struct PaywallView: View {
	@ObservedObject var subscriptionManager: SubscriptionManager
	@State private var product: Product?
	@State private var choice: choice?
	@Binding var showPaywall: Bool
	
	var sortedSubscriptions: [Product] {
	 subscriptionManager.subscriptions.sorted { (first, second) -> Bool in
		 let order = ["premium.weekly", "premium.monthly", "premium.yearly"]
		 guard let firstIndex = order.firstIndex(of: first.id),
			   let secondIndex = order.firstIndex(of: second.id) else {
			 return false
		 }
		 return firstIndex < secondIndex
	 }
 }
	
	var body: some View {
		ZStack(alignment: .topTrailing) {
			Color.backgroundMain
				.ignoresSafeArea()
			
			VStack {
				Spacer()

				Image(.proIcon)
					.resizable()
					.aspectRatio(contentMode: .fit)
					.padding(.horizontal, 80)
					
				VStack(spacing: 10) {
					HStack(spacing: 4) {
						Text("Decibel")
							.font(.system(size: 30))
							.foregroundStyle(.white)
							.fontWeight(.semibold)
						Text("Meter")
							.font(.system(size: 30))
							.fontWeight(.bold)
							.foregroundStyle(.mainColor1)
					}
					
					Text("Unlimited access to all features")
						.font(.system(size: 18))
						.foregroundStyle(.settingsText)
						.fontWeight(.medium)
				}
				
				VStack {
					HStack {
						featureView("Use Unlimitedly", .vectorP3)
						featureView("Add Free", .vectorP1)
					}
					HStack {
						featureView("Unlimited Save", .vector6)
						featureView("Use Camera", .camera)

					}
				}
				.padding(.vertical)
			
				HStack(spacing: 10) {
					ForEach(sortedSubscriptions) { product in
						if product.id == "premium.weekly" {
							chargeView("FREE TRIAL", product.displayPrice, "Week", choice == .week)
								.onTapGesture {
									choice = .week
									self.product = product
								}
						}
						if product.id == "premium.monthly" {
							chargeView("BEST OFFER", product.displayPrice, "Month", choice == .month)
								.onTapGesture {
									choice = .month
									self.product = product
								}
						}
						if product.id == "premium.yearly" {
							chargeView("POPULAR", product.displayPrice, "Year", choice == .year)
								.onTapGesture {
									choice = .year
									self.product = product
								}
						}
					}
				}
				
				Spacer()

				
				VStack {
					Text("Lorem ipsum dolor sit amet, consectetur.")
						.font(.system(size: 16))
						.foregroundStyle(.settingsText.opacity(0.6))
						.fontWeight(.medium)
					Button {
						if let product = product {
							Task {
								await buy(product: product)
							}
						}
					} label: {
						Text("Start Testing")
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
					
					HStack {
						Spacer()

						Button {
							for a in subscriptionManager.purchasedSubscriptions {
								print("mevcut= \(a.id)")
							}
						} label: {
							Text("Restore")
								.font(.system(size: 13))
								.foregroundStyle(.white.opacity(0.9))
								.fontWeight(.regular)
						}
						
						Spacer()
						
						Button {
							
						} label: {
							Text("Privacy")
								.font(.system(size: 13))
								.foregroundStyle(.white.opacity(0.9))
								.fontWeight(.regular)
						}
						
						Spacer()

						Button {
							
						} label: {
							Text("Terms")
								.font(.system(size: 13))
								.foregroundStyle(.white.opacity(0.9))
								.fontWeight(.regular)
						}
						
						Spacer()

					}
					.padding(.top, 10)
				}
				.frame(width: 310)
				
				Spacer()

			}
			
			Button {
				showPaywall = false
			} label: {
				Image(systemName: "xmark")
					.resizable()
					.aspectRatio(contentMode: .fit)
					.frame(width: 20, height: 20)
					.foregroundStyle(.white.opacity(0.9))
			}
			.padding()
		}
	}
	
	func buy(product: Product) async {
		do {
			if try await subscriptionManager.purchase(product) != nil {
				print("Successfully purchased")
				showPaywall = false
			}
		} catch {
			print("Purchase failed")
		}
	}
	
	func featureView(_ str: String, _ image: ImageResource) -> some View {
		HStack {
			Image(image)
				.renderingMode(.template)
				.foregroundStyle(.mainColor1)
			Text(str)
				.font(.system(size: 18))
				.foregroundStyle(.white)
				.fontWeight(.semibold)

		}
		.padding(.horizontal, 15)
		.padding(.vertical, 10)
		.background {
			RoundedRectangle(cornerRadius: 10)
				.fill(.white.opacity(0.11))

		}
	}
	
	func chargeView(_ str1: String, _ str2: String, _ str3: String, _ chosen: Bool) -> some View {
		VStack(spacing: 0) {
			Text(str1)
				.font(.system(size: 16))
				.foregroundStyle(.white)
				.fontWeight(.bold)
				.frame(width: 105)
				.padding(.vertical)
				.background {
					UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(topLeading: 10, topTrailing: 10))
						.fill(
							LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .topLeading, endPoint: .bottomTrailing)
						)
				}
			
			VStack(spacing: 3) {
				Text(str2)
					.font(.system(size: 21))
					.foregroundStyle(.white)
					.fontWeight(.heavy)
				Text(str3)
					.font(.system(size: 18))
					.foregroundStyle(.white)
					.fontWeight(.semibold)
			}
			.frame(width: 105)
			.padding(.vertical)
			.background {
				UnevenRoundedRectangle(cornerRadii: RectangleCornerRadii(bottomLeading: 10, bottomTrailing: 10))
					.fill(.white.opacity(0.11))
			}
		}
		.frame(width: 105)
		.overlay {
			if chosen {
				RoundedRectangle(cornerRadius: 10)
					.stroke(
						LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .topLeading, endPoint: .trailing),
						lineWidth: 4)
			}
		}

	}
}

#Preview {
	PaywallView(subscriptionManager: SubscriptionManager(), showPaywall: .constant(true))
}
