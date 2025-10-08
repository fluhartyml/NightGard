//
//  User.swift
//  NightGard
//
//  Created by Michael Fluharty on 10/8/25.
//


//
//  User.swift
//  NightGard
//
//  Classic BBS User Account Model
//

import Foundation
import SwiftData

@Model
final class User {
    var username: String
    var passwordHash: String
    var realName: String?
    var email: String?
    
    // BBS-specific fields
    var securityLevel: Int  // 0-255, where 255 is Sysop
    var timeBank: Int       // Minutes in time bank
    var dailyTimeLimit: Int // Minutes per day
    
    // Statistics
    var totalCalls: Int
    var totalUploads: Int
    var totalDownloads: Int
    var totalMessages: Int
    
    // Timestamps
    var firstLogin: Date
    var lastLogin: Date?
    var lastActivity: Date?
    
    // Status
    var isActive: Bool
    var isBanned: Bool
    
    init(
        username: String,
        passwordHash: String,
        securityLevel: Int = 10,
        timeBank: Int = 60,
        dailyTimeLimit: Int = 120
    ) {
        self.username = username
        self.passwordHash = passwordHash
        self.securityLevel = securityLevel
        self.timeBank = timeBank
        self.dailyTimeLimit = dailyTimeLimit
        
        self.totalCalls = 0
        self.totalUploads = 0
        self.totalDownloads = 0
        self.totalMessages = 0
        
        self.firstLogin = Date()
        self.isActive = true
        self.isBanned = false
    }
}