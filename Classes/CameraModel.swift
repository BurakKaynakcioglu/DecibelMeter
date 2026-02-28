import AVFoundation
import SwiftUI


class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
	@Published var isTaken = false
	var session = AVCaptureSession()
	var alert = false
	var output = AVCapturePhotoOutput()
	var preview : AVCaptureVideoPreviewLayer!
	@Published var isSaved = false
	var picData = Data(count: 0)
	@Published var dataTaken = false
	
	func Check() {
		switch AVCaptureDevice.authorizationStatus(for: .video) {
			case .authorized:
				setUp()
				return
			case .notDetermined:
				AVCaptureDevice.requestAccess(for: .video) { (status) in
					if status {
						self.setUp()
					}
				}
			case .denied:
				self.alert.toggle()
				return
			default:
				return
		}
		
		print("Camera checked.")
	}
	
	func setUp() {
		do {
			self.session.beginConfiguration()
			
			let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
			
			let input = try AVCaptureDeviceInput(device: device!)
			
			if self.session.canAddInput(input) {
				self.session.addInput(input)
			}
			
			if self.session.canAddOutput(self.output) {
				self.session.addOutput(self.output)
			}
			
			self.session.commitConfiguration()
			
		} catch {
			print(error.localizedDescription)
		}
	}
	
	func takePic() {
		DispatchQueue.global(qos: .background).async {
			
			self.output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
			
			DispatchQueue.main.async {
				withAnimation {
					self.isTaken.toggle()
				}
			}
		}
		
			//		DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
			//		  self.session.stopRunning()
			//		}
	}
	
	
	func reTake() {
		DispatchQueue.global(qos: .background).async {
				//			self.session.startRunning()
			
			DispatchQueue.main.async {
				withAnimation {
					self.isTaken.toggle()
				}
				self.isSaved = false
			}
		}
	}
	
	func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
		if error != nil {
			return
		}
		
		print("Pic taken.")
		
		guard let imageData = photo.fileDataRepresentation() else {
			print("Failed to get photo data.")
			return
		}
		
		self.picData	= imageData
		print("OUTPUT: \(self.picData)")
		dataTaken = true
	}
	
	func saveCombinedImage<Content: View>(view: Content) {
		let keyWindow = UIApplication.shared.connectedScenes
			.compactMap { ($0 as? UIWindowScene)?.keyWindow }
			.first
		
		let safeAreaInsets = keyWindow?.safeAreaInsets ?? UIEdgeInsets()
		
		let renderer = UIGraphicsImageRenderer(bounds: CGRect(
			x: safeAreaInsets.left,
			y: safeAreaInsets.top,
			width: UIScreen.main.bounds.width - safeAreaInsets.left - safeAreaInsets.right,
			height: UIScreen.main.bounds.height - safeAreaInsets.top - safeAreaInsets.bottom
		))
		
		let combinedImage = renderer.image { ctx in
			let uiView = UIHostingController(rootView: view).view
			uiView?.frame = UIScreen.main.bounds
			uiView?.drawHierarchy(in: uiView!.bounds, afterScreenUpdates: true)
		}
		
		UIImageWriteToSavedPhotosAlbum(combinedImage, nil, nil, nil)
		print("Saved successfully.")
		
		self.isSaved = true
	}
}

struct CameraPreview: UIViewRepresentable {
	@ObservedObject var camera: CameraModel
	var size: CGSize
	
	func makeUIView(context: Context) -> UIView {
		let view = UIView()
		
		camera.preview =  AVCaptureVideoPreviewLayer(session: camera.session)
		camera.preview.frame.size = size
		
		camera.preview.videoGravity = .resizeAspectFill
		view.layer.addSublayer(camera.preview)
		
		camera.session.startRunning()
		
		return view
	}
	
	func updateUIView(_ uiView: UIViewType, context: Context) {
		
	}
}
