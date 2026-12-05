import SwiftUI
import AVFoundation
import AudioToolbox

struct CameraPreview: UIViewRepresentable {
    @Binding var scannedCode: String?
    var isActive: Bool = true

    func makeUIView(context: Context) -> CameraContainerView {
        let container = CameraContainerView()
        container.coordinator = context.coordinator
        context.coordinator.setup(in: container)
        return container
    }

    func updateUIView(_ uiView: CameraContainerView, context: Context) {
        context.coordinator.previewLayer?.frame = uiView.bounds
        // Start/stop session based on active state
        if isActive {
            context.coordinator.startIfNeeded()
        } else {
            context.coordinator.stop()
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    // MARK: - Container View (handles layout updates)
    class CameraContainerView: UIView {
        weak var coordinator: Coordinator?
        override func layoutSubviews() {
            super.layoutSubviews()
            coordinator?.previewLayer?.frame = bounds
        }
    }

    // MARK: - Coordinator
    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        var parent: CameraPreview
        let captureSession = AVCaptureSession()
        var previewLayer: AVCaptureVideoPreviewLayer?
        private var isConfigured = false
        private var lastScannedCode: String?
        private var lastScanTime: Date?

        init(_ parent: CameraPreview) {
            self.parent = parent
        }

        func setup(in view: UIView) {
            guard !isConfigured else { return }

            captureSession.beginConfiguration()
            captureSession.sessionPreset = .high

            // Camera input
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                  let input = try? AVCaptureDeviceInput(device: device),
                  captureSession.canAddInput(input) else {
                captureSession.commitConfiguration()
                return
            }
            captureSession.addInput(input)

            // Metadata output for QR
            let metadataOutput = AVCaptureMetadataOutput()
            guard captureSession.canAddOutput(metadataOutput) else {
                captureSession.commitConfiguration()
                return
            }
            captureSession.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(self, queue: .main)
            metadataOutput.metadataObjectTypes = [.qr]

            captureSession.commitConfiguration()
            isConfigured = true

            // Preview layer
            let layer = AVCaptureVideoPreviewLayer(session: captureSession)
            layer.videoGravity = .resizeAspectFill
            layer.frame = view.bounds
            view.layer.insertSublayer(layer, at: 0)
            previewLayer = layer

            // Start on background thread
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
        }

        func startIfNeeded() {
            guard isConfigured, !captureSession.isRunning else { return }
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
        }

        func stop() {
            guard captureSession.isRunning else { return }
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.stopRunning()
            }
        }

        func metadataOutput(
            _ output: AVCaptureMetadataOutput,
            didOutput metadataObjects: [AVMetadataObject],
            from connection: AVCaptureConnection
        ) {
            guard let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let code = obj.stringValue else { return }

            // Debounce — same code within 2s ignored
            let now = Date()
            if code == lastScannedCode, let last = lastScanTime, now.timeIntervalSince(last) < 2 { return }
            lastScannedCode = code
            lastScanTime = now

            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            DispatchQueue.main.async { self.parent.scannedCode = code }
        }
    }
}
