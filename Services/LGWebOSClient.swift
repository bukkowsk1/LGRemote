import Foundation
import Combine

/// Self-signed TLS trust delegate scoped strictly to the user's configured TV host
/// (and private local-network hosts returned by the TV's pointer input socket).
final class LGTrustDelegate: NSObject, URLSessionWebSocketDelegate {
    var allowedHosts: Set<String> = []
    var onSocketOpen: ((URLSessionWebSocketTask) -> Void)?
    var onSocketClose: ((URLSessionWebSocketTask, String?) -> Void)?

    private func isPrivateLocalHost(_ host: String) -> Bool {
        if host.hasSuffix(".local") { return true }
        if host.hasPrefix("192.168.") || host.hasPrefix("10.") { return true }
        if host.hasPrefix("172.") {
            let parts = host.split(separator: ".")
            if parts.count >= 2, let second = Int(parts[1]), (16...31).contains(second) {
                return true
            }
        }
        return false
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        let host = challenge.protectionSpace.host
        if challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
           let trust = challenge.protectionSpace.serverTrust,
           (allowedHosts.contains(host) || isPrivateLocalHost(host)) {
            completionHandler(.useCredential, URLCredential(trust: trust))
        } else {
            completionHandler(.performDefaultHandling, nil)
        }
    }

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol protocol: String?
    ) {
        onSocketOpen?(webSocketTask)
    }

    func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        let reasonText = reason.flatMap { String(data: $0, encoding: .utf8) }
        onSocketClose?(webSocketTask, reasonText ?? "closed (\(closeCode.rawValue))")
    }
}

@MainActor
final class LGWebOSClient: ObservableObject {
    @Published var tvIP: String {
        didSet { UserDefaults.standard.set(tvIP, forKey: "lg_tv_ip") }
    }
    @Published var tvMAC: String {
        didSet { UserDefaults.standard.set(tvMAC, forKey: "lg_tv_mac") }
    }
    @Published var portMode: LGPortMode {
        didSet { UserDefaults.standard.set(portMode.rawValue, forKey: "lg_port_mode") }
    }
    @Published var state: LGConnectionState = .disconnected
    @Published var volume: Int = 0
    @Published var isMuted: Bool = false
    @Published var apps: [LGLaunchPoint] = []
    @Published var inputs: [LGExternalInput] = []
    @Published var pointerReady: Bool = false
    @Published var pointerStatus: String = "Disconnected"

