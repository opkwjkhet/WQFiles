//
//  GCUI.m
//  GOD CAMLOT
//
//  See GCUI.h.
//

#import "GCUI.h"

NS_ASSUME_NONNULL_BEGIN

#pragma mark - Palette

// Dark, near-black cards over a soft radial charcoal background, a thin
// hairline border, and a single mint-green accent for "SAFE" badges —
// matching the reference screenshots.
static UIColor *GCBackgroundTop(void)    { return [UIColor colorWithRed:0.08 green:0.08 blue:0.09 alpha:1.0]; }
static UIColor *GCBackgroundBottom(void) { return [UIColor colorWithRed:0.03 green:0.03 blue:0.035 alpha:1.0]; }
static UIColor *GCCardFill(void)         { return [UIColor colorWithWhite:0.07 alpha:0.92]; }
static UIColor *GCCardStroke(void)       { return [UIColor colorWithWhite:1.0 alpha:0.07]; }
static UIColor *GCRowFill(void)          { return [UIColor colorWithWhite:0.065 alpha:0.95]; }
static UIColor *GCRowStroke(void)        { return [UIColor colorWithWhite:1.0 alpha:0.06]; }
static UIColor *GCTitleWhite(void)       { return [UIColor colorWithWhite:0.97 alpha:1.0]; }
static UIColor *GCSubGray(void)          { return [UIColor colorWithWhite:0.55 alpha:1.0]; }
static UIColor *GCAccentMint(void)       { return [UIColor colorWithRed:0.29 green:0.87 blue:0.65 alpha:1.0]; }
static UIColor *GCIconTileFill(void)     { return [UIColor colorWithWhite:0.12 alpha:1.0]; }
static UIColor *GCCapsuleWhite(void)     { return UIColor.whiteColor; }

#pragma mark - GCModule

@implementation GCModule
+ (instancetype)moduleWithTitle:(NSString *)title
                        subtitle:(NSString *)subtitle
                           badge:(nullable NSString *)badge
                     sfSymbolName:(NSString *)sfSymbolName
                   glyphSymbolName:(nullable NSString *)glyphSymbolName
{
    GCModule *m = [GCModule new];
    m.title = title;
    m.subtitle = subtitle;
    m.badge = badge;
    m.sfSymbolName = sfSymbolName;
    m.glyphSymbolName = glyphSymbolName;
    m.on = NO;
    return m;
}
@end

#pragma mark - GCSection

@implementation GCSection
+ (instancetype)sectionWithTabTitle:(NSString *)tabTitle
                          tabSFSymbol:(NSString *)tabSFSymbol
                         headerTitle:(NSString *)headerTitle
                         profileName:(NSString *)profileName
                          profileTag:(NSString *)profileTag
                             modules:(NSArray<GCModule *> *)modules
{
    GCSection *s = [GCSection new];
    s.tabTitle = tabTitle;
    s.tabSFSymbol = tabSFSymbol;
    s.headerTitle = headerTitle;
    s.profileName = profileName;
    s.profileTag = profileTag;
    s.modules = modules;
    return s;
}
@end

#pragma mark - Snow / particle background

@interface GCSnowView : UIView
@end

@implementation GCSnowView {
    CAEmitterLayer *_emitter;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = UIColor.clearColor;

        _emitter = [CAEmitterLayer layer];
        _emitter.emitterShape = kCAEmitterLayerLine;
        _emitter.emitterPosition = CGPointMake(frame.size.width / 2.0, -10);
        _emitter.emitterSize = CGSizeMake(frame.size.width, 1);
        _emitter.renderMode = kCAEmitterLayerAdditive;

        UIImage *flakeA = [self glyphImage:@"snowflake" pointSize:14];
        UIImage *flakeB = [self glyphImage:@"plus" pointSize:8];
        UIImage *flakeC = [self glyphImage:@"sparkle" pointSize:10];

        CAEmitterCell *cellA = [self cellWithImage:flakeA birthRate:0.5 scale:0.9];
        CAEmitterCell *cellB = [self cellWithImage:flakeB birthRate:1.2 scale:0.5];
        CAEmitterCell *cellC = [self cellWithImage:flakeC birthRate:0.4 scale:0.7];

        _emitter.emitterCells = @[cellA, cellB, cellC];
        [self.layer addSublayer:_emitter];
    }
    return self;
}

