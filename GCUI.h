//
//  GCUI.h
//  GOD CAMLOT
//
//  Standalone "GOD CAMLOT" home UI: MOD / AIM / HOLO / MENU tabs,
//  each a scrollable list of toggleable module rows under a crystal
//  header card, with a translucent dark background, snow/particle
//  effect and a capsule-style bottom tab bar — matching the reference
//  screenshots.
//
//  This file is intentionally self-contained (no dependency on the
//  rest of the WQ Files codebase) so it can be dropped into any
//  Objective-C / UIKit target and used as the app's root controller.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// One toggleable "module" row (e.g. "AIM CU - MAGIC", "ĐỊNH VỊ VENOM").
@interface GCModule : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *subtitle;      // usually "Tap to inject Module"
@property (nonatomic, copy) NSString *badge;          // "SAFE" / "RISKY" / nil
@property (nonatomic, copy) NSString *sfSymbolName;   // left icon
@property (nonatomic, copy) NSString *glyphSymbolName; // right decorative glyph (crosshair/etc)
@property (nonatomic, assign, getter=isOn) BOOL on;
@property (nonatomic, copy, nullable) void (^onToggle)(GCModule *module, BOOL on);

+ (instancetype)moduleWithTitle:(NSString *)title
                        subtitle:(NSString *)subtitle
                           badge:(nullable NSString *)badge
                     sfSymbolName:(NSString *)sfSymbolName
                   glyphSymbolName:(nullable NSString *)glyphSymbolName;
@end

/// One tab's worth of content: header card + its module rows.
@interface GCSection : NSObject
@property (nonatomic, copy) NSString *tabTitle;      // "MOD" / "AIM" / "HOLO" / "MENU"
@property (nonatomic, copy) NSString *tabSFSymbol;    // bottom bar icon
@property (nonatomic, copy) NSString *headerTitle;    // "MOD DATA" / "AIM DATA" ...
@property (nonatomic, copy) NSString *profileName;    // "Free Fire VN"
@property (nonatomic, copy) NSString *profileTag;     // "ZyrexVN"
@property (nonatomic, strong) NSArray<GCModule *> *modules;

+ (instancetype)sectionWithTabTitle:(NSString *)tabTitle
                          tabSFSymbol:(NSString *)tabSFSymbol
                         headerTitle:(NSString *)headerTitle
                         profileName:(NSString *)profileName
                          profileTag:(NSString *)profileTag
                             modules:(NSArray<GCModule *> *)modules;
@end

/// The root view controller: crystal header, module list, snow particles,
/// bottom capsule tab bar. Drop this in as window.rootViewController.
@interface GCHomeViewController : UIViewController
- (instancetype)initWithSections:(NSArray<GCSection *> *)sections;
/// Convenience: builds the four GOD CAMLOT tabs (MOD/AIM/HOLO/MENU)
/// pre-populated to match the reference screenshots.
+ (instancetype)godCamlotHome;
@end

/// Builds a ready-to-use root view controller for the GOD CAMLOT UI.
UIViewController *GCMakeRootViewController(void);

NS_ASSUME_NONNULL_END
