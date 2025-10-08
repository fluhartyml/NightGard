//
//  Message.swift
//  NightGard
//
//  Created by Michael Fluharty on 10/8/25.
//


//
//  Message.swift
//  NightGard
//
//  Individual BBS Message/Post
//

import Foundation
import SwiftData

@Model
final class Message {
    var messageArea: MessageArea
    var author: User
    
    var subject: String
    var body: String
    var postedAt: Date
    
    // Threading
    var replyToMessageID: String?
    var threadID: String
    
    // Flags
    var isPrivate: Bool
    var isDeleted: Bool
    var isAnonymous: Bool
    
    init(
        messageArea: MessageArea,
        author: User,
        subject: String,
        body: String,
        replyTo: String? = nil
    ) {
        self.messageArea = messageArea
        self.author = author
        self.subject = subject
        self.body = body
        self.postedAt = Date()
        
        self.replyToMessageID = replyTo
        self.threadID = replyTo ?? UUID().uuidString
        
        self.isPrivate = false
        self.isDeleted = false
        self.isAnonymous = false
    }
}