import Foundation

// Standard API response structure
struct APIResponse<T: Decodable>: Decodable {
    let success: Bool
    let message: String?
    let data: T?
    let errors: [String]?
    
    // Helper to validate and extract data
    func validateAndExtract() throws -> T {
        // If not successful, throw error with the error messages
        guard success else {
            if let errors = errors, !errors.isEmpty {
                throw APIError.serverError(400, errors.joined(separator: ", "))
            } else {
                throw APIError.serverError(400, message ?? "Unknown error")
            }
        }
        
        // If successful but no data, throw error
        guard let data = data else {
            throw APIError.serverError(200, "No data returned")
        }
        
        return data
    }
}

// Authentication related models
struct AuthResponse: Decodable {
    let token: String
    let refreshToken: String
    let expiresAt: Date
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
    let deviceInfo: DeviceInfo?
}

struct RegisterRequest: Encodable {
    let username: String
    let email: String
    let password: String
    let phone: String?
    let deviceInfo: DeviceInfo?
}

struct DeviceInfo: Codable {
    let deviceId: String
    let platform: String
    let osVersion: String
    let appVersion: String
}

// Empty response for endpoints that don't return data
struct EmptyResponse: Codable {} 