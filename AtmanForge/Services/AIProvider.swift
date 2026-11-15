import Foundation

struct GenerationRequest {
    let prompt: String
    let model: ModelDefinition
    let aspectRatio: AspectRatio
    let resolution: ImageResolution?
    let imageCount: Int
    let referenceImages: [Data]
    let parameters: [String: ParameterValue]
}

struct GenerationResult {
    let imageDataArray: [Data]
    var partialErrors: [String] = []
}

/// The saved API keys, by the file name `KeychainManager` stores each under.
enum APIKey: String {
    case replicate = "replicate_api_key"
    case openai = "openai_api_key"

    /// The saved key, or nil when none is set.
    var stored: String? {
        guard let key = KeychainManager.load(key: rawValue), !key.isEmpty else { return nil }
        return key
    }
}

protocol AIProvider {
    /// `onPredictionCreated` reports each request as it is sent: a URL that
    /// cancels it server-side (nil when the provider has none) and the request
    /// parameters as JSON for the Activity view.
    func generateImage(request: GenerationRequest, parallelDelay: TimeInterval, onPredictionCreated: @Sendable @escaping (String?, String?) -> Void) async throws -> GenerationResult
}
