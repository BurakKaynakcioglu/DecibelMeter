	import SwiftUI

	struct SideView: View {
		@Binding var isShowing: Bool
		@Binding var choice: Choice
		@Binding var showPaywall: Bool

		var direction: Edge
		
		var body: some View {
			ZStack(alignment: .leading) {
				if isShowing {
					VisualEffectView(effect: UIBlurEffect(style: .dark))
						.ignoresSafeArea()
						.onTapGesture {
							withAnimation {
								isShowing.toggle()
							}
						}
					SideMenuViewContents(presentSideMenu: $isShowing, choice: $choice, showPaywall: $showPaywall)
						.frame(width: 290)
						.transition(.move(edge: direction))
				}
			}
			.animation(.easeInOut, value: isShowing)
		}
	}

private struct VisualEffectView: UIViewRepresentable {
	var effect: UIVisualEffect?
	func makeUIView(context: UIViewRepresentableContext<Self>) -> UIVisualEffectView { UIVisualEffectView() }
	func updateUIView(_ uiView: UIVisualEffectView, context: UIViewRepresentableContext<Self>) { uiView.effect = effect }
}

#Preview {
	SideView(isShowing: .constant(true), choice: .constant(.general), showPaywall: .constant(false), direction: .leading)
}
