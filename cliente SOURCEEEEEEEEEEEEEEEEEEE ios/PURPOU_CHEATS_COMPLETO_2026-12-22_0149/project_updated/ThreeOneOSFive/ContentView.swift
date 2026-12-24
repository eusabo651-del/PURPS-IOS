import SwiftUI
import UIKit
import AVFoundation

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var licenseManager: LicenseManager
    @State private var showSettings = false
    @State private var showCleaner = false
    @StateObject private var patchStore = PatchProjectStore()
    @State private var patchOperationBusy = false
    @State private var patchMessage = "PRONTO — SELECIONE UM PATCH"
    @State private var selectedGame: GameMode = .normal
    // FF Normal states - Apenas 3 patches
    @State private var aimDragEnabled = false
    @State private var aimBodyPackageEnabled = false
    @State private var hspeitoffEnabled = false
    @State private var greenHologramEnabled = false
    // FF MAX states - Apenas 3 patches
    @State private var maxAimDragEnabled = false
    @State private var maxAimBodyPackageEnabled = false
    @State private var maxHspeitoffEnabled = false

    private enum GameMode: String, CaseIterable {
        case normal = "FF NORMAL"
        case max    = "FF MAX"
        case gbox   = "GBOX"
        var launchScheme: String { 
            switch self {
            case .normal: return "freefireth"
            case .max: return "freefiremax"
            case .gbox: return "gbox" // ou o scheme correto do GBox
            }
        }
        var patchPrefix: String { self == .normal ? "ZeroM$" : "OGIOS" }
        var displayColor: Color { 
            switch self {
            case .normal: return AppTheme.accent
            case .max: return Color(red: 1.0, green: 0.3, blue: 0.3)
            case .gbox: return Color(red: 0.3, green: 1.0, blue: 0.3) // Verde para GBox
            }
        }
        var bundleID: String {
            switch self {
            case .normal: return "com.dts.freefireth"
            case .max: return "com.dts.freefiremax"
            case .gbox: return "com.gbox.app" // Bundle ID do GBox
            }
        }
    }

    var body: some View {
        ZStack {
            AnimatedHyperBackdrop()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    brandHeader
                    gameLaunchPanel
                    devicePanel
                    patchOptions
                    cleanerSection
                    footerStatus
                    developerCredits
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .environmentObject(licenseManager)
        }
        .sheet(isPresented: $showCleaner) {
            CleanerView()
        }
        .sheet(item: $patchStore.passwordRequest, onDismiss: patchStore.cancelUnlock) { _ in
            PatchUnlockPrompt(store: patchStore)
        }
        .onAppear { syncPatchStates() }
        .onChange(of: scenePhase) { phase in
            guard phase == .active, !patchOperationBusy else { return }
            syncPatchStates()
            patchMessage = "PRONTO — SELECIONE UM PATCH"
        }
    }

    private var brandHeader: some View {
        ZStack(alignment: .center) {
            VStack(spacing: 4) {
                BrandLogoView(height: 44)
                Text("CENTRAL DE PATCHES")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.7)
                    .foregroundStyle(AppTheme.accent)
            }
            .frame(maxWidth: .infinity, alignment: .center)

            HStack {
                Spacer()
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(AppTheme.accent)
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.38), in: Circle())
                        .overlay(Circle().stroke(AppTheme.accent.opacity(0.42), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Open settings")
            }
        }
        .padding(.vertical, 4)
    }

    private var devicePanel: some View {
        VStack(spacing: 0) {
            panelTitle("STATUS DO DISPOSITIVO", icon: "shield.lefthalf.filled")
            statusRow(icon: "apple.logo", title: "iOS", value: AppInfo.osVersion, color: AppTheme.secondaryAccent)
            statusRow(icon: "iphone", title: "Dispositivo", value: AppInfo.displayMachineName, color: AppTheme.secondaryAccent)
            statusRow(icon: "checkmark.seal.fill", title: "Suporte", value: appState.isSupported ? "SUPORTADO" : "NÃO SUPORTADO", color: appState.isSupported ? .green : .red)
            
            // Diagnóstico de detecção do Free Fire
            HStack(spacing: 12) {
                Image(systemName: "app.badge.checkmark").font(.system(size: 17, weight: .bold)).foregroundStyle(AppTheme.accent).frame(width: 24)
                Text("Free Fire").font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(.white.opacity(0.58))
                Spacer()
                Button {
                    testFFDetection()
                } label: {
                    Text("Testar").font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(.white).padding(.horizontal, 10).padding(.vertical, 6).background(AppTheme.accent.opacity(0.3), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 14)
        }
        .padding(16)
        .background(Color.black.opacity(0.42), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(AppTheme.accent.opacity(0.38), lineWidth: 1))
    }

    private var patchOptions: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                panelTitle("OPÇÕES DE PATCH", icon: "bolt.fill")
                Spacer()
                Text("SELECIONE PARA ATIVAR")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }
            
            // Game mode switcher
            HStack(spacing: 0) {
                ForEach(GameMode.allCases, id: \.rawValue) { mode in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                            selectedGame = mode
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: mode == .normal ? "gamecontroller.fill" : "bolt.shield.fill")
                                .font(.system(size: 11, weight: .bold))
                            Text(mode.rawValue)
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .tracking(1)
                        }
                        .foregroundStyle(selectedGame == mode ? .white : .white.opacity(0.45))
                        .frame(maxWidth: .infinity, minHeight: 36)
                        .background(
                            selectedGame == mode ? AppTheme.accent.opacity(0.28) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(selectedGame == mode ? AppTheme.accent.opacity(0.7) : Color.clear, lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color.black.opacity(0.38), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(AppTheme.accent.opacity(0.18), lineWidth: 1))

            if selectedGame == .normal {
                VStack(spacing: 9) {
                    patchRow(name: "HS Alto + Pescoço + Antena", target: "FREE FIRE • NORMAL", package: "Cryptroic File (6).3105",  color: AppTheme.accent, state: $aimDragEnabled)
                    patchRow(name: "Balas Mágicas",             target: "FREE FIRE • NORMAL", package: "Cryptroic File (7).3105", color: AppTheme.accent, state: $aimBodyPackageEnabled)
                    patchRow(name: "HS Pescoço + Antena",       target: "FREE FIRE • NORMAL", package: "Cryptroic File (9).3105",  color: AppTheme.accent, state: $hspeitoffEnabled)
                    patchRow(name: "Green Hologram",            target: "FREE FIRE • NORMAL", package: "GREEN HOLOGRAM FF NORMAL.3105", color: AppTheme.accent, state: $greenHologramEnabled)
                    unavailablePatchRow(name: "Txt Mandela", target: "FREE FIRE • NORMAL", detail: "PATCH NÃO ENCONTRADO NO ZIP")
                }
                .transition(.opacity.combined(with: .move(edge: .leading)))
            } else {
                VStack(spacing: 9) {
                    patchRow(name: "HS Alto + Pescoço + Antena", target: "FREE FIRE • MAX", package: "Cryptroic File (6).3105",  color: AppTheme.accent, state: $maxAimDragEnabled)
                    patchRow(name: "Balas Mágicas",             target: "FREE FIRE • MAX", package: "Cryptroic File (7).3105", color: AppTheme.accent, state: $maxAimBodyPackageEnabled)
                    patchRow(name: "HS Pescoço + Antena",       target: "FREE FIRE • MAX", package: "Cryptroic File (9).3105",  color: AppTheme.accent, state: $maxHspeitoffEnabled)
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            }

            HStack(spacing: 8) {
                Circle().fill(patchMessage.localizedCaseInsensitiveContains("successful") ? .green : AppTheme.accent).frame(width: 7, height: 7)
                Text(patchOperationBusy ? "PROCESSANDO PATCH…" : patchMessage)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                    .lineLimit(2)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.34), in: Capsule())
        }
    }

    private func patchRow(name: String, target: String, package: String, color: Color, state: Binding<Bool>) -> some View {
        PatchToggleRow(name: name, target: target, color: color, isEnabled: state, isBusy: patchOperationBusy) {
            togglePatch(packageFilename: package, state: state, name: name)
        }
    }

    private var gameLaunchPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            panelTitle("INICIAR JOGO", icon: "arrow.up.forward.app.fill")
            HStack(spacing: 12) {
                if selectedGame == .normal {
                    launchButton(title: "FF NORMAL", subtitle: "Free Fire Normal", color: AppTheme.accent, scheme: "freefireth")
                } else {
                    launchButton(title: "FF MAX", subtitle: "Free Fire MAX", color: AppTheme.accent, scheme: "freefiremax")
                }
            }
        }
    }

    private var cleanerSection: some View {
        Button {
            showCleaner = true
        } label: {
            Label("Bypass SS", systemImage: "trash.slash.fill")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(AppTheme.accent.opacity(0.52), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Open cache and temporary files cleaner")
    }

    private func launchButton(title: String, subtitle: String, color: Color, scheme: String) -> some View {
        Button { openGame(scheme: scheme) } label: {
            VStack(alignment: .leading, spacing: 7) {
                Image(systemName: "arrow.up.right.square.fill")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
            .padding(.horizontal, 14)
            .background(Color.black.opacity(0.40), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.38), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func lockedLaunchButton(title: String, subtitle: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Image(systemName: "lock.fill")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(color.opacity(0.72))
            Text(title)
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
            Text(subtitle)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(color.opacity(0.72))
        }
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .leading)
        .padding(.horizontal, 14)
        .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(color.opacity(0.24), lineWidth: 1))
        .opacity(0.72)
        .accessibilityLabel("FF MAX locked, coming soon")
    }

    private var footerStatus: some View {
        HStack(spacing: 10) {
            Circle().fill(.green).frame(width: 9, height: 9).shadow(color: .green, radius: 6)
            Text("SISTEMA PRONTO")
                .font(.system(size: 10, weight: .black, design: .rounded))
                .tracking(1.2)
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Text("PURPOU CHEATS • PRONTO")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.accent.opacity(0.8))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .background(Color.black.opacity(0.45), in: Capsule())
        .overlay(Capsule().stroke(AppTheme.accent.opacity(0.2), lineWidth: 1))
    }

    private var developerCredits: some View {
        VStack(spacing: 10) {
            Text("Desenvolvido por Purpou cheats.")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
                .multilineTextAlignment(.center)

            Text("Entrar no Discord")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.secondaryAccent.opacity(0.85))

            HStack(spacing: 10) {
                channelButton(title: "Purpou dev", url: "https://discord.gg/s6WY3dvT4r")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    private func channelButton(title: String, url: String) -> some View {
        Button {
            guard let destination = URL(string: url) else { return }
            UIApplication.shared.open(destination)
        } label: {
            Label(title, systemImage: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(AppTheme.accent.opacity(0.18), in: Capsule())
                .overlay(Capsule().stroke(AppTheme.accent.opacity(0.42), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func panelTitle(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 12, weight: .black, design: .rounded))
            .tracking(1.4)
            .foregroundStyle(AppTheme.accent)
    }

    private func statusRow(icon: String, title: String, value: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 17, weight: .bold)).foregroundStyle(color).frame(width: 24)
            Text(title).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(.white.opacity(0.58))
            Spacer()
            Text(value).font(.system(size: 14, weight: .black, design: .rounded)).foregroundStyle(.white)
        }
        .padding(.top, 14)
    }

    private func syncPatchStates() {
        // FF Normal - Apenas 3 patches
        aimDragEnabled            = isPatchActive("Cryptroic File (6).3105")
        aimBodyPackageEnabled     = isPatchActive("Cryptroic File (7).3105")
        hspeitoffEnabled          = isPatchActive("Cryptroic File (9).3105")
        greenHologramEnabled      = isPatchActive("GREEN HOLOGRAM FF NORMAL.3105")
        // FF MAX - Apenas 3 patches
        maxAimDragEnabled         = isPatchActive("Cryptroic File (6).3105")
        maxAimBodyPackageEnabled  = isPatchActive("Cryptroic File (7).3105")
        maxHspeitoffEnabled       = isPatchActive("Cryptroic File (9).3105")
    }

    private func isPatchActive(_ packageFilename: String) -> Bool {
        patchStore.items.first(where: { $0.packageURL.lastPathComponent.caseInsensitiveCompare(packageFilename) == .orderedSame })
            .flatMap { DevicePatchService.latestReceipt(projectID: $0.id) } != nil
    }

    private enum PatchActionResult {
        case applied
        case restored
        case unavailable(String)
    }

    private func setPatchState(for packageFilename: String, enabled: Bool) {
        switch packageFilename {
        // FF Normal - Apenas 3 patches
        case "Cryptroic File (6).3105":  aimDragEnabled = enabled
        case "Cryptroic File (7).3105": aimBodyPackageEnabled = enabled
        case "Cryptroic File (9).3105":  hspeitoffEnabled = enabled
        case "GREEN HOLOGRAM FF NORMAL.3105": greenHologramEnabled = enabled
        // FF MAX - Apenas 3 patches (mesmos nomes, mas detecta pelo selectedGame)
        default:
            // Para FF MAX, usa os mesmos arquivos
            if selectedGame == .max {
                switch packageFilename {
                case "Cryptroic File (6).3105":  maxAimDragEnabled = enabled
                case "Cryptroic File (7).3105": maxAimBodyPackageEnabled = enabled
                case "Cryptroic File (9).3105":  maxHspeitoffEnabled = enabled
                default: break
                }
            }
        }
    }

    private func togglePatch(packageFilename: String, state: Binding<Bool>, name: String = "") {
        guard !patchOperationBusy else { return }
        guard let item = patchStore.items.first(where: { $0.packageURL.lastPathComponent.caseInsensitiveCompare(packageFilename) == .orderedSame }) else {
            patchMessage = "ERROR — PACKAGE NOT FOUND"
            log("patch: package not found: \(packageFilename)")
            state.wrappedValue = false
            return
        }

        let wasEnabled = state.wrappedValue
        patchOperationBusy = true
        patchMessage = wasEnabled ? "Desativando patch..." : "Ativando patch..."
        let project = item.project
        let projectID = item.id
        let patchDisplayName = name

        DispatchQueue.global(qos: .userInitiated).async {
            let result: PatchActionResult
            do {
                if wasEnabled {
                    // Tenta restaurar — se não tiver receipt, desativa mesmo assim
                    if let receipt = DevicePatchService.latestReceipt(projectID: projectID) {
                        _ = try? DevicePatchService.restore(receipt: receipt)
                    }
                    DevicePatchService.forceClearReceipt(projectID: projectID)
                    result = .restored
                } else {
                    var resolvedProject = project
                    if resolvedProject == nil {
                        // Tenta desbloquear automaticamente com a senha interna caso ainda esteja bloqueado
                        if let data = try? PatchProjectLibrary.readPackage(at: item.packageURL),
                           let unlocked = try? PatchPackageCodec.decode(data, password: PatchPackageCodec.bundledResourcePassword) {
                            try? PatchKeyStore.store(unlocked.contentKey, for: item.summary)
                            resolvedProject = unlocked.project
                        }
                    }

                    guard let projectToApply = resolvedProject else {
                        result = .unavailable("PASSWORD REQUIRED — UNLOCK PACKAGE")
                        DispatchQueue.main.async {
                            self.patchStore.requestUnlock(for: item)
                            self.patchMessage = "PASSWORD REQUIRED — ENTER PACKAGE PASSWORD"
                            self.patchOperationBusy = false
                        }
                        return
                    }
                    let isMax = self.selectedGame == .max || packageFilename.hasPrefix("OGIOS")
                    let targetBundle = isMax ? "com.dts.freefiremax" : "com.dts.freefireth"
                    
                    // Diagnóstico: verificar se o app está detectável
                    log("patch: attempting to apply \(targetBundle)")
                    if let path = ContainerStore.resolveAppContainerPath(bundleID: targetBundle) {
                        log("patch: ✅ container resolved: \(path)")
                    } else {
                        log("patch: ❌ container NOT resolved for \(targetBundle)")
                        // Tentar método alternativo
                        if let scanned = ContainerStore.resolveAppContainerPathByMetadataScan(bundleID: targetBundle) {
                            log("patch: ✅ metadata scan found: \(scanned)")
                        }
                    }
                    
                    _ = try DevicePatchService.apply(project: projectToApply, targetBundleID: targetBundle)
                    result = .applied
                }
            } catch {
                if wasEnabled {
                    DevicePatchService.forceClearReceipt(projectID: projectID)
                    result = .restored
                } else {
                    let errorMessage = String(describing: error)
                    log("patch: apply failed with error: \(errorMessage)")
                    if errorMessage.contains("targetBundleIDAvailability") || errorMessage.contains("targetAppUnavailable") {
                        result = .unavailable("❌ Free Fire não detectado. Verifique:\n1. Free Fire está instalado?\n2. Já abriu o Free Fire pelo menos 1 vez?\n3. iOS \(AppInfo.osVersion) pode precisar de permissões extras")
                    } else {
                        result = .unavailable("FAILED — \(errorMessage)")
                    }
                }
            }

            DispatchQueue.main.async {
                switch result {
                case .applied:
                    self.setPatchState(for: packageFilename, enabled: true)
                    self.patchMessage = "✅ Patch Ativado — Abra o Free Fire!"
                    PatchAudioFeedback.bypassActivated()
                case .restored:
                    self.setPatchState(for: packageFilename, enabled: false)
                    self.patchMessage = "✅ Patch Desativado"
                    PatchAudioFeedback.originalRestored()
                case .unavailable(let message):
                    self.patchMessage = message
                    self.setPatchState(for: packageFilename, enabled: false)
                }
                self.patchOperationBusy = false
            }
        }
    }

    private func unavailablePatchRow(name: String, target: String, detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "questionmark.folder.fill")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.orange)
                .frame(width: 32, height: 32)
                .background(Color.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 15, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.72))
                Text("\(target) • \(detail)")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(.orange.opacity(0.82))
            }

            Spacer()
            Image(systemName: "lock.fill")
                .foregroundStyle(.white.opacity(0.36))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.orange.opacity(0.24), lineWidth: 1))
        .accessibilityLabel("\(name), arquivo de patch não encontrado")
    }

    private func openGame(scheme: String) {
        guard let url = URL(string: "\(scheme)://") else { return }
        UIApplication.shared.open(url, options: [:]) { success in
            log("launch: \(scheme) success=\(success)")
        }
    }
    
    private func testFFDetection() {
        let bundles = ["com.dts.freefireth", "com.dts.freefiremax"]
        var results: [String] = []
        
        for bundleID in bundles {
            let gameName = bundleID.contains("max") ? "FF MAX" : "FF Normal"
            if let path = ContainerStore.resolveAppContainerPath(bundleID: bundleID) {
                results.append("✅ \(gameName): DETECTADO\n   \(path)")
                log("test: \(bundleID) -> \(path)")
            } else if let scanned = ContainerStore.resolveAppContainerPathByMetadataScan(bundleID: bundleID) {
                results.append("⚠️ \(gameName): Detectado via scan\n   \(scanned)")
                log("test: \(bundleID) -> scan: \(scanned)")
            } else {
                results.append("❌ \(gameName): NÃO ENCONTRADO")
                log("test: \(bundleID) -> NOT FOUND")
            }
        }
        
        let message = results.joined(separator: "\n\n")
        patchMessage = "DIAGNÓSTICO:\n\(message)"
        
        // Show alert with detailed info
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let alert = UIAlertController(
                title: "Diagnóstico Free Fire",
                message: message,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = scene.windows.first,
               let rootVC = window.rootViewController {
                rootVC.present(alert, animated: true)
            }
        }
    }
}

