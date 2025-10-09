//
//  UniversalMCI.swift
//  NightGard
//
//  MCI Code Parser - Menu Command Interpreter
//  Replaces tokens like %UN, %SL, %MB1 with actual values
//

import Foundation

struct MCIParser {
    
    // Parse text and replace all MCI codes with actual values
    static func parse(_ text: String, context: MCIContext) -> String {
        var result = text
        
        // User-specific codes
        if let user = context.user {
            result = result.replacingOccurrences(of: "%UN", with: user.username)
            result = result.replacingOccurrences(of: "%SL", with: "\(user.securityLevel)")
            result = result.replacingOccurrences(of: "%TC", with: "\(user.totalCalls)")
            result = result.replacingOccurrences(of: "%TU", with: "\(user.totalUploads)")
            result = result.replacingOccurrences(of: "%TD", with: "\(user.totalDownloads)")
            result = result.replacingOccurrences(of: "%TM", with: "\(user.totalMessages)")
            result = result.replacingOccurrences(of: "%TB", with: "\(user.timeBank)")
            result = result.replacingOccurrences(of: "%RN", with: user.realName ?? "")
        }
        
        // System codes
        result = result.replacingOccurrences(of: "%BN", with: context.bbsName)
        result = result.replacingOccurrences(of: "%SY", with: context.sysopName)
        
        // Date/Time codes
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        result = result.replacingOccurrences(of: "%DT", with: dateFormatter.string(from: Date()))
        
        let timeFormatter = DateFormatter()
        timeFormatter.timeStyle = .short
        result = result.replacingOccurrences(of: "%TI", with: timeFormatter.string(from: Date()))
        
        // Message area codes (handles %MB1, %MB2, etc.)
        result = parseNumberedCodes(result, prefix: "MB", values: context.messageAreas)
        
        // File area codes (handles %FA1, %FA2, etc.)
        result = parseNumberedCodes(result, prefix: "FA", values: context.fileAreas)
        
        return result
    }
    
    // Helper to parse numbered codes like %MB1, %FA3, etc.
    private static func parseNumberedCodes(_ text: String, prefix: String, values: [String]) -> String {
        var result = text
        
        for (index, value) in values.enumerated() {
            let code = "%\(prefix)\(index + 1)"
            result = result.replacingOccurrences(of: code, with: value)
        }
        
        return result
    }
}

// Context object that holds all data needed for MCI replacement
struct MCIContext {
    var user: User?
    var bbsName: String
    var sysopName: String
    var messageAreas: [String]  // Array of message area names
    var fileAreas: [String]      // Array of file area names
    
    init(
        user: User? = nil,
        bbsName: String = "NightGard BBS",
        sysopName: String = "Sysop",
        messageAreas: [String] = [],
        fileAreas: [String] = []
    ) {
        self.user = user
        self.bbsName = bbsName
        self.sysopName = sysopName
        self.messageAreas = messageAreas
        self.fileAreas = fileAreas
    }
}
