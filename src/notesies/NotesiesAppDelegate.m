//
//  NotesiesAppDelegate.m
//  Notesies - A Professional Rich Text Editor
//

#import "NotesiesAppDelegate.h"
#import "NotesiesDocument.h"

@implementation NotesiesAppDelegate

- (instancetype)init {
  NSLog(@"Notesies: NotesiesAppDelegate init");
  self = [super init];
  return self;
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
  NSLog(@"Notesies: applicationDidFinishLaunching in process: %@",
        [[NSProcessInfo processInfo] processName]);
  [self setupMenuBar];

  // Force activate the current app (which is TextEdit if we're in-process)
  [NSApp activateIgnoringOtherApps:YES];

  // Check if we need to create our initial window
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
      dispatch_get_main_queue(), ^{
        NSLog(@"Notesies: Performing late window manifestation check...");

        // Ensure we have at least one Notesies window
        BOOL hasNotesiesWindow = NO;
        for (NSWindow *window in [NSApp windows]) {
          NSLog(@"Notesies: Found existing window: '%@' (className: %@)",
                window.title, window.className);
          if ([window.title containsString:@"Notesies"] ||
              [window.className containsString:@"Notesies"]) {
            hasNotesiesWindow = YES;
            NSLog(@"Notesies: Found our window, making it key.");
            [window makeKeyAndOrderFront:nil];
          }
        }

        if (!hasNotesiesWindow) {
          NSLog(
              @"Notesies: No Notesies window found. Manually creating one...");
          NotesiesDocument *doc = [[NotesiesDocument alloc] init];
          [doc makeWindowControllers];
          NSLog(@"Notesies: Document and WindowControllers created manually.");
        }

        // Final forceful fronting
        for (NSWindow *window in [NSApp windows]) {
          if ([window.title containsString:@"Notesies"]) {
            [window makeKeyAndOrderFront:nil];
            [window orderFrontRegardless];
          }
        }
      });
}

