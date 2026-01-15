//
//  NotesiesWindowController.m
//  Notesies - A Professional Rich Text Editor
//

#import "NotesiesWindowController.h"
#import "NotesiesDocument.h"
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

// Toolbar Item Identifiers
static NSToolbarItemIdentifier const kToolbarItemFont = @"ToolbarItemFont";
static NSToolbarItemIdentifier const kToolbarItemBold = @"ToolbarItemBold";
static NSToolbarItemIdentifier const kToolbarItemItalic = @"ToolbarItemItalic";
static NSToolbarItemIdentifier const kToolbarItemUnderline =
    @"ToolbarItemUnderline";
static NSToolbarItemIdentifier const kToolbarItemStrikethrough =
    @"ToolbarItemStrikethrough";
static NSToolbarItemIdentifier const kToolbarItemFontSize =
    @"ToolbarItemFontSize";
static NSToolbarItemIdentifier const kToolbarItemTextColor =
    @"ToolbarItemTextColor";
static NSToolbarItemIdentifier const kToolbarItemHighlight =
    @"ToolbarItemHighlight";
static NSToolbarItemIdentifier const kToolbarItemAlignLeft =
    @"ToolbarItemAlignLeft";
static NSToolbarItemIdentifier const kToolbarItemAlignCenter =
    @"ToolbarItemAlignCenter";
static NSToolbarItemIdentifier const kToolbarItemAlignRight =
    @"ToolbarItemAlignRight";
static NSToolbarItemIdentifier const kToolbarItemAlignJustify =
    @"ToolbarItemAlignJustify";
static NSToolbarItemIdentifier const kToolbarItemBullets =
    @"ToolbarItemBullets";
static NSToolbarItemIdentifier const kToolbarItemNumbering =
    @"ToolbarItemNumbering";
static NSToolbarItemIdentifier const kToolbarItemIndent = @"ToolbarItemIndent";
static NSToolbarItemIdentifier const kToolbarItemOutdent =
    @"ToolbarItemOutdent";
static NSToolbarItemIdentifier const kToolbarItemInsertImage =
    @"ToolbarItemInsertImage";
static NSToolbarItemIdentifier const kToolbarItemInsertLink =
    @"ToolbarItemInsertLink";
static NSToolbarItemIdentifier const kToolbarItemSearch = @"ToolbarItemSearch";

@interface NotesiesWindowController () <NSToolbarDelegate, NSTextViewDelegate>
@property(strong) NSSplitView *splitView;
@property(strong) NSVisualEffectView *sidebarView;
@property(strong) NSScrollView *editorScrollView;
@property(strong) NSTextView *textView;
@property(strong) NSSearchField *searchField;
@property(strong) NSPopUpButton *fontSizePopup;
@end

@implementation NotesiesWindowController

#pragma mark - Initialization

- (instancetype)init {
  NSLog(@"Notesies: NotesiesWindowController init");
  NSWindow *window = [self createMainWindow];
  self = [super initWithWindow:window];
  if (self) {
    [self setupToolbar];
    [self setupContentView];
    NSLog(@"Notesies: Explicitly making window key and order front");
    [self.window makeKeyAndOrderFront:nil];
  }
  return self;
}

- (instancetype)initWithWindowNibName:(NSNibName)windowNibName {
  // Ignore nib, create programmatically
  return [self init];
}

- (NSWindow *)createMainWindow {
  NSWindow *window = [[NSWindow alloc]
      initWithContentRect:NSMakeRect(100, 100, 1100, 750)
                styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                           NSWindowStyleMaskResizable |
                           NSWindowStyleMaskMiniaturizable)
                  backing:NSBackingStoreBuffered
                    defer:NO];

  NSLog(@"Notesies: Created window with frame: %@",
        NSStringFromRect(window.frame));
  [window setTitle:@"Notesies"];
  [window setMinSize:NSMakeSize(600, 400)];
  [window center];
  [window setTitleVisibility:NSWindowTitleVisible];
  [window setToolbarStyle:NSWindowToolbarStyleUnified];

  return window;
}

#pragma mark - Toolbar Setup

