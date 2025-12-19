//
//  ChatModel.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/28/1404 AP.
//

import Foundation

// Request Model
struct ChatMessageRequest: Encodable {
    let message: String
}

// Response Model
struct ChatMessageResponse: Decodable {
    let modelResponseMessage: String
}
