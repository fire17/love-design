import AppKit

final class AppHost:NSObject,NSApplicationDelegate {
    private var mainWindow:NSWindow?
    func applicationDidFinishLaunching(_ note:Notification) {
        let frame=NSRect(x:0,y:0,width:860,height:600)
        let w=NSWindow(contentRect:frame,styleMask:[.titled,.closable,.miniaturizable],backing:.buffered,defer:false)
        w.title="Nocturne"
        w.appearance=NSAppearance(named:.darkAqua)
        w.isReleasedWhenClosed=false
        let v=TrialView(frame:frame)
        w.contentView=v
        w.makeFirstResponder(v)
        w.center()
        self.mainWindow=w
        w.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool {true}
}
let app=NSApplication.shared
let host=AppHost()
app.delegate=host
app.setActivationPolicy(.regular)
let main=NSMenu(), appItem=NSMenuItem()
main.addItem(appItem)
let menu=NSMenu()
appItem.submenu=menu
menu.addItem(withTitle:"Hide Nocturne",action:#selector(NSApplication.hide(_:)),keyEquivalent:"h")
menu.addItem(withTitle:"Close Window",action:#selector(NSWindow.performClose(_:)),keyEquivalent:"w")
menu.addItem(.separator())
menu.addItem(withTitle:"Quit Nocturne",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
app.mainMenu=main
app.run()
