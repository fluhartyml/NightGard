//
//  Files.swift
//  NightGard
//
//  Individual File Entry
//

import Foundation
import SwiftData

@Model
final class NightGardFile {
    var fileArea: FileArea
    var uploader: User
    
    var filename: String
    var fileDescription: String
    var filePath: String
    var fileSize: Int64
    
    // Metadata
    var uploadedAt: Date
    var downloadCount: Int
    var lastDownloadedAt: Date?
    
    // Validation
    var isValidated: Bool
    var validatedBy: User?
    var validatedAt: Date?
    
    // Flags
    var isFree: Bool  // Doesn't count against ratio
    var isOffline: Bool
    
    init(
        fileArea: FileArea,
        uploader: User,
        filename: String,
        fileDescription: String,
        filePath: String,
        fileSize: Int64
    ) {
        self.fileArea = fileArea
        self.uploader = uploader
        self.filename = filename
        self.fileDescription = fileDescription
        self.filePath = filePath
        self.fileSize = fileSize
        
        self.uploadedAt = Date()
        self.downloadCount = 0
        
        self.isValidated = false
        self.isFree = false
        self.isOffline = false
    }
}