private struct PatchToggleRow: View {
    let name: String
    let target: String
    let color: Color
    @Binding var isEnabled: Bool
    let isBusy: Bool
    let action: () -> Void

    var body: some View {
        Button(action: {
            guard !isBusy else { return }
            action()
        }) {
            HStack(spacing: 12) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(color)
                    .frame(width: 32, height: 32)
                    .background(color.opacity(isEnabled ? 0.24 : 0.10), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(target)
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1.0)
                        .foregroundStyle(color)
                }

                Spacer()

                // Custom animated slide switch (checkbox slide / tracinho que arrasta pro lado)
                ZStack(alignment: isEnabled ? .trailing : .leading) {
                    Capsule()
                        .fill(isEnabled ? color : Color.white.opacity(0.18))
                        .frame(width: 46, height: 26)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 22, height: 22)
                        .padding(2)
                        .shadow(color: Color.black.opacity(0.3), radius: 2, x: 0, y: 1)
                }
                .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isEnabled)
            }
            .contentShape(Rectangle())
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.black.opacity(0.42), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(isEnabled ? color.opacity(0.75) : color.opacity(0.24), lineWidth: isEnabled ? 1.4 : 1)
            )
            .shadow(color: isEnabled ? color.opacity(0.18) : .clear, radius: 8)
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
        .accessibilityLabel("\(name), \(target), \(isEnabled ? "Ativado" : "Desativado")")
    }
}

