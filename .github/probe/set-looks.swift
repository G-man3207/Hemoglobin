import Cocoa
let what = CommandLine.arguments[1], n = Int(CommandLine.arguments[2])!
func tell(_ name: String) { DistributedNotificationCenter.default().postNotificationName(NSNotification.Name(name), object: nil, userInfo: nil, deliverImmediately: true) }
if what == "accent" {
    let all = "NSGlobalDomain" as CFString
    _ = all
    CFPreferencesSetValue("AppleAccentColor" as CFString, n == -2 ? nil : n as CFNumber, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    CFPreferencesSetValue("AppleHighlightColor" as CFString, n == -2 ? nil : "0.752941 0.964706 0.678431 Green" as CFString, kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    tell("AppleColorPreferencesChangedNotification"); tell("AppleAquaColorVariantChanged")
} else if let lib = dlopen("/System/Library/PrivateFrameworks/UniversalAccess.framework/UniversalAccess", RTLD_NOW), let set = dlsym(lib, "UAIncreaseContrastSetEnabled") {
    unsafeBitCast(set, to: (@convention(c) (Bool) -> Void).self)(n != 0)
}
RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.3))
print("contrast \(NSWorkspace.shared.accessibilityDisplayShouldIncreaseContrast)")
