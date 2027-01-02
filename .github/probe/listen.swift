import Cocoa
DistributedNotificationCenter.default().addObserver(forName: Notification.Name("com.apple.DownloadFileFinished"), object: nil, queue: nil) { print("the Dock hears of \($0.object ?? "nothing")"); fflush(stdout) }
RunLoop.main.run(until: Date(timeIntervalSinceNow: Double(CommandLine.arguments[1])!))
