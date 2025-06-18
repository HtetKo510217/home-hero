import CloudKit

struct CloudKitAppInfo: Codable {
    let APP: String
    let APP_STR: String?
    let id: String
}

class CloudKitAppInfoService {
    static let shared = CloudKitAppInfoService()
    // Using homehero container identifier
    private let publicDB = CKContainer(identifier: "iCloud.homehero").publicCloudDatabase
    
    // Debug logging function
    private func log(_ message: String) {
        #if DEBUG
        print("[CloudKitAppInfoService] \(message)")
        #endif
    }

    func fetchAppInfo(recordName: String = "APPINFO", completion: @escaping (Result<CloudKitAppInfo, Error>) -> Void) {
        log("Starting fetch for record: \(recordName)")
        let recordID = CKRecord.ID(recordName: recordName)
        
        publicDB.fetch(withRecordID: recordID) { record, error in
            if let error = error {
                self.log("❌ Fetch error: \(error.localizedDescription)")
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let record = record else {
                self.log("❌ No record found")
                DispatchQueue.main.async { completion(.failure(NSError(domain: "NoRecord", code: 0))) }
                return
            }
            
            self.log("✅ Record fetched successfully")
            self.log("Record fields: \(record.allKeys())")
            
            // The APP field is a JSON string array
            if let appJSONString = record["APP"] as? String {
                self.log("📦 Found APP JSON string")
                self.log("Raw JSON: \(appJSONString)")
                
                if let data = appJSONString.data(using: .utf8) {
                    do {
                        let appArray = try JSONDecoder().decode([CloudKitAppInfo].self, from: data)
                        self.log("✅ Successfully decoded JSON array with \(appArray.count) items")
                        
                        if let appInfo = appArray.first {
                            self.log("✅ Successfully extracted first AppInfo")
                            self.log("AppInfo details - APP: \(appInfo.APP), id: \(appInfo.id)")
                            DispatchQueue.main.async { completion(.success(appInfo)) }
                        } else {
                            self.log("❌ No items in decoded array")
                            DispatchQueue.main.async { completion(.failure(NSError(domain: "EmptyArray", code: 0))) }
                        }
                    } catch {
                        self.log("❌ JSON Decoding error: \(error.localizedDescription)")
                        DispatchQueue.main.async { completion(.failure(error)) }
                    }
                } else {
                    self.log("❌ Failed to convert JSON string to data")
                    DispatchQueue.main.async { completion(.failure(NSError(domain: "DataConversionError", code: 0))) }
                }
            } else {
                self.log("❌ APP field not found or invalid type")
                DispatchQueue.main.async { completion(.failure(NSError(domain: "ParseError", code: 0))) }
            }
        }
    }
} 