- (UIImage *)glyphImage:(NSString *)symbolName pointSize:(CGFloat)pointSize
{
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:pointSize weight:UIImageSymbolWeightRegular];
    UIImage *img = [UIImage systemImageNamed:symbolName withConfiguration:cfg];
    img = [img imageWithTintColor:[UIColor colorWithWhite:1.0 alpha:0.55] renderingMode:UIImageRenderingModeAlwaysOriginal];
    return img ?: [UIImage new];
}

- (CAEmitterCell *)cellWithImage:(UIImage *)image birthRate:(float)birthRate scale:(CGFloat)scale
{
    CAEmitterCell *cell = [CAEmitterCell emitterCell];
    cell.contents = (id)image.CGImage;
    cell.birthRate = birthRate;
    cell.lifetime = 14.0;
    cell.lifetimeRange = 4.0;
    cell.velocity = 18;
    cell.velocityRange = 10;
    cell.yAcceleration = 10;
    cell.xAcceleration = 2;
    cell.emissionLongitude = M_PI;
    cell.emissionRange = M_PI / 10.0;
    cell.scale = scale;
    cell.scaleRange = scale * 0.4;
    cell.spin = 0.5;
    cell.spinRange = 1.0;
    cell.alphaSpeed = -0.03;
    return cell;
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    _emitter.frame = self.bounds;
    _emitter.emitterPosition = CGPointMake(self.bounds.size.width / 2.0, -10);
    _emitter.emitterSize = CGSizeMake(self.bounds.size.width, 1);
}
@end

#pragma mark - Crystal header glyph (drawn, no asset needed)

@interface GCCrystalView : UIView
@end

@implementation GCCrystalView
- (void)drawRect:(CGRect)rect
{
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat w = rect.size.width, h = rect.size.height;

    void (^facet)(CGPoint, CGPoint, CGPoint, CGPoint, CGFloat) = ^(CGPoint a, CGPoint b, CGPoint c, CGPoint d, CGFloat brightness) {
        CGContextMoveToPoint(ctx, a.x, a.y);
        CGContextAddLineToPoint(ctx, b.x, b.y);
        CGContextAddLineToPoint(ctx, c.x, c.y);
        CGContextAddLineToPoint(ctx, d.x, d.y);
        CGContextClosePath(ctx);
        [[UIColor colorWithWhite:brightness alpha:1.0] setFill];
        CGContextFillPath(ctx);
    };

    // Three overlapping crystal shards, pale gray-white, like the screenshots.
    facet(CGPointMake(w*0.50, h*0.02), CGPointMake(w*0.38, h*0.55), CGPointMake(w*0.50, h*0.98), CGPointMake(w*0.62, h*0.55), 0.93);
    facet(CGPointMake(w*0.20, h*0.30), CGPointMake(w*0.10, h*0.70), CGPointMake(w*0.30, h*0.95), CGPointMake(w*0.38, h*0.55), 0.80);
    facet(CGPointMake(w*0.80, h*0.30), CGPointMake(w*0.90, h*0.70), CGPointMake(w*0.70, h*0.95), CGPointMake(w*0.62, h*0.55), 0.70);

    // Sparkle accents.
    [[UIColor colorWithWhite:1.0 alpha:0.9] setFill];
    CGContextFillEllipseInRect(ctx, CGRectMake(w*0.72, h*0.08, w*0.07, w*0.07));
    CGContextFillEllipseInRect(ctx, CGRectMake(w*0.86, h*0.22, w*0.04, w*0.04));
}
@end

#pragma mark - Header card

@interface GCHeaderCardView : UIView
- (instancetype)initWithSection:(GCSection *)section;
@end

@interface GCCornerBracketView : UIView
@property (nonatomic, assign) NSInteger corner; // 0=TL 1=TR 2=BL 3=BR
@end

@implementation GCCornerBracketView {
    CAShapeLayer *_shape;
}
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        _shape = [CAShapeLayer layer];
        _shape.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.25].CGColor;
        _shape.fillColor = UIColor.clearColor.CGColor;
        _shape.lineWidth = 1.5;
        [self.layer addSublayer:_shape];
        self.backgroundColor = UIColor.clearColor;
    }
    return self;
}
- (void)layoutSubviews
{
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width, h = self.bounds.size.height;
    UIBezierPath *path = [UIBezierPath bezierPath];
    switch (_corner) {
        case 0: [path moveToPoint:CGPointMake(0, h)]; [path addLineToPoint:CGPointMake(0, 0)]; [path addLineToPoint:CGPointMake(w, 0)]; break;
        case 1: [path moveToPoint:CGPointMake(0, 0)]; [path addLineToPoint:CGPointMake(w, 0)]; [path addLineToPoint:CGPointMake(w, h)]; break;
        case 2: [path moveToPoint:CGPointMake(0, 0)]; [path addLineToPoint:CGPointMake(0, h)]; [path addLineToPoint:CGPointMake(w, h)]; break;
        case 3: [path moveToPoint:CGPointMake(w, 0)]; [path addLineToPoint:CGPointMake(w, h)]; [path addLineToPoint:CGPointMake(0, h)]; break;
    }
    _shape.frame = self.bounds;
    _shape.path = path.CGPath;
}
@end