- (void)setupToolbar {
  NSToolbar *toolbar =
      [[NSToolbar alloc] initWithIdentifier:@"NotesiesMainToolbar"];
  toolbar.delegate = self;
  toolbar.displayMode = NSToolbarDisplayModeIconAndLabel;
  toolbar.allowsUserCustomization = YES;
  toolbar.autosavesConfiguration = YES;

  self.window.toolbar = toolbar;
  [toolbar setVisible:YES];
}

#pragma mark - NSToolbarDelegate

- (NSArray<NSToolbarItemIdentifier> *)toolbarDefaultItemIdentifiers:
    (NSToolbar *)toolbar {
  return @[
    kToolbarItemFont, kToolbarItemFontSize, kToolbarItemBold,
    kToolbarItemItalic, kToolbarItemUnderline, kToolbarItemTextColor,
    kToolbarItemHighlight, kToolbarItemAlignLeft, kToolbarItemAlignCenter,
    kToolbarItemAlignRight, kToolbarItemBullets, kToolbarItemNumbering,
    NSToolbarFlexibleSpaceItemIdentifier, kToolbarItemSearch
  ];
}

- (NSArray<NSToolbarItemIdentifier> *)toolbarAllowedItemIdentifiers:
    (NSToolbar *)toolbar {
  return @[
    kToolbarItemFont,
    kToolbarItemFontSize,
    kToolbarItemBold,
    kToolbarItemItalic,
    kToolbarItemUnderline,
    kToolbarItemStrikethrough,
    kToolbarItemTextColor,
    kToolbarItemHighlight,
    kToolbarItemAlignLeft,
    kToolbarItemAlignCenter,
    kToolbarItemAlignRight,
    kToolbarItemAlignJustify,
    kToolbarItemBullets,
    kToolbarItemNumbering,
    kToolbarItemIndent,
    kToolbarItemOutdent,
    kToolbarItemInsertImage,
    kToolbarItemInsertLink,
    kToolbarItemSearch,
    NSToolbarFlexibleSpaceItemIdentifier,
    NSToolbarSpaceItemIdentifier
  ];
}