- (void)setupMenuBar {
  NSMenu *menubar = [[NSMenu alloc] init];

  // ═══════════════════════════════════════════════════════════════
  // App Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *appMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:appMenuItem];
  NSMenu *appMenu = [[NSMenu alloc] init];
  [appMenuItem setSubmenu:appMenu];

  [appMenu addItemWithTitle:@"About Notesies"
                     action:@selector(orderFrontStandardAboutPanel:)
              keyEquivalent:@""];
  [appMenu addItem:[NSMenuItem separatorItem]];
  [appMenu addItemWithTitle:@"Preferences..."
                     action:@selector(showPreferences:)
              keyEquivalent:@","];
  [appMenu addItem:[NSMenuItem separatorItem]];

  // Services submenu
  NSMenuItem *servicesItem = [[NSMenuItem alloc] initWithTitle:@"Services"
                                                        action:nil
                                                 keyEquivalent:@""];
  NSMenu *servicesMenu = [[NSMenu alloc] initWithTitle:@"Services"];
  [servicesItem setSubmenu:servicesMenu];
  [NSApp setServicesMenu:servicesMenu];
  [appMenu addItem:servicesItem];

  [appMenu addItem:[NSMenuItem separatorItem]];
  [appMenu addItemWithTitle:@"Hide Notesies"
                     action:@selector(hide:)
              keyEquivalent:@"h"];
  NSMenuItem *hideOthersItem =
      [appMenu addItemWithTitle:@"Hide Others"
                         action:@selector(hideOtherApplications:)
                  keyEquivalent:@"h"];
  [hideOthersItem setKeyEquivalentModifierMask:NSEventModifierFlagOption |
                                               NSEventModifierFlagCommand];
  [appMenu addItemWithTitle:@"Show All"
                     action:@selector(unhideAllApplications:)
              keyEquivalent:@""];
  [appMenu addItem:[NSMenuItem separatorItem]];
  [appMenu addItemWithTitle:@"Quit Notesies"
                     action:@selector(terminate:)
              keyEquivalent:@"q"];

  // ═══════════════════════════════════════════════════════════════
  // File Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *fileMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:fileMenuItem];
  NSMenu *fileMenu = [[NSMenu alloc] initWithTitle:@"File"];
  [fileMenuItem setSubmenu:fileMenu];

  [fileMenu addItemWithTitle:@"New"
                      action:@selector(newDocument:)
               keyEquivalent:@"n"];
  [fileMenu addItemWithTitle:@"Open..."
                      action:@selector(openDocument:)
               keyEquivalent:@"o"];

  // Open Recent submenu
  NSMenuItem *openRecentItem = [[NSMenuItem alloc] initWithTitle:@"Open Recent"
                                                          action:nil
                                                   keyEquivalent:@""];
  NSMenu *openRecentMenu = [[NSMenu alloc] initWithTitle:@"Open Recent"];
  [openRecentItem setSubmenu:openRecentMenu];
  [openRecentMenu addItemWithTitle:@"Clear Menu"
                            action:@selector(clearRecentDocuments:)
                     keyEquivalent:@""];
  [fileMenu addItem:openRecentItem];

  [fileMenu addItem:[NSMenuItem separatorItem]];
  [fileMenu addItemWithTitle:@"Close"
                      action:@selector(performClose:)
               keyEquivalent:@"w"];
  [fileMenu addItemWithTitle:@"Save"
                      action:@selector(saveDocument:)
               keyEquivalent:@"s"];
  [fileMenu addItemWithTitle:@"Save As..."
                      action:@selector(saveDocumentAs:)
               keyEquivalent:@"S"];
  [fileMenu addItemWithTitle:@"Revert to Saved"
                      action:@selector(revertDocumentToSaved:)
               keyEquivalent:@""];

  [fileMenu addItem:[NSMenuItem separatorItem]];
  [fileMenu addItemWithTitle:@"Page Setup..."
                      action:@selector(runPageLayout:)
               keyEquivalent:@"P"];
  [fileMenu addItemWithTitle:@"Print..."
                      action:@selector(printDocument:)
               keyEquivalent:@"p"];

  // ═══════════════════════════════════════════════════════════════
  // Edit Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *editMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:editMenuItem];
  NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"Edit"];
  [editMenuItem setSubmenu:editMenu];

  [editMenu addItemWithTitle:@"Undo"
                      action:@selector(undo:)
               keyEquivalent:@"z"];
  [editMenu addItemWithTitle:@"Redo"
                      action:@selector(redo:)
               keyEquivalent:@"Z"];
  [editMenu addItem:[NSMenuItem separatorItem]];
  [editMenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
  [editMenu addItemWithTitle:@"Copy"
                      action:@selector(copy:)
               keyEquivalent:@"c"];
  [editMenu addItemWithTitle:@"Paste"
                      action:@selector(paste:)
               keyEquivalent:@"v"];
  [editMenu addItemWithTitle:@"Paste and Match Style"
                      action:@selector(pasteAsPlainText:)
               keyEquivalent:@"V"];
  [editMenu addItemWithTitle:@"Delete"
                      action:@selector(delete:)
               keyEquivalent:@""];
  [editMenu addItemWithTitle:@"Select All"
                      action:@selector(selectAll:)
               keyEquivalent:@"a"];

  [editMenu addItem:[NSMenuItem separatorItem]];

  // Find submenu
  NSMenuItem *findItem = [[NSMenuItem alloc] initWithTitle:@"Find"
                                                    action:nil
                                             keyEquivalent:@""];
  NSMenu *findMenu = [[NSMenu alloc] initWithTitle:@"Find"];
  [findItem setSubmenu:findMenu];
  [findMenu addItemWithTitle:@"Find..."
                      action:@selector(performFindPanelAction:)
               keyEquivalent:@"f"];
  [findMenu addItemWithTitle:@"Find and Replace..."
                      action:@selector(performFindPanelAction:)
               keyEquivalent:@"f"];
  [[findMenu itemAtIndex:1]
      setKeyEquivalentModifierMask:NSEventModifierFlagOption |
                                   NSEventModifierFlagCommand];
  [findMenu addItemWithTitle:@"Find Next"
                      action:@selector(performFindPanelAction:)
               keyEquivalent:@"g"];
  [findMenu addItemWithTitle:@"Find Previous"
                      action:@selector(performFindPanelAction:)
               keyEquivalent:@"G"];
  [findMenu addItemWithTitle:@"Use Selection for Find"
                      action:@selector(performFindPanelAction:)
               keyEquivalent:@"e"];
  [findMenu addItemWithTitle:@"Jump to Selection"
                      action:@selector(centerSelectionInVisibleArea:)
               keyEquivalent:@"j"];
  [editMenu addItem:findItem];

  // Spelling and Grammar submenu
  NSMenuItem *spellingItem =
      [[NSMenuItem alloc] initWithTitle:@"Spelling and Grammar"
                                 action:nil
                          keyEquivalent:@""];
  NSMenu *spellingMenu = [[NSMenu alloc] initWithTitle:@"Spelling and Grammar"];
  [spellingItem setSubmenu:spellingMenu];
  [spellingMenu addItemWithTitle:@"Show Spelling and Grammar"
                          action:@selector(showGuessPanel:)
                   keyEquivalent:@":"];
  [spellingMenu addItemWithTitle:@"Check Document Now"
                          action:@selector(checkSpelling:)
                   keyEquivalent:@";"];
  [spellingMenu addItem:[NSMenuItem separatorItem]];
  [spellingMenu addItemWithTitle:@"Check Spelling While Typing"
                          action:@selector(toggleContinuousSpellChecking:)
                   keyEquivalent:@""];
  [spellingMenu addItemWithTitle:@"Check Grammar With Spelling"
                          action:@selector(toggleGrammarChecking:)
                   keyEquivalent:@""];
  [spellingMenu addItemWithTitle:@"Correct Spelling Automatically"
                          action:@selector(toggleAutomaticSpellingCorrection:)
                   keyEquivalent:@""];
  [editMenu addItem:spellingItem];

  // ═══════════════════════════════════════════════════════════════
  // Format Menu (Rich Text Formatting)
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *formatMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:formatMenuItem];
  NSMenu *formatMenu = [[NSMenu alloc] initWithTitle:@"Format"];
  [formatMenuItem setSubmenu:formatMenu];

  // Font submenu
  NSMenuItem *fontItem = [[NSMenuItem alloc] initWithTitle:@"Font"
                                                    action:nil
                                             keyEquivalent:@""];
  NSMenu *fontMenu = [[NSMenu alloc] initWithTitle:@"Font"];
  [fontItem setSubmenu:fontMenu];
  [fontMenu addItemWithTitle:@"Show Fonts"
                      action:@selector(orderFrontFontPanel:)
               keyEquivalent:@"t"];
  [fontMenu addItemWithTitle:@"Bold"
                      action:@selector(addFontTrait:)
               keyEquivalent:@"b"];
  [[fontMenu itemWithTitle:@"Bold"] setTag:NSBoldFontMask];
  [fontMenu addItemWithTitle:@"Italic"
                      action:@selector(addFontTrait:)
               keyEquivalent:@"i"];
  [[fontMenu itemWithTitle:@"Italic"] setTag:NSItalicFontMask];
  [fontMenu addItemWithTitle:@"Underline"
                      action:@selector(underline:)
               keyEquivalent:@"u"];
  [fontMenu addItem:[NSMenuItem separatorItem]];
  [fontMenu addItemWithTitle:@"Bigger"
                      action:@selector(modifyFont:)
               keyEquivalent:@"+"];
  [[fontMenu itemWithTitle:@"Bigger"] setTag:NSSizeUpFontAction];
  [fontMenu addItemWithTitle:@"Smaller"
                      action:@selector(modifyFont:)
               keyEquivalent:@"-"];
  [[fontMenu itemWithTitle:@"Smaller"] setTag:NSSizeDownFontAction];
  [fontMenu addItem:[NSMenuItem separatorItem]];
  [fontMenu addItemWithTitle:@"Show Colors"
                      action:@selector(orderFrontColorPanel:)
               keyEquivalent:@"C"];
  [fontMenu addItemWithTitle:@"Copy Style"
                      action:@selector(copyFont:)
               keyEquivalent:@"c"];
  [[fontMenu itemWithTitle:@"Copy Style"]
      setKeyEquivalentModifierMask:NSEventModifierFlagOption |
                                   NSEventModifierFlagCommand];
  [fontMenu addItemWithTitle:@"Paste Style"
                      action:@selector(pasteFont:)
               keyEquivalent:@"v"];
  [[fontMenu itemWithTitle:@"Paste Style"]
      setKeyEquivalentModifierMask:NSEventModifierFlagOption |
                                   NSEventModifierFlagCommand];
  [formatMenu addItem:fontItem];

  // Text submenu
  NSMenuItem *textItem = [[NSMenuItem alloc] initWithTitle:@"Text"
                                                    action:nil
                                             keyEquivalent:@""];
  NSMenu *textMenu = [[NSMenu alloc] initWithTitle:@"Text"];
  [textItem setSubmenu:textMenu];
  [textMenu addItemWithTitle:@"Align Left"
                      action:@selector(alignLeft:)
               keyEquivalent:@"{"];
  [textMenu addItemWithTitle:@"Center"
                      action:@selector(alignCenter:)
               keyEquivalent:@"|"];
  [textMenu addItemWithTitle:@"Justify"
                      action:@selector(alignJustified:)
               keyEquivalent:@""];
  [textMenu addItemWithTitle:@"Align Right"
                      action:@selector(alignRight:)
               keyEquivalent:@"}"];
  [textMenu addItem:[NSMenuItem separatorItem]];

  // Writing Direction submenu
  NSMenuItem *writingDirItem =
      [[NSMenuItem alloc] initWithTitle:@"Writing Direction"
                                 action:nil
                          keyEquivalent:@""];
  NSMenu *writingDirMenu = [[NSMenu alloc] initWithTitle:@"Writing Direction"];
  [writingDirItem setSubmenu:writingDirMenu];
  [writingDirMenu addItemWithTitle:@"Default"
                            action:@selector(makeBaseWritingDirectionNatural:)
                     keyEquivalent:@""];
  [writingDirMenu
      addItemWithTitle:@"Left to Right"
                action:@selector(makeBaseWritingDirectionLeftToRight:)
         keyEquivalent:@""];
  [writingDirMenu
      addItemWithTitle:@"Right to Left"
                action:@selector(makeBaseWritingDirectionRightToLeft:)
         keyEquivalent:@""];
  [textMenu addItem:writingDirItem];

  [formatMenu addItem:textItem];

  // Make Rich Text / Plain Text
  [formatMenu addItem:[NSMenuItem separatorItem]];
  [formatMenu addItemWithTitle:@"Make Rich Text"
                        action:@selector(toggleRichText:)
                 keyEquivalent:@""];
  [formatMenu addItemWithTitle:@"Allow Hyphenation"
                        action:@selector(toggleHyphenation:)
                 keyEquivalent:@""];

  // ═══════════════════════════════════════════════════════════════
  // View Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *viewMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:viewMenuItem];
  NSMenu *viewMenu = [[NSMenu alloc] initWithTitle:@"View"];
  [viewMenuItem setSubmenu:viewMenu];

  [viewMenu addItemWithTitle:@"Show Toolbar"
                      action:@selector(toggleToolbarShown:)
               keyEquivalent:@"t"];
  [[viewMenu itemWithTitle:@"Show Toolbar"]
      setKeyEquivalentModifierMask:NSEventModifierFlagOption |
                                   NSEventModifierFlagCommand];
  [viewMenu addItemWithTitle:@"Customize Toolbar..."
                      action:@selector(runToolbarCustomizationPalette:)
               keyEquivalent:@""];
  [viewMenu addItem:[NSMenuItem separatorItem]];
  [viewMenu addItemWithTitle:@"Show Ruler"
                      action:@selector(toggleRuler:)
               keyEquivalent:@"r"];
  [viewMenu addItemWithTitle:@"Show Inspector Bar"
                      action:@selector(toggleInspectorBar:)
               keyEquivalent:@""];
  [viewMenu addItem:[NSMenuItem separatorItem]];
  [viewMenu addItemWithTitle:@"Enter Full Screen"
                      action:@selector(toggleFullScreen:)
               keyEquivalent:@"f"];
  [[viewMenu itemWithTitle:@"Enter Full Screen"]
      setKeyEquivalentModifierMask:NSEventModifierFlagControl |
                                   NSEventModifierFlagCommand];

  // ═══════════════════════════════════════════════════════════════
  // Window Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *windowMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:windowMenuItem];
  NSMenu *windowMenu = [[NSMenu alloc] initWithTitle:@"Window"];
  [windowMenuItem setSubmenu:windowMenu];

  [windowMenu addItemWithTitle:@"Minimize"
                        action:@selector(performMiniaturize:)
                 keyEquivalent:@"m"];
  [windowMenu addItemWithTitle:@"Zoom"
                        action:@selector(performZoom:)
                 keyEquivalent:@""];
  [windowMenu addItem:[NSMenuItem separatorItem]];
  [windowMenu addItemWithTitle:@"Bring All to Front"
                        action:@selector(arrangeInFront:)
                 keyEquivalent:@""];

  [NSApp setWindowsMenu:windowMenu];

  // ═══════════════════════════════════════════════════════════════
  // Help Menu
  // ═══════════════════════════════════════════════════════════════
  NSMenuItem *helpMenuItem = [[NSMenuItem alloc] init];
  [menubar addItem:helpMenuItem];
  NSMenu *helpMenu = [[NSMenu alloc] initWithTitle:@"Help"];
  [helpMenuItem setSubmenu:helpMenu];

  [helpMenu addItemWithTitle:@"Notesies Help"
                      action:@selector(showHelp:)
               keyEquivalent:@"?"];

  [NSApp setHelpMenu:helpMenu];

  // Set the main menu
  [NSApp setMainMenu:menubar];
}

- (void)showPreferences:(id)sender {
  // Placeholder for preferences window
  NSAlert *alert = [[NSAlert alloc] init];
  alert.messageText = @"Preferences";
  alert.informativeText = @"Preferences panel coming soon.";
  [alert runModal];
}

- (void)toggleInspectorBar:(id)sender {
  NSTextView *textView = (NSTextView *)[[NSApp keyWindow] firstResponder];
  if ([textView isKindOfClass:[NSTextView class]]) {
    textView.usesInspectorBar = !textView.usesInspectorBar;
  }
}

- (void)toggleHyphenation:(id)sender {
  // Toggle hyphenation
}

- (void)toggleRichText:(id)sender {
  // Toggle rich text mode
}

- (void)applicationWillTerminate:(NSNotification *)aNotification {
  // Cleanup
}

- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app {
  return YES;
}

- (BOOL)applicationShouldOpenUntitledFile:(NSApplication *)sender {
  return YES;
}

@end