@implementation GCHeaderCardView
- (instancetype)initWithSection:(GCSection *)section
{
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = GCCardFill();
        self.layer.cornerRadius = 20;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
        self.layer.borderColor = GCCardStroke().CGColor;

        // Corner bracket accents (the small ⌐ marks in the screenshots).
        CGFloat bracketInset = 10;
        for (NSInteger i = 0; i < 4; i++) {
            UIView *bracket = [self bracketForCorner:i];
            [self addSubview:bracket];
            switch (i) {
                case 0: // top-left
                    [NSLayoutConstraint activateConstraints:@[
                        [bracket.topAnchor constraintEqualToAnchor:self.topAnchor constant:bracketInset],
                        [bracket.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:bracketInset],
                    ]];
                    break;
                case 1: // top-right
                    [NSLayoutConstraint activateConstraints:@[
                        [bracket.topAnchor constraintEqualToAnchor:self.topAnchor constant:bracketInset],
                        [bracket.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-bracketInset],
                    ]];
                    break;
                case 2: // bottom-left
                    [NSLayoutConstraint activateConstraints:@[
                        [bracket.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-bracketInset],
                        [bracket.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:bracketInset],
                    ]];
                    break;
                case 3: // bottom-right
                    [NSLayoutConstraint activateConstraints:@[
                        [bracket.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-bracketInset],
                        [bracket.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-bracketInset],
                    ]];
                    break;
            }
        }

        UILabel *title = [UILabel new];
        title.text = section.headerTitle;
        title.font = [UIFont systemFontOfSize:24 weight:UIFontWeightHeavy];
        title.textColor = GCTitleWhite();
        title.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:title];

        UILabel *sub = [UILabel new];
        sub.text = [NSString stringWithFormat:@"Active Profile: %@", section.profileName];
        sub.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
        sub.textColor = GCSubGray();
        sub.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:sub];

        // "• ZyrexVN"-style pill.
        UIView *tagPill = [UIView new];
        tagPill.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.95];
        tagPill.layer.cornerRadius = 13;
        tagPill.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:tagPill];

        UILabel *dot = [UILabel new];
        dot.text = @"\u25CF";
        dot.font = [UIFont systemFontOfSize:8];
        dot.textColor = UIColor.blackColor;
        dot.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *tagLabel = [UILabel new];
        tagLabel.text = section.profileTag;
        tagLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
        tagLabel.textColor = UIColor.blackColor;
        tagLabel.translatesAutoresizingMaskIntoConstraints = NO;

        [tagPill addSubview:dot];
        [tagPill addSubview:tagLabel];

        // "0/16 ACTIVE" counter pill.
        NSInteger total = section.modules.count;
        NSInteger activeCount = 0;
        for (GCModule *m in section.modules) if (m.isOn) activeCount++;
        UIView *countPill = [UIView new];
        countPill.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.10];
        countPill.layer.cornerRadius = 13;
        countPill.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:countPill];

        UILabel *countLabel = [UILabel new];
        countLabel.text = [NSString stringWithFormat:@"%ld/%ld ACTIVE", (long)activeCount, (long)MAX(total, 16)];
        countLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
        countLabel.textColor = [UIColor colorWithWhite:0.85 alpha:1.0];
        countLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [countPill addSubview:countLabel];

        GCCrystalView *crystal = [GCCrystalView new];
        crystal.backgroundColor = UIColor.clearColor;
        crystal.opaque = NO;
        crystal.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:crystal];

        [NSLayoutConstraint activateConstraints:@[
            [title.topAnchor constraintEqualToAnchor:self.topAnchor constant:20],
            [title.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],

            [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:6],
            [sub.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],

            [tagPill.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:14],
            [tagPill.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:20],
            [tagPill.heightAnchor constraintEqualToConstant:26],

            [dot.centerYAnchor constraintEqualToAnchor:tagPill.centerYAnchor],
            [dot.leadingAnchor constraintEqualToAnchor:tagPill.leadingAnchor constant:12],
            [tagLabel.centerYAnchor constraintEqualToAnchor:tagPill.centerYAnchor],
            [tagLabel.leadingAnchor constraintEqualToAnchor:dot.trailingAnchor constant:6],
            [tagLabel.trailingAnchor constraintEqualToAnchor:tagPill.trailingAnchor constant:-12],

            [countPill.centerYAnchor constraintEqualToAnchor:tagPill.centerYAnchor],
            [countPill.leadingAnchor constraintEqualToAnchor:tagPill.trailingAnchor constant:8],
            [countPill.heightAnchor constraintEqualToConstant:26],
            [countLabel.centerYAnchor constraintEqualToAnchor:countPill.centerYAnchor],
            [countLabel.leadingAnchor constraintEqualToAnchor:countPill.leadingAnchor constant:12],
            [countLabel.trailingAnchor constraintEqualToAnchor:countPill.trailingAnchor constant:-12],

            [self.bottomAnchor constraintEqualToAnchor:tagPill.bottomAnchor constant:20],

            [crystal.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [crystal.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [crystal.widthAnchor constraintEqualToConstant:90],
            [crystal.heightAnchor constraintEqualToConstant:90],
        ]];
    }
    return self;
}

