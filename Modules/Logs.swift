//
//  Logs.swift
//  NightGard
//
//  BBS Sysop Logging System
//

import Foundation
import SwiftData

// MARK: - Sysop Log Entry Model

@Model
final class SysopLogEntry {
    var timestamp: Date
    var level: String  // "INFO", "WARNING", "ERROR", "SECURITY", "SYSTEM"
    var category: String  // "USER", "FILE", "MESSAGE", "SESSION", "SYSOP", "SYSTEM"
    var username: String?
    var ipAddress: String?
    var message: String
    var details: String?  // Additional JSON or text details
    
    init(
        level: String,
        category: String,
        message: String,
        username: String? = nil,
        ipAddress: String? = nil,
        details: String? = nil
    ) {
        self.timestamp = Date()
        self.level = level
        self.category = category
        self.message = message
        self.username = username
        self.ipAddress = ipAddress
        self.details = details
    }
}

// MARK: - Log Levels

enum LogLevel: String {
    case info = "INFO"
    case warning = "WARNING"
    case error = "ERROR"
    case security = "SECURITY"
    case system = "SYSTEM"
}

// MARK: - Log Categories

enum LogCategory: String {
    case user = "USER"
    case file = "FILE"
    case message = "MESSAGE"
    case session = "SESSION"
    case sysop = "SYSOP"
    case system = "SYSTEM"
}

// MARK: - Sysop Logger

class SysopLogger {
    private let context: ModelContext
    
    init(context: ModelContext) {
        self.context = context
    }
    
    // MARK: - Generic Logging
    
    func log(
        level: LogLevel,
        category: LogCategory,
        message: String,
        username: String? = nil,
        ipAddress: String? = nil,
        details: String? = nil
    ) {
        let entry = SysopLogEntry(
            level: level.rawValue,
            category: category.rawValue,
            message: message,
            username: username,
            ipAddress: ipAddress,
            details: details
        )
        
        context.insert(entry)
        try? context.save()
        
        // Also print to console for development
        print("[\(level.rawValue)] [\(category.rawValue)] \(message)")
    }
    
    // MARK: - User Events
    
    func logUserLogin(username: String, ipAddress: String, success: Bool) {
        log(
            level: success ? .info : .security,
            category: .user,
            message: success ? "User logged in" : "Failed login attempt",
            username: username,
            ipAddress: ipAddress
        )
    }
    
    func logUserLogout(username: String, ipAddress: String, sessionDuration: Int) {
        log(
            level: .info,
            category: .user,
            message: "User logged out",
            username: username,
            ipAddress: ipAddress,
            details: "Session duration: \(sessionDuration) minutes"
        )
    }
    
    func logUserCreated(username: String, createdBy: String) {
        log(
            level: .info,
            category: .user,
            message: "New user account created",
            username: username,
            details: "Created by: \(createdBy)"
        )
    }
    
    func logUserDeleted(username: String, deletedBy: String) {
        log(
            level: .security,
            category: .user,
            message: "User account deleted",
            username: username,
            details: "Deleted by: \(deletedBy)"
        )
    }
    
    func logSecurityLevelChange(username: String, oldLevel: Int, newLevel: Int, changedBy: String) {
        log(
            level: .security,
            category: .user,
            message: "Security level changed",
            username: username,
            details: "Old: \(oldLevel), New: \(newLevel), Changed by: \(changedBy)"
        )
    }
    
    // MARK: - File Events
    
    func logFileUpload(filename: String, username: String, fileArea: String, size: Int64) {
        log(
            level: .info,
            category: .file,
            message: "File uploaded",
            username: username,
            details: "File: \(filename), Area: \(fileArea), Size: \(size) bytes"
        )
    }
    
    func logFileDownload(filename: String, username: String, fileArea: String) {
        log(
            level: .info,
            category: .file,
            message: "File downloaded",
            username: username,
            details: "File: \(filename), Area: \(fileArea)"
        )
    }
    
    func logFileDeleted(filename: String, deletedBy: String, fileArea: String) {
        log(
            level: .warning,
            category: .file,
            message: "File deleted",
            username: deletedBy,
            details: "File: \(filename), Area: \(fileArea)"
        )
    }
    
    // MARK: - Message Events
    
    func logMessagePosted(username: String, messageArea: String, subject: String) {
        log(
            level: .info,
            category: .message,
            message: "Message posted",
            username: username,
            details: "Area: \(messageArea), Subject: \(subject)"
        )
    }
    
