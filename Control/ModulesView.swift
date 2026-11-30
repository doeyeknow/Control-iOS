import SwiftUI

struct ScriptModule: Codable, Identifiable {
    var id: String
    var name: String
    var version: String
    var capabilities: [String]
    var script: String
}

struct ModulesView: View {
    @State private var modules: [ScriptModule] = []
    @State private var script = """
    control.log("hello from an unsigned module");
    control.setPref("greeting", "hi");
    control.toast("module ran");
    """
    @State private var output: [String] = []
    @State private var errorText: String?

    private let sample = ScriptModule(
        id: "home-greeting",
        name: "Home greeting",
        version: "1.0",
        capabilities: ["log", "prefs", "toast"],
        script: """
        control.setPref("greeting", "Welcome back");
        control.log("greeting set to: " + control.getPref("greeting"));
        control.toast("Home greeting on");
        """
    )

    var body: some View {
        NavigationStack {
            List {
                Section("Installed modules") {
                    ForEach(modules) { module in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(module.name).font(.headline)
                                Spacer()
                                Button("Run") { run(module) }
                            }
                            Text("v\(module.version) · \(module.capabilities.joined(separator: ", "))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Try a script") {
                    TextEditor(text: $script)
                        .font(.footnote.monospaced())
                        .frame(minHeight: 120)
                    Button("Run script") {
                        ModuleRuntime.shared.run(script: script)
                        output = ModuleRuntime.shared.logLines
                        errorText = ModuleRuntime.shared.lastError
                    }
                }
                if let errorText {
                    Section("Error") {
                        Text(errorText).font(.footnote).foregroundStyle(.red)
                    }
                }
                if !output.isEmpty {
                    Section("Output") {
                        ForEach(output, id: \.self) { Text($0).font(.footnote.monospaced()) }
                    }
                }
                Section {
                    Text("Modules are unsigned scripts interpreted inside Control. Capabilities gate every API call; there is no network, file, keychain, or relay access.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Modules")
            .onAppear { load() }
        }
    }

    private func run(_ module: ScriptModule) {
        ModuleRuntime.shared.run(script: module.script, moduleId: module.id,
                                 capabilities: Set(module.capabilities))
        output = ModuleRuntime.shared.logLines
        errorText = ModuleRuntime.shared.lastError
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: "scriptModules"),
           let decoded = try? JSONDecoder().decode([ScriptModule].self, from: data),
           !decoded.isEmpty {
            modules = decoded
        } else {
            modules = [sample]
            if let data = try? JSONEncoder().encode(modules) {
                UserDefaults.standard.set(data, forKey: "scriptModules")
            }
        }
    }
}