- (UIView *)bracketForCorner:(NSInteger)corner
{
    // corner: 0 = top-left, 1 = top-right, 2 = bottom-left, 3 = bottom-right
    CGFloat len = 14;
    GCCornerBracketView *v = [[GCCornerBracketView alloc] initWithFrame:CGRectZero];
    v.corner = corner;
    v.translatesAutoresizingMaskIntoConstraints = NO;
    [v.widthAnchor constraintEqualToConstant:len].active = YES;
    [v.heightAnchor constraintEqualToConstant:len].active = YES;
    return v;
}
@end

#pragma mark - Module row (icon, title/subtitle+badge, glyph, switch)

@interface GCModuleRowView : UIView
@property (nonatomic, strong, readonly) GCModule *module;
- (instancetype)initWithModule:(GCModule *)module;
@end

@implementation GCModuleRowView {
    UISwitch *_toggle;
}
- (instancetype)initWithModule:(GCModule *)module
{
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _module = module;
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = GCRowFill();
        self.layer.cornerRadius = 18;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
        self.layer.borderColor = GCRowStroke().CGColor;

        // Left icon tile.
        UIView *iconTile = [UIView new];
        iconTile.backgroundColor = GCIconTileFill();
        iconTile.layer.cornerRadius = 14;
        iconTile.layer.cornerCurve = kCACornerCurveContinuous;
        iconTile.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:iconTile];

        UIImageSymbolConfiguration *iconCfg = [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightMedium];
        UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:module.sfSymbolName withConfiguration:iconCfg]];
        iconView.tintColor = GCTitleWhite();
        iconView.contentMode = UIViewContentModeScaleAspectFit;
        iconView.translatesAutoresizingMaskIntoConstraints = NO;
        [iconTile addSubview:iconView];

        // Title.
        UILabel *titleLabel = [UILabel new];
        titleLabel.text = module.title;
        titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
        titleLabel.textColor = GCTitleWhite();
        titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:titleLabel];

        // Subtitle + badge on one row: "Tap to inject Module [SAFE]".
        UILabel *subLabel = [UILabel new];
        subLabel.text = module.subtitle;
        subLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
        subLabel.textColor = GCSubGray();
        subLabel.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:subLabel];

        UIView *badgeView = nil;
        if (module.badge.length) {
            badgeView = [UIView new];
            badgeView.backgroundColor = [GCAccentMint() colorWithAlphaComponent:0.16];
            badgeView.layer.cornerRadius = 8;
            badgeView.translatesAutoresizingMaskIntoConstraints = NO;
            UILabel *badgeLabel = [UILabel new];
            badgeLabel.text = module.badge;
            badgeLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightHeavy];
            badgeLabel.textColor = GCAccentMint();
            badgeLabel.translatesAutoresizingMaskIntoConstraints = NO;
            [badgeView addSubview:badgeLabel];
            [self addSubview:badgeView];
            [NSLayoutConstraint activateConstraints:@[
                [badgeLabel.topAnchor constraintEqualToAnchor:badgeView.topAnchor constant:2],
                [badgeLabel.bottomAnchor constraintEqualToAnchor:badgeView.bottomAnchor constant:-2],
                [badgeLabel.leadingAnchor constraintEqualToAnchor:badgeView.leadingAnchor constant:6],
                [badgeLabel.trailingAnchor constraintEqualToAnchor:badgeView.trailingAnchor constant:-6],
                [badgeView.centerYAnchor constraintEqualToAnchor:subLabel.centerYAnchor],
                [badgeView.leadingAnchor constraintEqualToAnchor:subLabel.trailingAnchor constant:6],
            ]];
        }

        // Decorative right-side glyph (crosshair-style target rings), optional.
        UIView *glyphHost = nil;
        if (module.glyphSymbolName.length) {
            glyphHost = [UIView new];
            glyphHost.translatesAutoresizingMaskIntoConstraints = NO;
            UIImageSymbolConfiguration *glyphCfg = [UIImageSymbolConfiguration configurationWithPointSize:26 weight:UIImageSymbolWeightThin];
            UIImageView *glyphView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:module.glyphSymbolName withConfiguration:glyphCfg]];
            glyphView.tintColor = [UIColor colorWithWhite:1.0 alpha:0.35];
            glyphView.contentMode = UIViewContentModeScaleAspectFit;
            glyphView.translatesAutoresizingMaskIntoConstraints = NO;
            [glyphHost addSubview:glyphView];
            [self addSubview:glyphHost];
            [NSLayoutConstraint activateConstraints:@[
                [glyphView.centerXAnchor constraintEqualToAnchor:glyphHost.centerXAnchor],
                [glyphView.centerYAnchor constraintEqualToAnchor:glyphHost.centerYAnchor],
                [glyphView.widthAnchor constraintEqualToConstant:26],
                [glyphView.heightAnchor constraintEqualToConstant:26],
                [glyphHost.widthAnchor constraintEqualToConstant:40],
            ]];
        }

        // Switch.
        _toggle = [UISwitch new];
        _toggle.on = module.isOn;
        _toggle.onTintColor = GCCapsuleWhite();
        _toggle.translatesAutoresizingMaskIntoConstraints = NO;
        [_toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
        [self addSubview:_toggle];

        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintEqualToConstant:74],

            [iconTile.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [iconTile.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [iconTile.widthAnchor constraintEqualToConstant:44],
            [iconTile.heightAnchor constraintEqualToConstant:44],

            [iconView.centerXAnchor constraintEqualToAnchor:iconTile.centerXAnchor],
            [iconView.centerYAnchor constraintEqualToAnchor:iconTile.centerYAnchor],

            [titleLabel.leadingAnchor constraintEqualToAnchor:iconTile.trailingAnchor constant:14],
            [titleLabel.topAnchor constraintEqualToAnchor:self.topAnchor constant:15],

            [subLabel.leadingAnchor constraintEqualToAnchor:iconTile.trailingAnchor constant:14],
            [subLabel.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:4],

            [_toggle.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [_toggle.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        ]];

        if (glyphHost) {
            [NSLayoutConstraint activateConstraints:@[
                [glyphHost.trailingAnchor constraintEqualToAnchor:_toggle.leadingAnchor constant:-10],
                [glyphHost.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
                [titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:glyphHost.leadingAnchor constant:-8],
            ]];
        } else {
            [titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:_toggle.leadingAnchor constant:-12].active = YES;
        }
    }
    return self;
}

- (void)switchChanged:(UISwitch *)sender
{
    _module.on = sender.on;
    if (_module.onToggle) _module.onToggle(_module, sender.on);
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [gen impactOccurred];
}
@end

#pragma mark - Capsule bottom tab bar

@protocol GCTabBarDelegate <NSObject>
- (void)gcTabBarDidSelectIndex:(NSInteger)index;
@end

@interface GCTabBarView : UIView
@property (nonatomic, weak) id<GCTabBarDelegate> delegate;
- (instancetype)initWithSections:(NSArray<GCSection *> *)sections;
- (void)selectIndex:(NSInteger)index;
@end

@implementation GCTabBarView {
    NSArray<GCSection *> *_sections;
    NSMutableArray<UIButton *> *_buttons;
    UIView *_pill;
    NSLayoutConstraint *_pillCenterX;
    NSInteger _selected;
}
- (instancetype)initWithSections:(NSArray<GCSection *> *)sections
{
    self = [super initWithFrame:CGRectZero];
    if (self) {
        _sections = sections;
        _selected = 0;
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = [UIColor colorWithWhite:0.07 alpha:0.96];
        self.layer.cornerRadius = 30;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
        self.layer.borderColor = GCCardStroke().CGColor;

        _pill = [UIView new];
        _pill.backgroundColor = GCCapsuleWhite();
        _pill.layer.cornerRadius = 24;
        _pill.layer.cornerCurve = kCACornerCurveContinuous;
        _pill.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_pill];

        _buttons = [NSMutableArray new];
        UIStackView *stack = [UIStackView new];
        stack.axis = UILayoutConstraintAxisHorizontal;
        stack.distribution = UIStackViewDistributionFillEqually;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:stack];

        for (NSInteger i = 0; i < (NSInteger)sections.count; i++) {
            GCSection *section = sections[i];
            UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
            btn.tag = i;
            [btn addTarget:self action:@selector(tabTapped:) forControlEvents:UIControlEventTouchUpInside];

            UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightMedium];
            UIImage *icon = [UIImage systemImageNamed:section.tabSFSymbol withConfiguration:cfg];
            [btn setImage:icon forState:UIControlStateNormal];
            [btn setTitle:section.tabTitle forState:UIControlStateNormal];
            btn.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
            [btn setTitleColor:GCSubGray() forState:UIControlStateNormal];
            btn.tintColor = GCSubGray();

            if (@available(iOS 15.0, *)) {
                UIButtonConfiguration *conf = [UIButtonConfiguration plainButtonConfiguration];
                conf.image = icon;
                conf.title = section.tabTitle;
                conf.imagePlacement = NSDirectionalRectEdgeTop;
                conf.imagePadding = 4;
                conf.contentInsets = NSDirectionalEdgeInsetsMake(8, 4, 8, 4);
                btn.configuration = conf;
            }

            [stack addArrangedSubview:btn];
            [_buttons addObject:btn];
        }

        [NSLayoutConstraint activateConstraints:@[
            [stack.topAnchor constraintEqualToAnchor:self.topAnchor],
            [stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:6],
            [stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-6],
            [_pill.topAnchor constraintEqualToAnchor:self.topAnchor constant:6],
            [_pill.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-6],
        ]];

        dispatch_async(dispatch_get_main_queue(), ^{
            [self selectIndex:0];
        });
    }
    return self;
}