    func logMessageDeleted(deletedBy: String, messageArea: String, subject: String) {
        log(
            level: .warning,
            category: .message,
            message: "Message deleted",
            username: deletedBy,
            details: "Area: \(messageArea), Subject: \(subject)"
        )
    }
    
    // MARK: - Session Events
    
    func logSessionStart(ipAddress: String, username: String? = nil) {
        log(
            level: .info,
            category: .session,
            message: "Session started",
            username: username,
            ipAddress: ipAddress
        )
    }
    
    func logSessionEnd(ipAddress: String, username: String?, reason: String) {
        log(
            level: .info,
            category: .session,
            message: "Session ended: \(reason)",
            username: username,
            ipAddress: ipAddress
        )
    }
    
    func logSessionTimeout(ipAddress: String, username: String?, idleMinutes: Int) {
        log(
            level: .warning,
            category: .session,
            message: "Session timeout",
            username: username,
            ipAddress: ipAddress,
            details: "Idle for \(idleMinutes) minutes"
        )
    }
    
    // MARK: - System Events
    
    func logSystemStart() {
        log(
            level: .system,
            category: .system,
            message: "NightGard BBS started"
        )
    }
    
    func logSystemShutdown(initiatedBy: String) {
        log(
            level: .system,
            category: .system,
            message: "NightGard BBS shutdown",
            username: initiatedBy
        )
    }
    
    func logSystemError(error: String, details: String? = nil) {
        log(
            level: .error,
            category: .system,
            message: error,
            details: details
        )
    }
    
    func logConfigurationChange(setting: String, changedBy: String, oldValue: String, newValue: String) {
        log(
            level: .system,
            category: .sysop,
            message: "Configuration changed",
            username: changedBy,
            details: "Setting: \(setting), Old: \(oldValue), New: \(newValue)"
        )
    }
    
    // MARK: - Sysop Actions
    
    func logSysopAction(action: String, sysop: String, target: String? = nil) {
        log(
            level: .security,
            category: .sysop,
            message: action,
            username: sysop,
            details: target
        )
    }
    
    func logLocalLogin(sysop: String) {
        log(
            level: .security,
            category: .sysop,
            message: "Local sysop login",
            username: sysop
        )
    }
    
    // MARK: - Security Events
    
    func logSecurityViolation(username: String?, ipAddress: String, violation: String) {
        log(
            level: .security,
            category: .session,
            message: "Security violation: \(violation)",
            username: username,
            ipAddress: ipAddress
        )
    }
    
    func logBannedAccess(username: String?, ipAddress: String) {
        log(
            level: .security,
            category: .user,
            message: "Banned user attempted access",
            username: username,
            ipAddress: ipAddress
        )
    }
    
    // MARK: - Query Sysop Logs
    
    func getRecentLogs(limit: Int = 100, context: ModelContext) -> [SysopLogEntry] {
        let descriptor = FetchDescriptor<SysopLogEntry>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        return (try? context.fetch(descriptor).prefix(limit).map { $0 }) ?? []
    }
    
    func getLogsByCategory(category: LogCategory, limit: Int = 100, context: ModelContext) -> [SysopLogEntry] {
        let categoryValue = category.rawValue
        let descriptor = FetchDescriptor<SysopLogEntry>(
            predicate: #Predicate { entry in
                entry.category == categoryValue
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        return (try? context.fetch(descriptor).prefix(limit).map { $0 }) ?? []
    }
    
    func getLogsByUser(username: String, limit: Int = 100, context: ModelContext) -> [SysopLogEntry] {
        let descriptor = FetchDescriptor<SysopLogEntry>(
            predicate: #Predicate { entry in
                entry.username == username
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        return (try? context.fetch(descriptor).prefix(limit).map { $0 }) ?? []
    }
    
    func getSecurityLogs(limit: Int = 100, context: ModelContext) -> [SysopLogEntry] {
        let descriptor = FetchDescriptor<SysopLogEntry>(
            predicate: #Predicate { entry in
                entry.level == "SECURITY"
            },
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        
        return (try? context.fetch(descriptor).prefix(limit).map { $0 }) ?? []
    }
    
    // MARK: - Sysop Log Maintenance
    
    func purgeOldLogs(olderThan days: Int, context: ModelContext) {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        
        let descriptor = FetchDescriptor<SysopLogEntry>(
            predicate: #Predicate { $0.timestamp < cutoffDate }
        )
        
        if let oldLogs = try? context.fetch(descriptor) {
            for log in oldLogs {
                context.delete(log)
            }
            try? context.save()
            
            print("Purged \(oldLogs.count) sysop log entries older than \(days) days")
        }
    }
}