private enum PatchAudioFeedback {
    private static let synthesizer = AVSpeechSynthesizer()
    static func bypassActivated() { speak("Bypass ativado") }
    static func originalRestored() { speak("Bypass desativado") }
    private static func speak(_ message: String) {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true, options: [])
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: message)
        let voices = AVSpeechSynthesisVoice.speechVoices()
        utterance.voice = voices.first(where: {
            ($0.language.hasPrefix("pt-BR") || $0.language.hasPrefix("pt-PT") || $0.language.hasPrefix("pt")) && $0.gender == .female && $0.quality == .enhanced
        }) ?? voices.first(where: {
            $0.language.hasPrefix("pt-BR") || $0.language.hasPrefix("pt-PT") || $0.language.hasPrefix("pt")
        }) ?? AVSpeechSynthesisVoice(language: "pt-BR")
        utterance.rate = 0.43
        utterance.pitchMultiplier = 1.10
        utterance.volume = 0.90
        synthesizer.speak(utterance)
    }
}

private struct PatchUnlockPrompt: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var store: PatchProjectStore
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField("Package password", text: $password)
                        .textContentType(.password)
                        .submitLabel(.done)
                        .onSubmit(unlock)
                        .onChange(of: password) { _ in store.clearUnlockError() }
                    if let errorKey = store.unlockErrorKey {
                        Text(AppLanguage.english.text(errorKey))
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("Digite a senha uma vez para desbloquear este pacote neste dispositivo.")
                }
            }
            .navigationTitle("Unlock package")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Unlock", action: unlock)
                        .disabled(password.isEmpty || store.isBusy)
                }
            }
        }
    }

    private func unlock() {
        guard !password.isEmpty else { return }
        store.unlock(password: password)
    }
}