- (void)tabTapped:(UIButton *)sender
{
    [self selectIndex:sender.tag];
    UISelectionFeedbackGenerator *gen = [UISelectionFeedbackGenerator new];
    [gen selectionChanged];
    [self.delegate gcTabBarDidSelectIndex:sender.tag];
}

- (void)selectIndex:(NSInteger)index
{
    _selected = index;
    for (NSInteger i = 0; i < (NSInteger)_buttons.count; i++) {
        UIButton *btn = _buttons[i];
        [btn setTitleColor:(i == index ? UIColor.blackColor : GCSubGray()) forState:UIControlStateNormal];
        btn.tintColor = (i == index ? UIColor.blackColor : GCSubGray());
        if (@available(iOS 15.0, *)) {
            UIButtonConfiguration *conf = btn.configuration;
            conf.baseForegroundColor = (i == index ? UIColor.blackColor : GCSubGray());
            btn.configuration = conf;
        }
    }
    if (index >= 0 && index < (NSInteger)_buttons.count) {
        UIButton *selectedButton = _buttons[index];
        [UIView animateWithDuration:0.28 delay:0 usingSpringWithDamping:0.82 initialSpringVelocity:0.6 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            [self layoutIfNeeded];
            self->_pill.frame = selectedButton.frame;
        } completion:nil];
    }
}

