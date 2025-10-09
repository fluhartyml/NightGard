//
//  Bulletins.swift
//  NightGard
//
//  System Bulletins and Announcements
//

import Foundation
import SwiftData

@Model
final class NightGardBulletin {
    var bulletinNumber: Int
    var title: String
    var content: String
    var author: User
    
    // Display control
    var createdAt: Date
    var expiresAt: Date?
    var minimumSecurityLevel: Int
    
    // Tracking
    var viewCount: Int
    var lastViewedAt: Date?
    var displayOnLogin: Bool  // Show automatically on login
    var isActive: Bool
    
    init(
        bulletinNumber: Int,
        title: String,
        content: String,
        author: User,
        minimumSecurityLevel: Int = 0,
        displayOnLogin: Bool = false
    ) {
        self.bulletinNumber = bulletinNumber
        self.title = title
        self.content = content
        self.author = author
        self.minimumSecurityLevel = minimumSecurityLevel
        self.displayOnLogin = displayOnLogin
        
        self.createdAt = Date()
        self.viewCount = 0
        self.isActive = true
    }
}
