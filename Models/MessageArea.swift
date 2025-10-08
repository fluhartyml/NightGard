//
//  MessageArea.swift
//  NightGard
//
//  BBS Message/Forum Area (Conference)
//

import Foundation
import SwiftData

@Model
final class MessageArea {
    var name: String
    var areaDescription: String
    var areaType: String  // "public", "private", "echomail"
    
    // Access control
    var minimumSecurityLevel: Int
    var maximumSecurityLevel: Int
    
    // Statistics
    var messageCount: Int
    var lastMessageDate: Date?
    
    // Configuration
    var allowAnonymous: Bool
    var moderatorLevel: Int
    
    init(
        name: String,
        areaDescription: String,
        areaType: String = "public",
        minimumSecurityLevel: Int = 10
    ) {
        self.name = name
        self.areaDescription = areaDescription
        self.areaType = areaType
        self.minimumSecurityLevel = minimumSecurityLevel
        self.maximumSecurityLevel = 255
        
        self.messageCount = 0
        self.allowAnonymous = false
        self.moderatorLevel = 100
    }
}
