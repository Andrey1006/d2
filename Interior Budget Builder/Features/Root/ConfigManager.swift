import Foundation
import AppsFlyerLib
import Combine
import FirebaseRemoteConfig

struct ConfigResponse: Codable, Sendable {
    let ok: Bool
    let url: String?
    let expires: Int?
    let message: String?
}

@MainActor
class ConfigManager: ObservableObject {
    static let shared = ConfigManager()
    
    private init() {}
    
    private func getRemoteEndpoint() async -> String? {
        let remoteConfig = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        remoteConfig.configSettings = settings
        
        do {
            let _ = try await remoteConfig.fetchAndActivate()
            return remoteConfig["config"].stringValue
        } catch {
            return nil
        }
    }
    
    func fetchConfig() async -> ConfigResponse? {
        guard let endpoint = await getRemoteEndpoint(),
                !endpoint.isEmpty,
              let url = URL(string: endpoint) else {
            
            return nil
        }
        
        var params: [String: Any] = [:]
        if let savedData = UserDefaults.standard.data(forKey: "conversionInfo"),
            let dict = try? JSONSerialization.jsonObject(with: savedData) as? [String: Any] {
            params = dict
        }
        
        params["af_id"] = AppsFlyerLib.shared().getAppsFlyerUID()
        params["bundle_id"] = Bundle.main.bundleIdentifier
        params["os"] = "iOS"
        params["store_id"] = "id6762455632"
        params["locale"] = Locale.current.language.languageCode?.identifier ?? "en"
        if let token = UserDefaults.standard.string(forKey: "pushToken"), !token.isEmpty {
            params["push_token"] = token
        }
        params["firebase_project_id"] = "97636827122"
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: params)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let decoder = JSONDecoder()
            return try decoder.decode(ConfigResponse.self, from: data)
            
        } catch {
            print("Config fetch error: \(error)")
            return nil
        }
    }
}
