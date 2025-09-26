//
//  SceneDelegate.swift
//  YT_Pet
//
//  Created by Magzhan Zhumaly on 24.09.2025.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        
//        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        
        
//
//        let window = UIWindow(windowScene: windowScene)
//
//        let tabItems = [ /* same TabItem array */ ]
//        let vcs: [UIViewController] = [ /* same 5 view controllers */ ]
//        let customTab = CustomTabBarController(tabItems: tabItems, viewControllers: vcs)
//
//        window.rootViewController = customTab
//        self.window = window
//        window.makeKeyAndVisible()
        
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
//        let window = UIWindow(windowScene: windowScene)
//
//        let tabItems = [
//            TabItem(title: "Home", systemImageName: "house.fill"),
//            TabItem(title: "Shorts", systemImageName: "play.square.fill"),
//            TabItem(title: "Create", systemImageName: "plus.app.fill"),
//            TabItem(title: "Subscriptions", systemImageName: "rectangle.stack.person.crop"),
//            TabItem(title: "Library", systemImageName: "folder.fill")
//        ]
//
//        let vcs: [UIViewController] = [
//            DemoViewController(text: "Home", background: .systemGray6),
//            DemoViewController(text: "Shorts", background: .systemYellow),
//            DemoViewController(text: "Create", background: .systemBlue),
//            DemoViewController(text: "Subscriptions", background: .systemGreen),
//            DemoViewController(text: "Library", background: .systemPurple)
//        ]
//
//        let customTab = CustomTabBarController(tabItems: tabItems, viewControllers: vcs)
//        window.rootViewController = customTab
//        self.window = window
//        window.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