    private let trustDelegate = LGTrustDelegate()
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 30
        trustDelegate.onSocketOpen = { [weak self] task in
            Task { @MainActor in
                guard let self else { return }
                if self.inputSocket === task {
                    self.pointerReady = true
                    self.pointerConnecting = false
                    self.pointerStatus = "Connected"
                    self.flushPendingPointerPayloads()
                }
            }
        }
        trustDelegate.onSocketClose = { [weak self] task, reason in
            Task { @MainActor in
                guard let self else { return }
                if self.inputSocket === task {
                    self.pointerReady = false
                    self.pointerConnecting = false
                    self.pointerStatus = "Closed: \(reason ?? "unknown")"
                }
            }
        }
        return URLSession(configuration: config, delegate: trustDelegate, delegateQueue: nil)
    }()

    private var mainSocket: URLSessionWebSocketTask?
    private var inputSocket: URLSessionWebSocketTask?
    private var pointerConnecting = false
    private var pointerRequestID: String = ""
    private var pendingPointerPayloads: [String] = []
    private var activeScheme: String = "wss"
    private var activePort: Int = 3001
    private var requestCounter = 0
    private var pendingCallbacks: [String: ([String: Any]) -> Void] = [:]
    private var fallbackAttempted = false

    init() {
        self.tvIP = UserDefaults.standard.string(forKey: "lg_tv_ip") ?? ""
        self.tvMAC = UserDefaults.standard.string(forKey: "lg_tv_mac") ?? ""
        if let raw = UserDefaults.standard.string(forKey: "lg_port_mode"),
           let mode = LGPortMode(rawValue: raw) {
            self.portMode = mode
        } else {
            self.portMode = .auto
        }
    }

    // MARK: - Client Key Storage

    private func clientKeyStorageKey(for ip: String) -> String {
        "lg_client_key_\(ip)"
    }

    var savedClientKey: String? {
        guard !tvIP.isEmpty else { return nil }
        return UserDefaults.standard.string(forKey: clientKeyStorageKey(for: tvIP))
    }

    func resetPairingKey() {
        guard !tvIP.isEmpty else { return }
        UserDefaults.standard.removeObject(forKey: clientKeyStorageKey(for: tvIP))
    }

    // MARK: - Connection

    func connect() {
        let trimmedIP = tvIP.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedIP.isEmpty else {
            state = .error("Enter TV IP in Setup")
            return
        }
        tvIP = trimmedIP
        disconnect()
        fallbackAttempted = false
        trustDelegate.allowedHosts = [trimmedIP]

        let schemeAndPort: (String, Int)
        switch portMode {
        case .auto, .wss3001:
            schemeAndPort = ("wss", 3001)
        case .ws3000:
            schemeAndPort = ("ws", 3000)
        }
        openMainSocket(scheme: schemeAndPort.0, port: schemeAndPort.1)
    }

    func disconnect() {
        mainSocket?.cancel(with: .goingAway, reason: nil)
        inputSocket?.cancel(with: .goingAway, reason: nil)
        mainSocket = nil
        inputSocket = nil
        pointerReady = false
        pointerConnecting = false
        pointerStatus = "Disconnected"
        pendingPointerPayloads.removeAll()
        pendingCallbacks.removeAll()
        state = .disconnected
    }

    private func openMainSocket(scheme: String, port: Int) {
        guard let url = URL(string: "\(scheme)://\(tvIP):\(port)") else {
            state = .error("Invalid TV IP")
            return
        }
        activeScheme = scheme
        activePort = port
        state = .connecting
        let task = session.webSocketTask(with: url)
        mainSocket = task
        task.resume()
        sendRegistration()
        listenMainSocket(task: task, scheme: scheme, port: port)
    }

    private func listenMainSocket(task: URLSessionWebSocketTask, scheme: String, port: Int) {
        task.receive { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                switch result {
                case .success(let message):
                    if case .string(let text) = message {
                        self.handleMainMessage(text)
                    } else if case .data(let data) = message,
                              let text = String(data: data, encoding: .utf8) {
                        self.handleMainMessage(text)
                    }
                    self.listenMainSocket(task: task, scheme: scheme, port: port)

                case .failure(let error):
                    guard self.mainSocket === task else { return }
                    if self.portMode == .auto && scheme == "wss" && !self.fallbackAttempted {
                        self.fallbackAttempted = true
                        self.openMainSocket(scheme: "ws", port: 3000)
                    } else {
                        self.pointerReady = false
                        self.pointerStatus = "Disconnected"
                        self.state = .error(error.localizedDescription)
                    }
                }
            }
        }
    }

    // MARK: - Registration Handshake

    private func sendRegistration() {
        var payload: [String: Any] = [
            "forcePairing": false,
            "pairingType": "PROMPT",
            "manifest": [
                "manifestVersion": 1,
                "appVersion": "1.0.0",
                "permissions": [
                    "LAUNCH",
                    "LAUNCH_WEBAPP",
                    "APP_TO_APP",
                    "CLOSE",
                    "CONTROL_AUDIO",
                    "CONTROL_DISPLAY",
                    "CONTROL_INPUT_JOYSTICK",
                    "CONTROL_INPUT_MEDIA_RECORDING",
                    "CONTROL_INPUT_MEDIA_PLAYBACK",
                    "CONTROL_INPUT_TV",
                    "CONTROL_MOUSE_AND_KEYBOARD",
                    "CONTROL_POWER",
                    "CONTROL_INPUT_TEXT",
                    "READ_APP_STATUS",
                    "READ_CURRENT_CHANNEL",
                    "READ_INPUT_DEVICE_LIST",
                    "READ_NETWORK_STATE",
                    "READ_RUNNING_APPS",
                    "READ_TV_CHANNEL_LIST",
                    "WRITE_NOTIFICATION_TOAST",
                    "READ_POWER_STATE",
                    "READ_COUNTRY_INFO",
                    "READ_SETTINGS",
                    "READ_UPDATE_INFO",
                    "READ_INSTALLED_APPS"
                ]
            ]
        ]

        if let key = savedClientKey {
            payload["client-key"] = key
        }

        let message: [String: Any] = [
            "type": "register",
            "id": "register_0",
            "payload": payload
        ]
        sendJSON(message)
    }

    private func handleMainMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = json["type"] as? String else { return }

        let id = json["id"] as? String ?? ""
        let payload = json["payload"] as? [String: Any] ?? [:]

        switch type {
        case "response":
            if id == "register_0" {
                state = .awaitingPairing
            } else if let callback = pendingCallbacks.removeValue(forKey: id) {
                callback(payload)
            }
        case "registered":
            if let key = payload["client-key"] as? String {
                UserDefaults.standard.set(key, forKey: clientKeyStorageKey(for: tvIP))
            }
            state = .connected
            openPointerInputSocket()
            refreshVolume()
            refreshApps()
            refreshInputs()
        case "error":
            let errText = json["error"] as? String ?? "TV rejected request"
            if id == "register_0" {
                state = .error(errText)
            } else if id == pointerRequestID {
                pointerConnecting = false
                pointerReady = false
                pointerStatus = "Error: \(errText)"
            }
            pendingCallbacks.removeValue(forKey: id)
        default:
            break
        }
    }

    // MARK: - Pointer Input Socket (Buttons & Trackpad)

    func openPointerInputSocket() {
        guard state == .connected, !pointerConnecting else { return }
        pointerConnecting = true
        pointerReady = false
        pointerStatus = "Requesting socket..."

        let rid = sendRequest(uri: "ssap://com.webos.service.networkinput/getPointerInputSocket") { [weak self] payload in
            guard let self else { return }
            guard let rawPath = payload["socketPath"] as? String,
                  var components = URLComponents(string: rawPath) else {
                self.pointerConnecting = false
                self.pointerStatus = "No socketPath in TV response"
                return
            }

            if let origHost = components.host {
                self.trustDelegate.allowedHosts.insert(origHost)
            }
            components.host = self.tvIP
            if components.scheme == nil || components.scheme?.isEmpty == true {
                components.scheme = self.activeScheme
            }
            if components.port == nil {
                components.port = self.activePort
            }

            guard let url = components.url else {
                self.pointerConnecting = false
                self.pointerStatus = "Invalid socketPath URL"
                return
            }

            self.pointerStatus = "Opening \(url.scheme ?? "wss")..."
            self.inputSocket?.cancel(with: .goingAway, reason: nil)
            var request = URLRequest(url: url)
            request.setValue("http://\(self.tvIP)", forHTTPHeaderField: "Origin")
            let task = self.session.webSocketTask(with: request)
            self.inputSocket = task
            task.resume()
            self.listenInputSocket(task: task)
        }
        pointerRequestID = rid
    }

    private func listenInputSocket(task: URLSessionWebSocketTask) {
        task.receive { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                guard self.inputSocket === task else { return }
                switch result {
                case .success:
                    if !self.pointerReady {
                        self.pointerReady = true
                        self.pointerConnecting = false
                        self.pointerStatus = "Connected"
                        self.flushPendingPointerPayloads()
                    }
                    self.listenInputSocket(task: task)
                case .failure(let error):
                    self.pointerReady = false
                    self.pointerConnecting = false
                    self.pointerStatus = "Error: \(error.localizedDescription)"
                }
            }
        }
    }

    private func flushPendingPointerPayloads() {
        guard let inputSocket, pointerReady else { return }
        let queued = pendingPointerPayloads
        pendingPointerPayloads.removeAll()
        for item in queued {
            inputSocket.send(.string(item)) { [weak self] error in
                if let error {
                    Task { @MainActor in
                        self?.pointerReady = false
                        self?.pointerStatus = "Send error: \(error.localizedDescription)"
                    }
                }
            }
        }
    }

    private func sendPointerPayload(_ raw: String) {
        guard state == .connected else { return }
        guard let inputSocket, pointerReady else {
            if pendingPointerPayloads.count >= 5 {
                pendingPointerPayloads.removeFirst()
            }
            pendingPointerPayloads.append(raw)
            if !pointerConnecting {
                openPointerInputSocket()
            }
            return
        }
        inputSocket.send(.string(raw)) { [weak self] error in
            if let error {
                Task { @MainActor in
                    self?.pointerReady = false
                    self?.pointerStatus = "Send error: \(error.localizedDescription)"
                }
            }
        }
    }

    // MARK: - Public Remote Commands

    func press(_ button: LGButton) {
        sendPointerPayload("type:button\nname:\(button.rawValue)\n\n")
    }

    func movePointer(dx: Int, dy: Int) {
        sendPointerPayload("type:move\ndx:\(dx)\ndy:\(dy)\ndown:0\n\n")
    }

    func clickPointer() {
        sendPointerPayload("type:click\n\n")
    }

    func scrollPointer(dy: Int) {
        sendPointerPayload("type:scroll\ndx:0\ndy:\(dy)\n\n")
    }

    func powerOff() {
        sendRequest(uri: "ssap://system/turnOff")
    }

    func powerOn() -> String? {
        guard !tvMAC.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return "Add your TV MAC address in Setup to use Wake-on-LAN."
        }
        do {
            try WakeOnLAN.send(macAddress: tvMAC, tvIP: tvIP)
            return nil
        } catch {
            return error.localizedDescription
        }
    }

    func volumeUp() {
        sendRequest(uri: "ssap://audio/volumeUp") { [weak self] _ in
            self?.refreshVolume()
        }
    }

    func volumeDown() {
        sendRequest(uri: "ssap://audio/volumeDown") { [weak self] _ in
            self?.refreshVolume()
        }
    }

    func toggleMute() {
        let nextMute = !isMuted
        sendRequest(uri: "ssap://audio/setMute", payload: ["mute": nextMute]) { [weak self] _ in
            self?.isMuted = nextMute
        }
    }

    func channelUp() {
        sendRequest(uri: "ssap://tv/channelUp")
    }

    func channelDown() {
        sendRequest(uri: "ssap://tv/channelDown")
    }

    func mediaPlay() { sendRequest(uri: "ssap://media.controls/play") }
    func mediaPause() { sendRequest(uri: "ssap://media.controls/pause") }
    func mediaStop() { sendRequest(uri: "ssap://media.controls/stop") }
    func mediaRewind() { sendRequest(uri: "ssap://media.controls/rewind") }
    func mediaFastForward() { sendRequest(uri: "ssap://media.controls/fastForward") }

    func refreshVolume() {
        sendRequest(uri: "ssap://audio/getVolume") { [weak self] payload in
            if let vol = payload["volume"] as? Int { self?.volume = vol }
            if let muted = payload["muted"] as? Bool { self?.isMuted = muted }
        }
    }

    func refreshApps() {
        sendRequest(uri: "ssap://com.webos.applicationManager/listLaunchPoints") { [weak self] payload in
            guard let list = payload["launchPoints"] as? [[String: Any]] else { return }
            let parsed = list.compactMap { item -> LGLaunchPoint? in
                guard let id = item["id"] as? String,
                      let title = item["title"] as? String else { return nil }
                let icon = item["icon"] as? String
                return LGLaunchPoint(id: id, title: title, iconURL: icon)
            }
            self?.apps = parsed.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    func launchApp(id: String) {
        sendRequest(uri: "ssap://com.webos.applicationManager/launch", payload: ["id": id])
    }

    func refreshInputs() {
        sendRequest(uri: "ssap://tv/getExternalInputList") { [weak self] payload in
            guard let devices = payload["devices"] as? [[String: Any]] else { return }
            let parsed = devices.compactMap { dev -> LGExternalInput? in
                guard let id = dev["id"] as? String,
                      let label = dev["label"] as? String else { return nil }
                let connected = dev["connected"] as? Bool ?? false
                return LGExternalInput(id: id, label: label, connected: connected)
            }
            self?.inputs = parsed
        }
    }

    func switchInput(id: String) {
        sendRequest(uri: "ssap://tv/switchInput", payload: ["inputId": id])
    }

    func insertText(_ text: String, replace: Bool = false) {
        sendRequest(
            uri: "ssap://com.webos.service.ime/insertText",
            payload: ["text": text, "replace": replace ? 1 : 0]
        )
    }

    func sendEnterKey() {
        sendRequest(uri: "ssap://com.webos.service.ime/sendEnterKey")
    }

    func deleteCharacters(count: Int = 1) {
        sendRequest(uri: "ssap://com.webos.service.ime/deleteCharacters", payload: ["count": count])
    }

    func sendToast(_ text: String) {
        sendRequest(uri: "ssap://system.notifications/createToast", payload: ["message": text])
    }

    // MARK: - Low-level SSAP Helpers

    @discardableResult
    private func sendRequest(
        uri: String,
        payload: [String: Any] = [:],
        completion: (([String: Any]) -> Void)? = nil
    ) -> String {
        requestCounter += 1
        let id = "req_\(requestCounter)"
        if let completion {
            pendingCallbacks[id] = completion
        }
        let message: [String: Any] = [
            "type": "request",
            "id": id,
            "uri": uri,
            "payload": payload
        ]
        sendJSON(message)
        return id
    }

    private func sendJSON(_ object: [String: Any]) {
        guard let mainSocket,
              let data = try? JSONSerialization.data(withJSONObject: object),
              let string = String(data: data, encoding: .utf8) else { return }
        mainSocket.send(.string(string)) { _ in }
    }
}
