import Combine
import Foundation
import Security
import UIKit

// API de validação de keys
private let kAPIBaseURL = "https://inject-store-api.onrender.com"

@MainActor
final class LicenseManager: ObservableObject {

    @Published private(set) var isActive         = false
    @Published private(set) var isKeyValidated   = false
    @Published var hasEnteredApp                 = false
    @Published private(set) var isBusy           = false
    @Published private(set) var message: String?
    @Published private(set) var expiresAt: String?
    @Published private(set) var daysRemaining: Int?
    @Published var rememberKey = true

    private let service     = "com.InjectBypass.activation"
    private let keyAccount  = "license-key"

    init() {
        // Inicia na tela de login
    }

    var hasRememberedKey: Bool {
        if let k = storedKey(), !k.isEmpty { return true }
        return false
    }

    func beginLaunchSession() {
        // Se houver chave salva, verifica via API
        if let saved = storedKey(), !saved.isEmpty {
            verifyAPI(key: saved, silent: true)
        }
    }

    func enterApp() {
        guard isKeyValidated else { return }
        hasEnteredApp = true
    }

    func resetValidation() {
        isKeyValidated = false
        hasEnteredApp  = false
        message        = nil
    }

    func activate(key: String, isAutoLogin: Bool = false) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        verifyAPI(key: trimmed, silent: false)
    }

    func rememberedKey() -> String? { storedKey() }

    func refresh() {
        guard let saved = storedKey(), !saved.isEmpty else { return }
        verifyAPI(key: saved, silent: false)
    }

    func deactivate() {
        deleteKey()
        isActive       = false
        isKeyValidated = false
        hasEnteredApp  = false
        message        = nil
        expiresAt      = nil
        daysRemaining  = nil
    }

    // MARK: - Validação via API

    private func verifyAPI(key: String, silent: Bool) {
        if !silent { isBusy = true }

        guard let url = URL(string: "\(kAPIBaseURL)/v") else {
            handleError("Erro: URL inválida", silent: silent)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 15

        let body: [String: Any] = ["key": key]
        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
            handleError("Erro ao processar dados", silent: silent)
            return
        }
        request.httpBody = jsonData

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if let error = error {
                    self.handleError("Erro de conexão: \(error.localizedDescription)", silent: silent)
                    return
                }

                guard let data = data else {
                    self.handleError("Nenhum dado recebido da API", silent: silent)
                    return
                }

                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                        let valid = json["valid"] as? Bool ?? false
                        let message = json["message"] as? String
                        let status = json["status"] as? String

                        if valid {
                            // Key válida
                            self.isKeyValidated = true
                            self.isActive       = true
                            self.expiresAt      = "Verificar no painel"
                            self.message        = "✅ Key validada com sucesso!"
                            
                            if self.rememberKey {
                                self.saveKey(key)
                            }
                        } else {
                            // Key inválida
                            self.isKeyValidated = false
                            self.isActive       = false
                            self.deleteKey()
                            
                            if !silent {
                                self.message = "❌ " + (message ?? "Key inválida ou expirada")
                            }
                        }
                    } else {
                        self.handleError("Resposta da API inválida", silent: silent)
                    }
                } catch {
                    self.handleError("Erro ao processar resposta: \(error.localizedDescription)", silent: silent)
                }
                
                if !silent {
                    self.isBusy = false
                }
            }
        }.resume()
    }

    private func handleError(_ errorMessage: String, silent: Bool) {
        isKeyValidated = false
        isActive       = false
        
        if !silent {
            message = errorMessage
            isBusy  = false
        }
    }

    // MARK: - Keychain

    private func storedKey() -> String? {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount,
            kSecReturnData as String:  true,
            kSecMatchLimit as String:  kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func saveKey(_ value: String) {
        let base: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount
        ]
        SecItemDelete(base as CFDictionary)
        var item = base
        item[kSecValueData as String]      = Data(value.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        SecItemAdd(item as CFDictionary, nil)
    }

    private func deleteKey() {
        let query: [String: Any] = [
            kSecClass as String:       kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: keyAccount
        ]
        SecItemDelete(query as CFDictionary)
    }
}