- (NSToolbarItem *)toolbar:(NSToolbar *)toolbar
        itemForItemIdentifier:(NSToolbarItemIdentifier)itemIdentifier
    willBeInsertedIntoToolbar:(BOOL)flag {

  NSToolbarItem *item =
      [[NSToolbarItem alloc] initWithItemIdentifier:itemIdentifier];

  // Font Picker
  if ([itemIdentifier isEqualToString:kToolbarItemFont]) {
    item.label = @"Font";
    item.paletteLabel = @"Font";
    item.toolTip = @"Choose Font";
    item.image = [NSImage imageWithSystemSymbolName:@"textformat"
                           accessibilityDescription:@"Font"];
    item.target = self;
    item.action = @selector(showFontPanel:);
  }
  // Font Size
  else if ([itemIdentifier isEqualToString:kToolbarItemFontSize]) {
    item.label = @"Size";
    item.paletteLabel = @"Font Size";

    NSPopUpButton *popup =
        [[NSPopUpButton alloc] initWithFrame:NSMakeRect(0, 0, 70, 24)
                                   pullsDown:NO];
    NSArray *sizes = @[
      @"9", @"10", @"11", @"12", @"13", @"14", @"16", @"18", @"20", @"24",
      @"28", @"32", @"36", @"48", @"64", @"72"
    ];
    for (NSString *size in sizes) {
      [popup addItemWithTitle:size];
    }
    [popup selectItemWithTitle:@"14"];
    popup.target = self;
    popup.action = @selector(changeFontSize:);
    self.fontSizePopup = popup;
    item.view = popup;
  }
  // Bold
  else if ([itemIdentifier isEqualToString:kToolbarItemBold]) {
    item.label = @"Bold";
    item.paletteLabel = @"Bold";
    item.toolTip = @"Bold (⌘B)";
    item.image = [NSImage imageWithSystemSymbolName:@"bold"
                           accessibilityDescription:@"Bold"];
    item.target = nil; // First responder
    item.action = @selector(toggleBold:);
  }
  // Italic
  else if ([itemIdentifier isEqualToString:kToolbarItemItalic]) {
    item.label = @"Italic";
    item.paletteLabel = @"Italic";
    item.toolTip = @"Italic (⌘I)";
    item.image = [NSImage imageWithSystemSymbolName:@"italic"
                           accessibilityDescription:@"Italic"];
    item.target = nil;
    item.action = @selector(toggleItalic:);
  }
  // Underline
  else if ([itemIdentifier isEqualToString:kToolbarItemUnderline]) {
    item.label = @"Underline";
    item.paletteLabel = @"Underline";
    item.toolTip = @"Underline (⌘U)";
    item.image = [NSImage imageWithSystemSymbolName:@"underline"
                           accessibilityDescription:@"Underline"];
    item.target = nil;
    item.action = @selector(underline:);
  }
  // Text Color
  else if ([itemIdentifier isEqualToString:kToolbarItemTextColor]) {
    item.label = @"Text Color";
    item.paletteLabel = @"Text Color";
    item.toolTip = @"Change Text Color";
    item.image = [NSImage imageWithSystemSymbolName:@"paintbrush"
                           accessibilityDescription:@"Text Color"];
    item.target = self;
    item.action = @selector(showColorPanel:);
  }
  // Highlight
  else if ([itemIdentifier isEqualToString:kToolbarItemHighlight]) {
    item.label = @"Highlight";
    item.paletteLabel = @"Highlight";
    item.toolTip = @"Highlight Text";
    item.image = [NSImage imageWithSystemSymbolName:@"highlighter"
                           accessibilityDescription:@"Highlight"];
    item.target = self;
    item.action = @selector(highlightText:);
  }
  // Align Left
  else if ([itemIdentifier isEqualToString:kToolbarItemAlignLeft]) {
    item.label = @"Left";
    item.paletteLabel = @"Align Left";
    item.toolTip = @"Align Left";
    item.image = [NSImage imageWithSystemSymbolName:@"text.alignleft"
                           accessibilityDescription:@"Align Left"];
    item.target = nil;
    item.action = @selector(alignLeft:);
  }
  // Align Center
  else if ([itemIdentifier isEqualToString:kToolbarItemAlignCenter]) {
    item.label = @"Center";
    item.paletteLabel = @"Align Center";
    item.toolTip = @"Align Center";
    item.image = [NSImage imageWithSystemSymbolName:@"text.aligncenter"
                           accessibilityDescription:@"Align Center"];
    item.target = nil;
    item.action = @selector(alignCenter:);
  }
  // Align Right
  else if ([itemIdentifier isEqualToString:kToolbarItemAlignRight]) {
    item.label = @"Right";
    item.paletteLabel = @"Align Right";
    item.toolTip = @"Align Right";
    item.image = [NSImage imageWithSystemSymbolName:@"text.alignright"
                           accessibilityDescription:@"Align Right"];
    item.target = nil;
    item.action = @selector(alignRight:);
  }
  // Bullets
  else if ([itemIdentifier isEqualToString:kToolbarItemBullets]) {
    item.label = @"Bullets";
    item.paletteLabel = @"Bulleted List";
    item.toolTip = @"Insert Bulleted List";
    item.image = [NSImage imageWithSystemSymbolName:@"list.bullet"
                           accessibilityDescription:@"Bullets"];
    item.target = self;
    item.action = @selector(insertBulletList:);
  }
  // Numbering
  else if ([itemIdentifier isEqualToString:kToolbarItemNumbering]) {
    item.label = @"Numbering";
    item.paletteLabel = @"Numbered List";
    item.toolTip = @"Insert Numbered List";
    item.image = [NSImage imageWithSystemSymbolName:@"list.number"
                           accessibilityDescription:@"Numbering"];
    item.target = self;
    item.action = @selector(insertNumberedList:);
  }
  // Search
  else if ([itemIdentifier isEqualToString:kToolbarItemSearch]) {
    item.label = @"Search";
    item.paletteLabel = @"Search";

    NSSearchField *searchField =
        [[NSSearchField alloc] initWithFrame:NSMakeRect(0, 0, 180, 24)];
    searchField.placeholderString = @"Search...";
    searchField.target = self;
    searchField.action = @selector(performSearch:);
    self.searchField = searchField;
    item.view = searchField;
  }
  // Insert Image
  else if ([itemIdentifier isEqualToString:kToolbarItemInsertImage]) {
    item.label = @"Image";
    item.paletteLabel = @"Insert Image";
    item.toolTip = @"Insert Image";
    item.image = [NSImage imageWithSystemSymbolName:@"photo"
                           accessibilityDescription:@"Image"];
    item.target = self;
    item.action = @selector(insertImage:);
  }
  // Strikethrough
  else if ([itemIdentifier isEqualToString:kToolbarItemStrikethrough]) {
    item.label = @"Strikethrough";
    item.paletteLabel = @"Strikethrough";
    item.toolTip = @"Strikethrough Text";
    item.image = [NSImage imageWithSystemSymbolName:@"strikethrough"
                           accessibilityDescription:@"Strikethrough"];
    item.target = self;
    item.action = @selector(toggleStrikethrough:);
  }
  // Indent
  else if ([itemIdentifier isEqualToString:kToolbarItemIndent]) {
    item.label = @"Indent";
    item.paletteLabel = @"Increase Indent";
    item.toolTip = @"Increase Indent";
    item.image = [NSImage imageWithSystemSymbolName:@"increase.indent"
                           accessibilityDescription:@"Indent"];
    item.target = self;
    item.action = @selector(increaseIndent:);
  }
  // Outdent
  else if ([itemIdentifier isEqualToString:kToolbarItemOutdent]) {
    item.label = @"Outdent";
    item.paletteLabel = @"Decrease Indent";
    item.toolTip = @"Decrease Indent";
    item.image = [NSImage imageWithSystemSymbolName:@"decrease.indent"
                           accessibilityDescription:@"Outdent"];
    item.target = self;
    item.action = @selector(decreaseIndent:);
  }
  // Insert Link
  else if ([itemIdentifier isEqualToString:kToolbarItemInsertLink]) {
    item.label = @"Link";
    item.paletteLabel = @"Insert Link";
    item.toolTip = @"Insert Hyperlink";
    item.image = [NSImage imageWithSystemSymbolName:@"link"
                           accessibilityDescription:@"Link"];
    item.target = self;
    item.action = @selector(insertLink:);
  }
  // Justify
  else if ([itemIdentifier isEqualToString:kToolbarItemAlignJustify]) {
    item.label = @"Justify";
    item.paletteLabel = @"Justify";
    item.toolTip = @"Justify Text";
    item.image = [NSImage imageWithSystemSymbolName:@"text.justify"
                           accessibilityDescription:@"Justify"];
    item.target = nil;
    item.action = @selector(alignJustified:);
  }

  return item;
}