- (void)layoutSubviews
{
    [super layoutSubviews];
    if (_selected >= 0 && _selected < (NSInteger)_buttons.count) {
        _pill.frame = _buttons[_selected].frame;
    }
}
@end

#pragma mark - GCHomeViewController

@interface GCHomeViewController () <GCTabBarDelegate>
@end

@implementation GCHomeViewController {
    NSArray<GCSection *> *_sections;
    NSInteger _currentIndex;
    UIScrollView *_scrollView;
    UIStackView *_contentStack;
    GCTabBarView *_tabBar;
    UILabel *_clockLabel;
    NSTimer *_clockTimer;
}

- (instancetype)initWithSections:(NSArray<GCSection *> *)sections
{
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _sections = sections;
        _currentIndex = 0;
        self.modalPresentationStyle = UIModalPresentationFullScreen;
    }
    return self;
}

#pragma mark Reference-matching module data

+ (instancetype)godCamlotHome
{
    // ── HOLO tab ──
    GCModule *holo1 = [GCModule moduleWithTitle:@"ĐỊNH VỊ ĐEN VIỀN VÀNG" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"dot.radiowaves.left.and.right" glyphSymbolName:@"scope"];
    GCModule *holo2 = [GCModule moduleWithTitle:@"ĐỊNH VỊ VENOM" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"dot.radiowaves.left.and.right" glyphSymbolName:@"scope"];
    GCModule *holo3 = [GCModule moduleWithTitle:@"ĐỊNH VỊ 7 MÀU" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"waveform.path.ecg" glyphSymbolName:@"scope"];
    GCSection *holo = [GCSection sectionWithTabTitle:@"HOLO" tabSFSymbol:@"viewfinder" headerTitle:@"HOLO DATA" profileName:@"Free Fire VN" profileTag:@"ZyrexVN" modules:@[holo1, holo2, holo3]];

    // ── AIM tab ──
    GCModule *aim1 = [GCModule moduleWithTitle:@"AIM CU - MAGIC" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"sparkles" glyphSymbolName:@"scope"];
    GCModule *aim2 = [GCModule moduleWithTitle:@"CÂN CHECK VIP" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"viewfinder" glyphSymbolName:@"viewfinder"];
    GCModule *aim3 = [GCModule moduleWithTitle:@"AIM CU VIP" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"scope" glyphSymbolName:@"figure.walk"];
    GCModule *aim4 = [GCModule moduleWithTitle:@"MAGIC ANTENA" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"sparkles" glyphSymbolName:@"person.crop.circle"];
    GCModule *aim5 = [GCModule moduleWithTitle:@"AIM MAGIC" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"sparkles" glyphSymbolName:@"scope"];
    GCModule *aim6 = [GCModule moduleWithTitle:@"AIMLOCK VIP" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"circle.circle" glyphSymbolName:@"viewfinder"];
    GCModule *aim7 = [GCModule moduleWithTitle:@"AIMLOCK VIP ANTENA" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"circle.circle" glyphSymbolName:@"figure.walk"];
    GCModule *aim8 = [GCModule moduleWithTitle:@"AIM DRAG" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"target" glyphSymbolName:@"scope"];
    GCSection *aim = [GCSection sectionWithTabTitle:@"AIM" tabSFSymbol:@"scope" headerTitle:@"AIM DATA" profileName:@"Free Fire VN" profileTag:@"ZyrexVN" modules:@[aim1, aim2, aim3, aim4, aim5, aim6, aim7, aim8]];

    // ── MOD tab ──
    GCModule *mod1 = [GCModule moduleWithTitle:@"ĐỊNH VỊ SÚNG - TRANG PHỤC" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"tshirt" glyphSymbolName:@"hexagon"];
    GCModule *mod2 = [GCModule moduleWithTitle:@"ĐỊNH VỊ SÚNG VENOM" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"cube" glyphSymbolName:@"atom"];
    GCSection *mod = [GCSection sectionWithTabTitle:@"MOD" tabSFSymbol:@"cube.fill" headerTitle:@"MOD DATA" profileName:@"Free Fire VN" profileTag:@"ZyrexVN" modules:@[mod1, mod2]];

    // ── MENU tab ──
    GCModule *menu1 = [GCModule moduleWithTitle:@"CÀI ĐẶT CHUNG" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"gearshape" glyphSymbolName:nil];
    GCModule *menu2 = [GCModule moduleWithTitle:@"THÔNG TIN PHIÊN BẢN" subtitle:@"Tap to inject Module" badge:@"SAFE" sfSymbolName:@"info.circle" glyphSymbolName:nil];
    GCSection *menu = [GCSection sectionWithTabTitle:@"MENU" tabSFSymbol:@"slider.horizontal.3" headerTitle:@"MENU DATA" profileName:@"Free Fire VN" profileTag:@"ZyrexVN" modules:@[menu1, menu2]];

    return [[self alloc] initWithSections:@[mod, aim, holo, menu]];
}

