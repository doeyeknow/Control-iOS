import Foundation
import JavaScriptCore

/// Runs unsigned script modules inside the signed app.
///
/// iOS will not execute unsigned native code: executable pages must be
/// code-signed. Scripts are different — they are interpreted by
/// JavaScriptCore inside the app sandbox and only reach the narrow
/// `control` API below. No network, file, keychain, or relay access is
/// exposed to scripts.
final class ModuleRuntime {
    static let shared = ModuleRuntime()

    private(set) var logLines: [String] = []
    private(set) var lastError: String?

    func run(script: String, moduleId: String = "local",
             capabilities: Set<String> = ["log", "prefs", "homepage", "toast"]) {
        logLines = []
        lastError = nil
        guard let context = JSContext() else {
            lastError = "script engine unavailable"
            return
        }
        context.exceptionHandler = { [weak self] _, exception in
            self?.lastError = exception?.toString() ?? "script error"
        }

        let log: @convention(block) (String) -> Void = { [weak self] message in
            guard capabilities.contains("log") else { return }
            self?.logLines.append(message)
        }
        let setHomepage: @convention(block) (String) -> Void = { url in
            guard capabilities.contains("homepage") else { return }
            UserDefaults.standard.set(url, forKey: "module.homepage")
        }
        let getPref: @convention(block) (String) -> String = { key in
            guard capabilities.contains("prefs") else { return "" }
            return UserDefaults.standard.string(forKey: "module.\(moduleId).\(key)") ?? ""
        }
        let setPref: @convention(block) (String, String) -> Void = { key, value in
            guard capabilities.contains("prefs") else { return }
            UserDefaults.standard.set(value, forKey: "module.\(moduleId).\(key)")
        }
        let toast: @convention(block) (String) -> Void = { [weak self] message in
            guard capabilities.contains("toast") else { return }
            self?.logLines.append("toast: \(message)")
        }

        context.setObject(log, forKeyedSubscript: "controlLog" as NSString)
        context.setObject(setHomepage, forKeyedSubscript: "controlSetHomepage" as NSString)
        context.setObject(getPref, forKeyedSubscript: "controlGetPref" as NSString)
        context.setObject(setPref, forKeyedSubscript: "controlSetPref" as NSString)
        context.setObject(toast, forKeyedSubscript: "controlToast" as NSString)
        context.evaluateScript("""
        var control = {
          log: controlLog,
          setHomepage: controlSetHomepage,
          getPref: controlGetPref,
          setPref: controlSetPref,
          toast: controlToast
        };
        """)
        context.evaluateScript(script)
    }
}
