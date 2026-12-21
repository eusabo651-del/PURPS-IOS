import Combine
import Foundation
import Security

private enum PurpouLicenseAPI {
    static let baseURL = URL(string: "https://keysauthapeyp.discloud.dev")!
    static let projectCredential = (Bundle.main.object(forInfoDictionaryKey: "PURPOUProjectCredential") as? String ?? "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
}

@MainActor
final class LicenseManager: ObservableObject {
    @Published private(set) var isActive = false
    @Published private(set) var isKeyValidated = false
    @Published var hasEnteredApp = false
    @Published private(set) var isBusy = false
    @Published private(set) var message: String?
    @Published private(set) var expiresAt: String?
    @Published private(set) var daysRemaining: Int?
    @Published var rememberKey = true

    private enum Endpoint: String {
        case activate = "activate"
        case validate = "validate"
    }

    private let keychainService = "com.purpou.cheats.activation"
    private let legacyKeychainService = "com.InjectBypass.activation"
    private let keyAccount = "license-key"
    private let deviceIDAccount = "device-id"
    private var requestInFlight = false
    private var cachedDeviceID: String?

    func rememberedKey() -> String? {
        storedKey()
    }

    func beginLaunchSession() {
        guard let savedKey = storedKey(), !savedKey.isEmpty else { return }
        sendRequest(key: savedKey, endpoint: .validate, silent: true)
    }

    func enterApp() {
        guard isKeyValidated else { return }
        hasEnteredApp = true
    }

    func resetValidation() {
        isKeyValidated = false
        hasEnteredApp = false
        message = nil
    }

    func activate(key: String, isAutoLogin: Bool = false) {
        let trimmedKey = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else { return }
        sendRequest(key: trimmedKey, endpoint: .activate, silent: isAutoLogin)
    }

    func refresh() {
        guard let savedKey = storedKey(), !savedKey.isEmpty else { return }
        sendRequest(key: savedKey, endpoint: .validate, silent: false)
    }

    func deactivate() {
        deleteKey()
        isActive = false
        isKeyValidated = false
        hasEnteredApp = false
        message = nil
        expiresAt = nil
        daysRemaining = nil
    }

    private func sendRequest(key: String, endpoint: Endpoint, silent: Bool) {
        guard !requestInFlight else { return }
        guard !PurpouLicenseAPI.projectCredential.isEmpty else {
            isActive = false
            isKeyValidated = false
            message = "Configuração pendente: adicione PURPOU_PROJECT_CREDENTIAL aos secrets do GitHub Actions."
            return
        }

        requestInFlight = true
        if !silent {
            isBusy = true
            message = nil
        }

        let deviceID = persistentDeviceID()
        Task { [weak self] in
            guard let self else { return }
            defer {
                self.requestInFlight = false
                if !silent { self.isBusy = false }
            }

            do {
                let endpointURL = PurpouLicenseAPI.baseURL
                    .appendingPathComponent("v1")
                    .appendingPathComponent(endpoint.rawValue)
                var request = URLRequest(url: endpointURL)
                request.httpMethod = "POST"
                request.timeoutInterval = 20
                request.cachePolicy = .reloadIgnoringLocalCacheData
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("application/json", forHTTPHeaderField: "Accept")
                request.setValue("Bearer \(PurpouLicenseAPI.projectCredential)", forHTTPHeaderField: "Authorization")
                request.httpBody = try JSONEncoder().encode(LicenseRequest(key: key, deviceID: deviceID))

                let (data, response) = try await URLSession.shared.data(for: request)
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw LicenseClientError.invalidResponse
                }

                let apiResponse = try? JSONDecoder().decode(LicenseResponse.self, from: data)
                guard (200..<300).contains(httpResponse.statusCode), apiResponse?.ok == true else {
                    self.isActive = false
                    self.isKeyValidated = false
                    if !silent {
                        self.message = Self.errorMessage(
                            code: apiResponse?.error,
                            statusCode: httpResponse.statusCode
                        )
                    }
                    return
                }

                self.isActive = true
                self.isKeyValidated = true
                self.expiresAt = apiResponse?.expiresAt ?? "Permanente"
                self.daysRemaining = nil
                self.message = endpoint == .activate
                    ? "Key ativada e validada com sucesso."
                    : "Key validada com sucesso."

                if self.rememberKey {
                    self.saveKey(key)
                } else {
                    self.deleteKey()
                }
            } catch {
                self.isActive = false
                self.isKeyValidated = false
                if !silent {
                    self.message = "Falha de conexão com o serviço de keys. Tente novamente."
                }
            }
        }
    }

    private static func errorMessage(code: String?, statusCode: Int) -> String {
        switch code {
        case "license_invalid_or_expired":
            return "Key inválida, expirada ou bloqueada."
        case "license_bound_to_another_device", "license_invalid_for_this_device":
            return "Esta key está vinculada a outro dispositivo. Solicite o reset do vínculo no painel."
        case "key_and_device_id_required":
            return "A API não recebeu a key e o ID do dispositivo."
        default:
            return "A API recusou a key (HTTP \(statusCode))."
        }
    }

    private func persistentDeviceID() -> String {
        if let cachedDeviceID { return cachedDeviceID }
        if let existing = readValue(service: keychainService, account: deviceIDAccount), !existing.isEmpty {
            cachedDeviceID = existing
            return existing
        }

        let newID = UUID().uuidString.lowercased()
        writeValue(newID, service: keychainService, account: deviceIDAccount)
        cachedDeviceID = newID
        return newID
    }

    private func storedKey() -> String? {
        if let current = readValue(service: keychainService, account: keyAccount), !current.isEmpty {
            return current
        }
        guard let legacy = readValue(service: legacyKeychainService, account: keyAccount), !legacy.isEmpty else {
            return nil
        }
        writeValue(legacy, service: keychainService, account: keyAccount)
        deleteValue(service: legacyKeychainService, account: keyAccount)
        return legacy
    }

    private func saveKey(_ value: String) {
        writeValue(value, service: keychainService, account: keyAccount)
        deleteValue(service: legacyKeychainService, account: keyAccount)
    }

    private func deleteKey() {
        deleteValue(service: keychainService, account: keyAccount)
        deleteValue(service: legacyKeychainService, account: keyAccount)
    }

    private func readValue(service: String, account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func writeValue(_ value: String, service: String, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: Data(value.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if updateStatus == errSecItemNotFound {
            var item = query
            attributes.forEach { item[$0.key] = $0.value }
            SecItemAdd(item as CFDictionary, nil)
        }
    }

    private func deleteValue(service: String, account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

private struct LicenseRequest: Encodable {
    let key: String
    let deviceID: String

    enum CodingKeys: String, CodingKey {
        case key
        case deviceID = "device_id"
    }
}

private struct LicenseResponse: Decodable {
    let ok: Bool?
    let status: String?
    let activated: Bool?
    let expiresAt: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case ok
        case status
        case activated
        case expiresAt = "expires_at"
        case error
    }
}

private enum LicenseClientError: Error {
    case invalidResponse
}
