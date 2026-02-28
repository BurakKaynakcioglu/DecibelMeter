//
//  SubscriptionManager.swift
//  DecibelMeter
//
//  Created by Burak on 2.08.2024.
//

import Foundation
import StoreKit

typealias RenewalState = StoreKit.Product.SubscriptionInfo.RenewalState

class SubscriptionManager: ObservableObject {
	@Published private(set) var subscriptions: [Product] = []
	@Published private(set) var purchasedSubscriptions: [Product] = []
	@Published private(set) var subscriptionGroupStatus: RenewalState?
	
	private let productIds = ["premium.weekly", "premium.monthly", "premium.yearly"]
	
	var updateListenerTask : Task<Void, Error>? = nil
	
	init() {
		updateListenerTask = listenForTransactions()

		Task {
			await requestProducts()       
			await updateCustomerProductStatus()
		}
	}
	
	deinit {
		updateListenerTask?.cancel()
	}
	
	func listenForTransactions() -> Task<Void, Error> {
		return Task.detached {
			//Iterate through any transactions that don't come from a direct call to `purchase()`.
			for await result in Transaction.updates {
				do {
					let transaction = try self.checkVerified(result)
					// deliver products to the user
					await self.updateCustomerProductStatus()
					
					await transaction.finish()
				} catch {
					print("transaction failed verification")
				}
			}
		}
	}
	
	@MainActor
	func requestProducts() async {
		do {
			subscriptions = try await Product.products(for: productIds)
			print("Product request successfull")
		} catch {
			print("Failed product request from app store server: \(error)")
		}
	}
	
	func purchase(_ product: Product) async throws -> Transaction? {
		let result = try await product.purchase()
				
		switch result {
		case .success(let verification):
			//Check whether the transaction is verified. If it isn't,
			//this function rethrows the verification error.
			let transaction = try checkVerified(verification)
			
			//The transaction is verified. Deliver content to the user.
			await updateCustomerProductStatus()
			
			//Always finish a transaction.
			await transaction.finish()

			return transaction
		case .userCancelled, .pending:
			return nil
		default:
			return nil
		}
	}
	
	@MainActor
	func updateCustomerProductStatus() async {
		for await result in Transaction.currentEntitlements {
			do {
				let transaction = try checkVerified(result)
				
				switch transaction.productType {
					case .autoRenewable:
						if let subscription = subscriptions.first(where: {$0.id == transaction.productID}) {
							purchasedSubscriptions.append(subscription)
							print("isPro: \(DecibelMeterApp.isPro)")
						}
					default:
						break
				}
				await transaction.finish()
			} catch {
				print("failed updating products")
			}
		}
		
		if purchasedSubscriptions.isEmpty {
			DecibelMeterApp.isPro = false
		} else {
			DecibelMeterApp.isPro = true
		}
	}
	
	func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
		switch result {
		case .unverified:
			throw StoreError.failedVerification
		case .verified(let safe):
			return safe
		}
	}
}

public enum StoreError: Error {
	case failedVerification
}
