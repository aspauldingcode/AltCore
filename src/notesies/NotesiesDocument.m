//
//  NotesiesDocument.m
//  Notesies - A Professional Rich Text Editor
//

#import "NotesiesDocument.h"
#import "NotesiesWindowController.h"

@implementation NotesiesDocument

- (instancetype)init {
  NSLog(@"Notesies: NotesiesDocument init");
  self = [super init];
  if (self) {
    _textStorage = [[NSTextStorage alloc] init];

    // Set default typing attributes
    NSMutableParagraphStyle *paragraphStyle =
        [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 4.0;

    NSDictionary *defaultAttrs = @{
      NSFontAttributeName : [NSFont systemFontOfSize:14],
      NSForegroundColorAttributeName : [NSColor textColor],
      NSParagraphStyleAttributeName : paragraphStyle
    };

    NSAttributedString *empty =
        [[NSAttributedString alloc] initWithString:@"" attributes:defaultAttrs];
    [_textStorage setAttributedString:empty];
  }
  return self;
}

- (void)makeWindowControllers {
  NSLog(@"Notesies: NotesiesDocument makeWindowControllers");
  NotesiesWindowController *wc = [[NotesiesWindowController alloc] init];
  [self addWindowController:wc];
  [wc showWindow:nil];
}

#pragma mark - Document Type Detection

+ (NSArray<NSString *> *)readableTypes {
  return @[
    @"public.rtf", @"public.plain-text", @"public.text", @"com.apple.rtfd"
  ];
}

+ (NSArray<NSString *> *)writableTypes {
  return @[ @"public.rtf", @"public.plain-text" ];
}

- (NSString *)fileTypeFromLastRunSavePanel {
  // Default to RTF for rich text
  return @"public.rtf";
}

#pragma mark - Writing

- (NSData *)dataOfType:(NSString *)typeName error:(NSError **)outError {
  NSData *data = nil;

  if ([typeName isEqualToString:@"public.rtf"] ||
      [typeName isEqualToString:@"com.apple.rtf"]) {
    // RTF format
    NSDictionary *docAttrs =
        @{NSDocumentTypeDocumentAttribute : NSRTFTextDocumentType};
    data =
        [self.textStorage RTFFromRange:NSMakeRange(0, self.textStorage.length)
                    documentAttributes:docAttrs];
  } else if ([typeName isEqualToString:@"com.apple.rtfd"]) {
    // RTFD format (with attachments)
    NSDictionary *docAttrs =
        @{NSDocumentTypeDocumentAttribute : NSRTFDTextDocumentType};
    data =
        [self.textStorage RTFDFromRange:NSMakeRange(0, self.textStorage.length)
                     documentAttributes:docAttrs];
  } else {
    // Plain text
    data = [self.textStorage.string dataUsingEncoding:NSUTF8StringEncoding];
  }

  if (!data && outError) {
    *outError = [NSError errorWithDomain:NSCocoaErrorDomain
                                    code:NSFileWriteUnknownError
                                userInfo:nil];
  }

  return data;
}

#pragma mark - Reading

- (BOOL)readFromData:(NSData *)data
              ofType:(NSString *)typeName
               error:(NSError **)outError {
  BOOL success = NO;

  if ([typeName isEqualToString:@"public.rtf"] ||
      [typeName isEqualToString:@"com.apple.rtf"]) {
    // RTF format
    NSAttributedString *content = [[NSAttributedString alloc] initWithRTF:data
                                                       documentAttributes:nil];
    if (content) {
      [self.textStorage setAttributedString:content];
      success = YES;
    }
  } else if ([typeName isEqualToString:@"com.apple.rtfd"]) {
    // RTFD format
    NSAttributedString *content = [[NSAttributedString alloc] initWithRTFD:data
                                                        documentAttributes:nil];
    if (content) {
      [self.textStorage setAttributedString:content];
      success = YES;
    }
  } else {
    // Plain text - try various encodings
    NSString *content = nil;

    // Try UTF-8 first
    content = [[NSString alloc] initWithData:data
                                    encoding:NSUTF8StringEncoding];

    // Try other encodings if UTF-8 fails
    if (!content) {
      content = [[NSString alloc] initWithData:data
                                      encoding:NSISOLatin1StringEncoding];
    }
    if (!content) {
      content = [[NSString alloc] initWithData:data
                                      encoding:NSWindowsCP1252StringEncoding];
    }
    if (!content) {
      content = [[NSString alloc] initWithData:data
                                      encoding:NSMacOSRomanStringEncoding];
    }

    if (content) {
      // Apply default attributes for plain text
      NSMutableParagraphStyle *paragraphStyle =
          [[NSMutableParagraphStyle alloc] init];
      paragraphStyle.lineSpacing = 4.0;

      NSDictionary *attrs = @{
        NSFontAttributeName :
            [NSFont monospacedSystemFontOfSize:12 weight:NSFontWeightRegular],
        NSForegroundColorAttributeName : [NSColor textColor],
        NSParagraphStyleAttributeName : paragraphStyle
      };

      NSAttributedString *attrContent =
          [[NSAttributedString alloc] initWithString:content attributes:attrs];
      [self.textStorage setAttributedString:attrContent];
      success = YES;
    }
  }

  if (!success && outError) {
    *outError = [NSError errorWithDomain:NSCocoaErrorDomain
                                    code:NSFileReadCorruptFileError
                                userInfo:nil];
  }

  return success;
}

#pragma mark - Autosave

+ (BOOL)autosavesInPlace {
  return YES;
}

+ (BOOL)preservesVersions {
  return YES;
}

#pragma mark - Printing

- (NSPrintOperation *)
    printOperationWithSettings:
        (NSDictionary<NSPrintInfoAttributeKey, id> *)printSettings
                         error:(NSError *__autoreleasing *)outError {
  NSPrintInfo *printInfo = self.printInfo;

  // Get the text view from the window controller
  NotesiesWindowController *wc = self.windowControllers.firstObject;
  NSTextView *textView = [wc valueForKey:@"textView"];

  if (textView) {
    NSPrintOperation *printOp =
        [NSPrintOperation printOperationWithView:textView printInfo:printInfo];
    return printOp;
  }

  if (outError) {
    *outError = [NSError errorWithDomain:NSCocoaErrorDomain
                                    code:NSFileWriteUnknownError
                                userInfo:nil];
  }
  return nil;
}

@end
