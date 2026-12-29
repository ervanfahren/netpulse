import NetpulseCore
import ServiceManagement
import SwiftUI

@main
struct NetpulseApp: App {
    @State private var store = Store()

    var body: some Scene {
        MenuBarExtra {
            DetailWindow(store: store)
        } label: {
            Image(nsImage: StatusImage.make(down: store.meter.current?.down, up: store.meter.current?.up))
        }
        .menuBarExtraStyle(.window)
    }
}

struct DetailWindow: View {
    let store: Store

    var body: some View {
        DetailView(meter: store.meter, network: store.network, quit: { NSApplication.shared.terminate(nil) }) {
            Toggle("Open at Login", isOn: Binding(
                get: { SMAppService.mainApp.status == .enabled },
                set: { try? $0 ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister() }))
        }
    }
}
