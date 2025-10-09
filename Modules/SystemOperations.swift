//
//  SystemOperations.swift
//  NightGard
//
//  Core BBS System Operations
//

import Foundation
import SwiftData

struct SystemOperations {
    
    // User operations
    static func authenticateUser(username: String, password: String, context: ModelContext) -> User? {
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate { user in
                user.username == username && user.passwordHash == password
            }
        )
        
        return try? context.fetch(descriptor).first
    }
    
    static func createUser(
        username: String,
        password: String,
        securityLevel: Int = 10,
        context: ModelContext
    ) -> User {
        let user = User(
            username: username,
            passwordHash: password,
            securityLevel: securityLevel
        )
        context.insert(user)
        try? context.save()
        return user
    }
    
    // Session operations
    static func createSession(user: User?, ipAddress: String, context: ModelContext) -> Session {
        let session = Session(ipAddress: ipAddress, user: user)
        context.insert(session)
        try? context.save()
        return session
    }
    
    static func endSession(_ session: Session, context: ModelContext) {
        context.delete(session)
        try? context.save()
    }
    
    // Message operations
    static func postMessage(
        in area: MessageArea,
        by user: User,
        subject: String,
        body: String,
        replyTo: String? = nil,
        context: ModelContext
    ) -> Message {
        let message = Message(
            messageArea: area,
            author: user,
            subject: subject,
            body: body,
            replyTo: replyTo
        )
        
        area.messageCount += 1
        area.lastMessageDate = Date()
        user.totalMessages += 1
        
        context.insert(message)
        try? context.save()
        
        return message
    }
    
    // File operations
    static func recordUpload(
        in area: FileArea,
        by user: User,
        filename: String,
        description: String,
        path: String,
        size: Int64,
        context: ModelContext
    ) -> NightGardFile {
        let file = NightGardFile(
            fileArea: area,
            uploader: user,
            filename: filename,
            fileDescription: description,
            filePath: path,
            fileSize: size
        )
        
        area.fileCount += 1
        area.totalBytes += size
        area.totalUploads += 1
        user.totalUploads += 1
        
        context.insert(file)
        try? context.save()
        
        return file
    }
    
    static func recordDownload(_ file: NightGardFile, by user: User, context: ModelContext) {
        file.downloadCount += 1
        file.lastDownloadedAt = Date()
        file.fileArea.totalDownloads += 1
        user.totalDownloads += 1
        
        try? context.save()
    }
    
    // Statistics
    static func getSystemStats(context: ModelContext) -> SystemStats {
        let userCount = (try? context.fetchCount(FetchDescriptor<User>())) ?? 0
        let messageCount = (try? context.fetchCount(FetchDescriptor<Message>())) ?? 0
        let fileCount = (try? context.fetchCount(FetchDescriptor<NightGardFile>())) ?? 0
        let activeSessions = (try? context.fetchCount(FetchDescriptor<Session>())) ?? 0
        
        return SystemStats(
            totalUsers: userCount,
            totalMessages: messageCount,
            totalFiles: fileCount,
            activeSessions: activeSessions
        )
    }
}

struct SystemStats {
    let totalUsers: Int
    let totalMessages: Int
    let totalFiles: Int
    let activeSessions: Int
}
