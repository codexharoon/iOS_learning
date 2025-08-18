//
//  AnalyzeCoinEither.swift
//  CoinScannerDemo
//
//  Created by haroon on 18/08/2025.
//

import Foundation

enum Either<First:Decodable, Second:Decodable>:Decodable{
    case first(First)
    case second(Second)
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let first = try? container.decode(First.self){
            self = .first(first)
        }
        else if let second = try? container.decode(Second.self){
            self = .second(second)
        }
        else {
            throw DecodingError.typeMismatch(Either.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Response did not match either First or Second"))
        }
    }
    
    var asFirst : First? {
        if case.first(let first) = self {
            return first
        }
        return nil
    }
    
    var asSecond : Second?{
        if case.second(let second) = self {
            return second
        }
        return nil
    }
}
