import CoreGraphics
import Vision

enum TextRecognizer {
    static func recognise(_ image: CGImage) async throws -> [TextObservation] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }
                let observations = (request.results as? [VNRecognizedTextObservation] ?? [])
                    .compactMap { observation -> TextObservation? in
                        guard let candidate = observation.topCandidates(1).first else { return nil }
                        return TextObservation(text: candidate.string, box: observation.boundingBox)
                    }
                continuation.resume(returning: observations)
            }
            request.recognitionLevel = .accurate
            request.recognitionLanguages = ["id-ID", "en-US"]
            request.usesLanguageCorrection = false
            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