struct AnimatedHyperBackdrop: View {
    @State private var animate = false
    var body: some View {
        GeometryReader { proxy in
            ZStack {
                AppTheme.pageBackground
                Circle()
                    .fill(AppTheme.accent.opacity(0.12))
                    .frame(width: 280, height: 280)
                    .blur(radius: 70)
                    .offset(x: animate ? 120 : -120, y: -proxy.size.height * 0.23)
                Circle()
                    .fill(AppTheme.secondaryAccent.opacity(0.08))
                    .frame(width: 260, height: 260)
                    .blur(radius: 80)
                    .offset(x: animate ? -100 : 100, y: proxy.size.height * 0.22)
                GridOverlay()
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 7).repeatForever(autoreverses: true)) { animate = true }
            }
        }
    }
}

private struct GridOverlay: View {
    var body: some View {
        Canvas { context, size in
            var path = Path()
            let spacing: CGFloat = 44
            stride(from: CGFloat(0), through: size.width, by: spacing).forEach { x in
                path.move(to: CGPoint(x: x, y: 0)); path.addLine(to: CGPoint(x: x, y: size.height))
            }
            stride(from: CGFloat(0), through: size.height, by: spacing).forEach { y in
                path.move(to: CGPoint(x: 0, y: y)); path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(path, with: .color(AppTheme.accent.opacity(0.055)), lineWidth: 1)
        }
    }
}
