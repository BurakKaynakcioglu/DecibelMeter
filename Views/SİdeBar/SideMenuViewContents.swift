
import SwiftUI

enum Choice: String, CaseIterable {
	case general = "Safe/Loud (General)"
	case babies = "Safe/Loud (for Babies)"
	case referenceLevel = "Reference Level"
	case soundType = "Sound Type"
}

struct SideMenuViewContents: View {
	@Binding var presentSideMenu: Bool
	@Binding var choice: Choice
	@Binding var showPaywall: Bool

	var body: some View {
		ScrollView {
			Image(.proIcon)
				.padding(.top, 20)
			
			VStack {
				if DecibelMeterApp.isPro {
					HStack(spacing: 5) {
						HStack(spacing: 3) {
							Text("you")
								.font(.system(size: 23))
								.foregroundStyle(.white)
								.fontWeight(.semibold)
							Text("are")
								.font(.system(size: 23))
								.foregroundStyle(.white)
								.fontWeight(.semibold)
						}
						Text("PRO")
							.font(.system(size: 25))
							.fontWeight(.bold)
							.foregroundStyle(
								LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .bottom, endPoint: .top)
							)
					}
				} else {
					VStack(spacing: 5) {
						HStack(spacing: 4) {
							Text("be")
								.font(.system(size: 23))
								.foregroundStyle(.white)
								.fontWeight(.semibold)
							Text("PRO")
								.font(.system(size: 25))
								.fontWeight(.bold)
								.foregroundStyle(
									LinearGradient(gradient: .init(colors: [Color(.homeIcon1),Color(.homeIcon2)]), startPoint: .bottom, endPoint: .top)
								)
						}
						
						Text("for Unlimited Access")
							.font(.system(size: 16))
							.foregroundStyle(.white)
							.fontWeight(.medium)
					}
					.onTapGesture {
						withAnimation(.linear.speed(4)) {
							showPaywall = true
						}
					}
				}
				
				CustomDivider()
				CustomLabel(text: "Safe Level")
				
				ForEach(Choice.allCases, id: \.rawValue) { choice in
					Button {
						self.choice = choice
					} label: {
						HStack {
							Text(choice.rawValue)
								.font(.system(size: 16))
								.foregroundStyle(.white)
								.fontWeight(.medium)
							
							Spacer()
							
							ZStack {
								Circle()
									.stroke(choice == self.choice ? Color.white : Color.white.opacity(0.2), lineWidth: 1.5)
									.frame(width: 16, height: 16)
								Circle()
									.fill(choice == self.choice ? .mainColor1 : Color.white.opacity(0.2))
									.frame(width: 10, height: 10)
							}
						}
						.padding(.horizontal)
						.padding(.vertical, 10)
					}
					
				}
				
				CustomDivider()
				CustomLabel(text: "Response Time")
				
				Button {
					
				} label: {
					NavigationLinkLabel(image: "side1", text: "50ms")
				}
				
				CustomDivider()
				CustomLabel(text: "Others")
				
				Button {
					
				} label: {
					ZStack {
						NavigationLinkLabel(image: "side4", text: "Help")
						HStack {
							Text("?")
								.foregroundStyle(.black)
								.font(.system(size: 15))
								.fontWeight(.medium)
								.padding(.leading, 6)
							Spacer()
						}
						.padding(.horizontal)
						.padding(.top, 20)
					}
				}
				Button {
					
				} label: {
					NavigationLinkLabel(image: "side3", text: "Privacy Policy")
				}
				Button {
					
				} label: {
					NavigationLinkLabel(image: "side2", text: "Terms of Use")
				}
				.padding(.bottom, 20)
			}
			.padding(.horizontal)
		}
		.background(.sidebar)
		.scrollIndicators(.hidden)
		
	}
}

#Preview {
	SideMenuViewContents(presentSideMenu: .constant(true), choice: .constant(.general), showPaywall: .constant(false))
}
