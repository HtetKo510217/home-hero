//
//  NetworkService.swift
//  homehero
//
//  Created by htetko on 2025/5/30.
//

import Foundation

struct AppInfo: Codable {
    let APP: String
    let APP_STR: String?
}

class NetworkService {
    static let shared = NetworkService()
    
    // In a real app, this would come from configuration
    private let appInfoURL = "https://6839508d6561b8d882afd3fb.mockapi.io/AppInfo"
    
    func fetchAppInfo() async throws -> [AppInfo] {
        guard let url = URL(string: appInfoURL) else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([AppInfo].self, from: data)
    }
}
