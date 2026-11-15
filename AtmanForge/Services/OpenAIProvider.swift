import Foundation

/// Talks to OpenAI's Images API directly with the user's platform key, for
/// models that declare an `openaiModelID`. One request returns every image as
/// base64, so there is nothing to poll and no server-side cancel.
class OpenAIProvider: AIProvider {
    private let apiKey: String
    private let session = URLSession.shared
    private let baseURL = "https://api.openai.com/v1"
    /// The response only arrives once every image is rendered, which takes
    /// minutes at high quality and 4K.
    private let requestTimeout: TimeInterval = 900
    /// `image_url` is capped at 20,971,520 characters; base64 inflates by 4/3.
    private static let maxReferenceBytes = 15_000_000

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    func generateImage(request: GenerationRequest, parallelDelay: TimeInterval = 0, onPredictionCreated: @Sendable @escaping (String?, String?) -> Void) async throws -> GenerationResult {
        guard let modelID = request.model.openaiModelID else {
            throw OpenAIError.unsupportedModel(request.model.displayName)
        }

        let isEdit = !request.referenceImages.isEmpty
        var body: [String: Any] = [
            "model": modelID,
            "prompt": request.prompt,
            "n": request.imageCount,
            "size": Self.size(for: request),
        ]
        // Models.json keys are Replicate's input names, which match OpenAI's
        // for everything these models expose (quality, background, ...).
        for (key, value) in request.model.staticInputs {
            body[key] = value.jsonObject
        }
        for (key, value) in request.parameters {
            body[key] = value.jsonObject
        }
        // Only the edits endpoint knows this one; generations rejects it.
        if !isEdit {
            body.removeValue(forKey: "input_fidelity")
        }

        onPredictionCreated(nil, Self.prettyJSON(body))

        if isEdit {
            body["images"] = request.referenceImages.map {
                ["image_url": ReplicateProvider.dataURI(for: $0, limit: Self.maxReferenceBytes)]
            }
        }

        let url = URL(string: "\(baseURL)/images/\(isEdit ? "edits" : "generations")")!
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = requestTimeout
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: urlRequest)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw OpenAIError.httpError(statusCode: http.statusCode, message: Self.errorMessage(from: data))
        }

        let decoded = try JSONDecoder().decode(ImagesResponse.self, from: data)
        let images = (decoded.data ?? []).compactMap { $0.b64_json }.compactMap {
            Data(base64Encoded: $0, options: .ignoreUnknownCharacters)
        }
        guard !images.isEmpty else { throw OpenAIError.noOutput }
        return GenerationResult(imageDataArray: images)
    }

    // MARK: - Helpers

    /// The matrix's literal size when the model has one, otherwise the
    /// standard landscape / portrait / square size for the ratio.
    private static func size(for request: GenerationRequest) -> String {
        if let size = request.model.sizeValue(for: request.aspectRatio, resolution: request.resolution) {
            return size
        }
        let (w, h) = request.aspectRatio.ratio
        if w > h { return "1536x1024" }
        if w < h { return "1024x1536" }
        return "1024x1024"
    }

    private static func prettyJSON(_ body: [String: Any]) -> String? {
        guard JSONSerialization.isValidJSONObject(body),
              let data = try? JSONSerialization.data(withJSONObject: body, options: [.prettyPrinted, .sortedKeys]) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    /// OpenAI wraps failures as `{"error": {"message": ..., "code": ...}}`.
    private static func errorMessage(from data: Data) -> String {
        if let envelope = try? JSONDecoder().decode(ErrorEnvelope.self, from: data) {
            if let message = envelope.error.message, !message.isEmpty { return message }
            if let code = envelope.error.code ?? envelope.error.type { return code }
        }
        return String(data: data, encoding: .utf8) ?? "Unknown error"
    }
}

// MARK: - Response Types

private struct ImagesResponse: Decodable {
    struct Image: Decodable {
        let b64_json: String?
    }
    let data: [Image]?
}

private struct ErrorEnvelope: Decodable {
    struct Detail: Decodable {
        let message: String?
        let type: String?
        let code: String?
    }
    let error: Detail
}

// MARK: - Errors

enum OpenAIError: LocalizedError {
    case httpError(statusCode: Int, message: String)
    case noOutput
    case unsupportedModel(String)

    var errorDescription: String? {
        switch self {
        case .httpError(let code, let message):
            return "OpenAI error (HTTP \(code)): \(message)"
        case .noOutput:
            return "No image output received from OpenAI."
        case .unsupportedModel(let name):
            return "\(name) is not available through the OpenAI API."
        }
    }
}