#pragma mark Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.view.backgroundColor = GCBackgroundBottom();

    [self buildBackground];
    [self buildTopBar];
    [self buildScrollArea];
    [self buildTabBar];

    [self displaySectionAtIndex:0 animated:NO];
}

- (void)buildBackground
{
    CAGradientLayer *grad = [CAGradientLayer layer];
    grad.colors = @[(id)GCBackgroundTop().CGColor, (id)GCBackgroundBottom().CGColor];
    grad.locations = @[@0.0, @1.0];
    grad.frame = UIScreen.mainScreen.bounds;
    [self.view.layer insertSublayer:grad atIndex:0];

    GCSnowView *snow = [[GCSnowView alloc] initWithFrame:self.view.bounds];
    snow.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:snow];
    [NSLayoutConstraint activateConstraints:@[
        [snow.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [snow.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [snow.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [snow.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    ]];
}

- (void)buildTopBar
{
    UIButton *back = [self circleButtonWithSystemImage:@"chevron.left"];
    [back addTarget:self action:@selector(backTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:back];

    UIButton *refresh = [self circleButtonWithSystemImage:@"arrow.clockwise"];
    [refresh addTarget:self action:@selector(refreshTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:refresh];

    [NSLayoutConstraint activateConstraints:@[
        [back.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [back.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [back.widthAnchor constraintEqualToConstant:44],
        [back.heightAnchor constraintEqualToConstant:44],

        [refresh.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [refresh.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [refresh.widthAnchor constraintEqualToConstant:44],
        [refresh.heightAnchor constraintEqualToConstant:44],
    ]];
}

- (UIButton *)circleButtonWithSystemImage:(NSString *)name
{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    UIImageSymbolConfiguration *cfg = [UIImageSymbolConfiguration configurationWithPointSize:16 weight:UIImageSymbolWeightSemibold];
    [btn setImage:[UIImage systemImageNamed:name withConfiguration:cfg] forState:UIControlStateNormal];
    btn.tintColor = GCTitleWhite();
    btn.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    btn.layer.cornerRadius = 22;
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    return btn;
}

- (void)backTapped
{
    if (self.presentingViewController) [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)refreshTapped
{
    UIImpactFeedbackGenerator *gen = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [gen impactOccurred];
    [self displaySectionAtIndex:_currentIndex animated:YES];
}

- (void)buildScrollArea
{
    _scrollView = [UIScrollView new];
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    _scrollView.showsVerticalScrollIndicator = NO;
    [self.view addSubview:_scrollView];

    _contentStack = [UIStackView new];
    _contentStack.axis = UILayoutConstraintAxisVertical;
    _contentStack.spacing = 14;
    _contentStack.translatesAutoresizingMaskIntoConstraints = NO;
    [_scrollView addSubview:_contentStack];

    [NSLayoutConstraint activateConstraints:@[
        [_scrollView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:66],
        [_scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_contentStack.topAnchor constraintEqualToAnchor:_scrollView.topAnchor constant:4],
        [_contentStack.leadingAnchor constraintEqualToAnchor:_scrollView.leadingAnchor constant:20],
        [_contentStack.trailingAnchor constraintEqualToAnchor:_scrollView.trailingAnchor constant:-20],
        [_contentStack.bottomAnchor constraintEqualToAnchor:_scrollView.bottomAnchor constant:-120],
        [_contentStack.widthAnchor constraintEqualToAnchor:_scrollView.widthAnchor constant:-40],
    ]];
}

- (void)buildTabBar
{
    _tabBar = [[GCTabBarView alloc] initWithSections:_sections];
    _tabBar.delegate = self;
    [self.view addSubview:_tabBar];

    [NSLayoutConstraint activateConstraints:@[
        [_tabBar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:20],
        [_tabBar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-20],
        [_tabBar.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],
        [_tabBar.heightAnchor constraintEqualToConstant:64],
    ]];
}

#pragma mark Content population

- (void)gcTabBarDidSelectIndex:(NSInteger)index
{
    [self displaySectionAtIndex:index animated:YES];
}

- (void)displaySectionAtIndex:(NSInteger)index animated:(BOOL)animated
{
    _currentIndex = index;
    GCSection *section = _sections[index];

    for (UIView *v in _contentStack.arrangedSubviews) {
        [_contentStack removeArrangedSubview:v];
        [v removeFromSuperview];
    }

    GCHeaderCardView *header = [[GCHeaderCardView alloc] initWithSection:section];
    [_contentStack addArrangedSubview:header];

    for (GCModule *module in section.modules) {
        GCModuleRowView *row = [[GCModuleRowView alloc] initWithModule:module];
        [_contentStack addArrangedSubview:row];
    }

    if (animated) {
        _contentStack.alpha = 0;
        _contentStack.transform = CGAffineTransformMakeTranslation(0, 8);
        [UIView animateWithDuration:0.22 animations:^{
            self->_contentStack.alpha = 1;
            self->_contentStack.transform = CGAffineTransformIdentity;
        }];
    }

    _scrollView.contentOffset = CGPointZero;
}

- (UIStatusBarStyle)preferredStatusBarStyle { return UIStatusBarStyleLightContent; }

@end

#pragma mark - Root controller factory

UIViewController *GCMakeRootViewController(void)
{
    return [GCHomeViewController godCamlotHome];
}

NS_ASSUME_NONNULL_END