#pragma mark - Content View Setup

- (void)setupContentView {
  NSView *contentView = self.window.contentView;
  NSLog(@"Notesies: Setting up content view with bounds: %@",
        NSStringFromRect(contentView.bounds));

  // Create Split View
  self.splitView = [[NSSplitView alloc] initWithFrame:contentView.bounds];
  self.splitView.dividerStyle = NSSplitViewDividerStyleThin;
  self.splitView.vertical = YES;
  self.splitView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;

  // Sidebar with Vibrancy (Liquid Glass effect)
  self.sidebarView = [[NSVisualEffectView alloc]
      initWithFrame:NSMakeRect(0, 0, 220, contentView.bounds.size.height)];
  self.sidebarView.material = NSVisualEffectMaterialSidebar;
  self.sidebarView.blendingMode = NSVisualEffectBlendingModeBehindWindow;
  self.sidebarView.state = NSVisualEffectStateActive;

  // Sidebar Label
  NSTextField *sidebarLabel = [NSTextField labelWithString:@"📁 Library"];
  sidebarLabel.font = [NSFont boldSystemFontOfSize:13];
  sidebarLabel.textColor = [NSColor secondaryLabelColor];
  sidebarLabel.frame =
      NSMakeRect(16, self.sidebarView.bounds.size.height - 40, 180, 20);
  sidebarLabel.autoresizingMask = NSViewMinYMargin;
  [self.sidebarView addSubview:sidebarLabel];

  // Editor Scroll View
  self.editorScrollView = [[NSScrollView alloc]
      initWithFrame:NSMakeRect(0, 0, 800, contentView.bounds.size.height)];
  self.editorScrollView.hasVerticalScroller = YES;
  self.editorScrollView.hasHorizontalScroller = NO;
  self.editorScrollView.autohidesScrollers = YES;
  self.editorScrollView.borderType = NSNoBorder;
  self.editorScrollView.backgroundColor = [NSColor textBackgroundColor];

  // Text View (Rich Text Editor)
  NSSize contentSize = self.editorScrollView.contentSize;
  self.textView = [[NSTextView alloc]
      initWithFrame:NSMakeRect(0, 0, contentSize.width, contentSize.height)];

  // Configure for Rich Text
  self.textView.minSize = NSMakeSize(0.0, contentSize.height);
  self.textView.maxSize = NSMakeSize(FLT_MAX, FLT_MAX);
  self.textView.verticallyResizable = YES;
  self.textView.horizontallyResizable = NO;
  self.textView.autoresizingMask = NSViewWidthSizable;

  // Rich Text Features
  self.textView.richText = YES;
  self.textView.importsGraphics = YES;
  self.textView.allowsImageEditing = YES;
  self.textView.usesRuler = YES;
  self.textView.usesFontPanel = YES;
  self.textView.usesInspectorBar = NO; // Disabled - we use our own toolbar
  self.textView.allowsUndo = YES;

  // Smart Features
  self.textView.automaticQuoteSubstitutionEnabled = YES;
  self.textView.automaticDashSubstitutionEnabled = YES;
  self.textView.automaticLinkDetectionEnabled = YES;
  self.textView.automaticSpellingCorrectionEnabled = YES;
  self.textView.continuousSpellCheckingEnabled = YES;

  // Default Font
  self.textView.font = [NSFont systemFontOfSize:14];

  // Typing Attributes for new text
  NSMutableParagraphStyle *paragraphStyle =
      [[NSMutableParagraphStyle alloc] init];
  paragraphStyle.lineSpacing = 4.0;
  NSDictionary *attrs = @{
    NSFontAttributeName : [NSFont systemFontOfSize:14],
    NSForegroundColorAttributeName : [NSColor textColor],
    NSParagraphStyleAttributeName : paragraphStyle
  };
  self.textView.typingAttributes = attrs;

  // Text Container
  self.textView.textContainer.containerSize =
      NSMakeSize(contentSize.width, FLT_MAX);
  self.textView.textContainer.widthTracksTextView = YES;

  // Inset for comfortable reading
  self.textView.textContainerInset = NSMakeSize(20, 20);

  self.textView.delegate = self;

  self.editorScrollView.documentView = self.textView;

  // Add to Split View
  [self.splitView addSubview:self.sidebarView];
  [self.splitView addSubview:self.editorScrollView];
  [self.splitView setPosition:220 ofDividerAtIndex:0];

  [contentView addSubview:self.splitView];

  // Make text view first responder
  [self.window makeFirstResponder:self.textView];
}

