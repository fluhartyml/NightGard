//
//  Session.swift
//  NightGard
//
//  Created by Michael Fluharty on 10/8/25.
//


//
//  Session.swift
//  NightGard
//
//  Active BBS Connection Session
//

import Foundation
import SwiftData

@Model
final class Session {
    var sessionID: String
    var user: User?
    
    // Connection info
    var ipAddress: String
    var connectedAt: Date
    var lastActivity: Date
    
    // Session state
    var currentMenu: String
    var idleMinutes: Int
    
    // Statistics for this session
    var uploadedFiles: Int
    var downloadedFiles: Int
    var messagesPosted: Int
    
    init(
        ipAddress: String,
        user: User? = nil
    ) {
        self.sessionID = UUID().uuidString
        self.ipAddress = ipAddress
        self.user = user
        
        self.connectedAt = Date()
        self.lastActivity = Date()
        
        self.currentMenu = "MAIN"
        self.idleMinutes = 0
        
        self.uploadedFiles = 0
        self.downloadedFiles = 0
        self.messagesPosted = 0
    }
}