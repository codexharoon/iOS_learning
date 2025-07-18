//
//  GithubAPiCall.swift
//  API Practice
//
//  Created by haroon on 18/07/2025.
//

import Foundation

func getGithubUser(username : String = "codexharoon") async throws -> GithubUserModel{
    let endPoint = "https://api.github.com/users/\(username)"
    
    guard let url = URL(string: endPoint) else {
        throw GitHubApiError.InvalidUrl
    }
    
    let (data,response) = try await URLSession.shared.data(from: url)
    
    guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
        throw GitHubApiError.InvalidResponse
    }
    
    do{
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        
        return try decoder.decode(GithubUserModel.self, from: data)
    }
    catch{
        throw GitHubApiError.InvalidData
    }
    
    
}
