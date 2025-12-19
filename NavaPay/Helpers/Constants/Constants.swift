//
//  Constants.swift
//  NavaPay
//
//  Created by ali bakhsha on 9/27/1404 AP.
//

import Foundation
import SwiftUI

let baseURL: String = "http://185.110.191.74:8080"

struct Constants{
    
    
    //MARK: URLs
    struct Urls {
        //voice
        static let voice = "\(baseURL)/api/voice/navigation/command"
        static let voiceFieldInput = "\(baseURL)/api/voice/field/input"
        static let chatMessage = "\(baseURL)/api/chat/message"
        static let chatVoice = "\(baseURL)/api/chat/voice"
    }
}
