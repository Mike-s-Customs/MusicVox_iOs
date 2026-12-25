import UIKit

@UIApplicationMain
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let w = UIWindow(frame: UIScreen.main.bounds)
        w.backgroundColor = Theme.current.base
        w.rootViewController = UIDevice.current.userInterfaceIdiom == .pad ? IPadRootViewController() : MainTabBarController()
        w.makeKeyAndVisible()
        window = w
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) { CloudStore.shared.autoSync() }
        return true
    }

    /// Canciones que llegan por AirDrop o «Abrir con MusicVox».
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        guard url.isFileURL else { return false }
        // Lo que iOS dejó en «Inbox» es una copia para nosotros y se mueve; si es el original de otra app, solo se copia.
        let docs = LibraryStore.shared.documentsURL.standardizedFileURL.path
        let path = url.standardizedFileURL.path
        if path.hasPrefix(docs), !path.contains("/Inbox/") { return true }   // ya está en MusicVox
        let ok = MusicImporter.shared.add([url], move: path.contains("/Inbox/")) == 1
        var top = window?.rootViewController
        while let p = top?.presentedViewController { top = p }
        top?.toast(ok ? "Agregada: \(url.deletingPathExtension().lastPathComponent)" : "No se pudo guardar la canción recibida.")
        return ok
    }

    func applicationDidEnterBackground(_ application: UIApplication) { PlayStats.shared.save() }
    func applicationWillTerminate(_ application: UIApplication) { PlayStats.shared.save() }
}