#pragma mark - Toolbar Actions

- (void)showFontPanel:(id)sender {
  [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
}

- (void)showColorPanel:(id)sender {
  NSColorPanel *colorPanel = [NSColorPanel sharedColorPanel];
  colorPanel.showsAlpha = YES;
  [colorPanel orderFront:nil];
  // The color panel will automatically affect the text view when it's first
  // responder
}

- (void)changeFontSize:(NSPopUpButton *)sender {
  CGFloat size = [sender.titleOfSelectedItem floatValue];
  if (size > 0) {
    NSFont *currentFont = self.textView.font ?: [NSFont systemFontOfSize:size];
    NSFont *newFont = [NSFont fontWithName:currentFont.fontName size:size];
    if (newFont) {
      NSRange selectedRange = self.textView.selectedRange;
      if (selectedRange.length > 0) {
        [self.textView.textStorage addAttribute:NSFontAttributeName
                                          value:newFont
                                          range:selectedRange];
      } else {
        NSMutableDictionary *typingAttrs =
            [self.textView.typingAttributes mutableCopy];
        typingAttrs[NSFontAttributeName] = newFont;
        self.textView.typingAttributes = typingAttrs;
      }
    }
  }
}

- (void)toggleBold:(id)sender {
  [[NSFontManager sharedFontManager] addFontTrait:sender];
}

- (void)toggleItalic:(id)sender {
  [[NSFontManager sharedFontManager] addFontTrait:sender];
}

- (void)highlightText:(id)sender {
  NSRange selectedRange = self.textView.selectedRange;
  if (selectedRange.length > 0) {
    [self.textView.textStorage addAttribute:NSBackgroundColorAttributeName
                                      value:[NSColor yellowColor]
                                      range:selectedRange];
  }
}

- (void)insertBulletList:(id)sender {
  NSString *bullet = @"\n• ";
  [self.textView insertText:bullet
           replacementRange:self.textView.selectedRange];
}

- (void)insertNumberedList:(id)sender {
  NSString *number = @"\n1. ";
  [self.textView insertText:number
           replacementRange:self.textView.selectedRange];
}

- (void)insertImage:(id)sender {
  NSOpenPanel *panel = [NSOpenPanel openPanel];
  panel.allowedContentTypes = @[ [UTType typeWithIdentifier:@"public.image"] ];
  panel.allowsMultipleSelection = NO;

  [panel beginSheetModalForWindow:self.window
                completionHandler:^(NSModalResponse result) {
                  if (result == NSModalResponseOK && panel.URL) {
                    NSImage *image =
                        [[NSImage alloc] initWithContentsOfURL:panel.URL];
                    if (image) {
                      NSTextAttachment *attachment =
                          [[NSTextAttachment alloc] init];
                      // Resize image if too large
                      if (image.size.width > 500) {
                        CGFloat ratio = 500.0 / image.size.width;
                        image.size = NSMakeSize(500, image.size.height * ratio);
                      }
                      attachment.image = image;
                      NSAttributedString *attrString = [NSAttributedString
                          attributedStringWithAttachment:attachment];
                      [self.textView.textStorage
                          insertAttributedString:attrString
                                         atIndex:self.textView.selectedRange
                                                     .location];
                    }
                  }
                }];
}

- (void)performSearch:(NSSearchField *)sender {
  NSString *searchText = sender.stringValue;
  if (searchText.length == 0)
    return;

  NSString *text = self.textView.string;
  NSRange searchRange = NSMakeRange(0, text.length);
  NSRange foundRange = [text rangeOfString:searchText
                                   options:NSCaseInsensitiveSearch
                                     range:searchRange];

  if (foundRange.location != NSNotFound) {
    [self.textView setSelectedRange:foundRange];
    [self.textView scrollRangeToVisible:foundRange];
    [self.textView showFindIndicatorForRange:foundRange];
  } else {
    NSBeep();
  }
}

#pragma mark - Document Binding

- (void)windowDidLoad {
  [super windowDidLoad];
  [self bindToDocument];
}

- (void)setDocument:(NSDocument *)document {
  [super setDocument:document];
  [self bindToDocument];
}

- (void)bindToDocument {
  NotesiesDocument *doc = (NotesiesDocument *)self.document;
  if (doc && self.textView) {
    NSLayoutManager *layoutManager = self.textView.layoutManager;
    if (layoutManager) {
      [layoutManager replaceTextStorage:doc.textStorage];
    }
  }
}

#pragma mark - NSTextViewDelegate

- (void)textDidChange:(NSNotification *)notification {
  // Mark document as edited
  [self.document updateChangeCount:NSChangeDone];
}

#pragma mark - Additional Formatting Actions

- (void)toggleStrikethrough:(id)sender {
  NSRange selectedRange = self.textView.selectedRange;
  if (selectedRange.length > 0) {
    // Check if already has strikethrough
    NSDictionary *attrs =
        [self.textView.textStorage attributesAtIndex:selectedRange.location
                                      effectiveRange:nil];
    NSNumber *strikeValue = attrs[NSStrikethroughStyleAttributeName];

    if (strikeValue && strikeValue.integerValue != 0) {
      // Remove strikethrough
      [self.textView.textStorage
          removeAttribute:NSStrikethroughStyleAttributeName
                    range:selectedRange];
    } else {
      // Add strikethrough
      [self.textView.textStorage addAttribute:NSStrikethroughStyleAttributeName
                                        value:@(NSUnderlineStyleSingle)
                                        range:selectedRange];
    }
  }
}

- (void)increaseIndent:(id)sender {
  NSRange selectedRange = self.textView.selectedRange;
  NSRange paragraphRange =
      [self.textView.string paragraphRangeForRange:selectedRange];

  NSDictionary *attrs =
      [self.textView.textStorage attributesAtIndex:paragraphRange.location
                                    effectiveRange:nil];
  NSMutableParagraphStyle *style =
      [attrs[NSParagraphStyleAttributeName] mutableCopy]
          ?: [[NSMutableParagraphStyle alloc] init];

  style.headIndent += 20;
  style.firstLineHeadIndent += 20;

  [self.textView.textStorage addAttribute:NSParagraphStyleAttributeName
                                    value:style
                                    range:paragraphRange];
}

- (void)decreaseIndent:(id)sender {
  NSRange selectedRange = self.textView.selectedRange;
  NSRange paragraphRange =
      [self.textView.string paragraphRangeForRange:selectedRange];

  NSDictionary *attrs =
      [self.textView.textStorage attributesAtIndex:paragraphRange.location
                                    effectiveRange:nil];
  NSMutableParagraphStyle *style =
      [attrs[NSParagraphStyleAttributeName] mutableCopy]
          ?: [[NSMutableParagraphStyle alloc] init];

  style.headIndent = MAX(0, style.headIndent - 20);
  style.firstLineHeadIndent = MAX(0, style.firstLineHeadIndent - 20);

  [self.textView.textStorage addAttribute:NSParagraphStyleAttributeName
                                    value:style
                                    range:paragraphRange];
}

- (void)insertLink:(id)sender {
  NSRange selectedRange = self.textView.selectedRange;
  NSString *selectedText = @"";

  if (selectedRange.length > 0) {
    selectedText = [self.textView.string substringWithRange:selectedRange];
  }

  // Create alert for link input
  NSAlert *alert = [[NSAlert alloc] init];
  alert.messageText = @"Insert Link";
  alert.informativeText = @"Enter the URL for the link:";
  [alert addButtonWithTitle:@"Insert"];
  [alert addButtonWithTitle:@"Cancel"];

  NSTextField *input =
      [[NSTextField alloc] initWithFrame:NSMakeRect(0, 0, 300, 24)];
  input.stringValue = @"https://";
  alert.accessoryView = input;

  [alert
      beginSheetModalForWindow:self.window
             completionHandler:^(NSModalResponse returnCode) {
               if (returnCode == NSAlertFirstButtonReturn) {
                 NSString *urlString = input.stringValue;
                 NSURL *url = [NSURL URLWithString:urlString];

                 if (url) {
                   NSString *linkText =
                       selectedText.length > 0 ? selectedText : urlString;
                   NSDictionary *linkAttrs = @{
                     NSLinkAttributeName : url,
                     NSForegroundColorAttributeName : [NSColor linkColor],
                     NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle)
                   };
                   NSAttributedString *linkString =
                       [[NSAttributedString alloc] initWithString:linkText
                                                       attributes:linkAttrs];

                   if (selectedRange.length > 0) {
                     [self.textView.textStorage
                         replaceCharactersInRange:selectedRange
                             withAttributedString:linkString];
                   } else {
                     [self.textView.textStorage
                         insertAttributedString:linkString
                                        atIndex:selectedRange.location];
                   }
                 }
               }
             }];

  // Make the input field the first responder
  [alert.window makeFirstResponder:input];
}

@end
