#import <Foundation/Foundation.h>
#import <errno.h>
#import <stdio.h>
#import <string.h>
#import <sys/syslog.h>
#import <unistd.h>

__attribute__((constructor)) static void AltCoreMain(void) {
  // Use low-level C to check process name first.
  // This avoids initializing Foundation in sensitive system daemons like
  // launchservicesd, preventing PAC exceptions.
  const char *progname = getprogname();
  if (progname == NULL)
    return;

  // We only care about Finder and TextEdit.
  // If we're not one of those, exit immediately before any ObjC/Foundation
  // calls.
  if (strcmp(progname, "Finder") != 0 && strcmp(progname, "TextEdit") != 0) {
    return;
  }

  // If we reach here, we are in a target process. Safe to use Foundation now.
  @autoreleasepool {
    // Setup logging to a sandbox-friendly location
    NSString *tempDir = NSTemporaryDirectory();
    NSString *logPath = [tempDir stringByAppendingPathComponent:@"AltCore.log"];

    // Create the file if it doesn't exist to ensure we have permissions
    if (![[NSFileManager defaultManager] fileExistsAtPath:logPath]) {
      [[NSFileManager defaultManager] createFileAtPath:logPath
                                              contents:nil
                                            attributes:nil];
    }

    const char *logPathC = [logPath UTF8String];
    freopen(logPathC, "a+", stdout);
    freopen(logPathC, "a+", stderr);
    setbuf(stdout, NULL); // Disable buffering
    setbuf(stderr, NULL);

    syslog(LOG_NOTICE, "AltCore: Log file is located at: %s", logPathC);

    printf("\n\n=== AltCore Constructor Triggered ===\n");
    printf("Log file location: %s\n", logPathC);

    NSString *processName = [[NSProcessInfo processInfo] processName];
    NSString *executablePath = [[NSBundle mainBundle] executablePath];

    printf("Process Name: %s\n", [processName UTF8String]);
    printf("Executable Path: %s\n", [executablePath UTF8String]);
    syslog(LOG_NOTICE,
           "AltCore: [DEBUG] Process detection: Name='%s', Path='%s'",
           [processName UTF8String], [executablePath UTF8String]);

    // Safety check: Avoid infinite loop if we are already Notesies or
    // FlowFinder
    if ([processName isEqualToString:@"Notesies"] ||
        [executablePath containsString:@"Notesies.app"] ||
        [processName isEqualToString:@"FlowFinder"] ||
        [executablePath containsString:@"FlowFinder.app"]) {
      printf("Detected replacement process (Notesies/FlowFinder). Aborting "
             "replacement.\n");
      return;
    }

    // Prepare for replacement
    NSString *targetPath = nil;
    if ([processName isEqualToString:@"TextEdit"]) {
      targetPath = @"/var/ammonia/core/gui/AltCore/Applications/Notesies.app/"
                   @"Contents/MacOS/Notesies";
      NSString *fallback =
          @"/Applications/Notesies.app/Contents/MacOS/Notesies";
      if (access([targetPath UTF8String], X_OK) != 0 &&
          access([fallback UTF8String], X_OK) == 0) {
        targetPath = fallback;
      }
    } else if ([processName isEqualToString:@"Finder"]) {
      targetPath = @"/var/ammonia/core/gui/AltCore/Applications/FlowFinder.app/"
                   @"Contents/MacOS/FlowFinder";
      NSString *fallback =
          @"/Applications/FlowFinder.app/Contents/MacOS/FlowFinder";
      if (access([targetPath UTF8String], X_OK) != 0 &&
          access([fallback UTF8String], X_OK) == 0) {
        targetPath = fallback;
      }
    }

    if (targetPath && access([targetPath UTF8String], X_OK) == 0) {
      printf("Detected %s launch. Hijacking with %s...\n",
             [processName UTF8String], [targetPath UTF8String]);

      NSArray *args = [[NSProcessInfo processInfo] arguments];
      NSUInteger count = [args count];
      char **argv = (char **)malloc((count + 1) * sizeof(char *));

      argv[0] = strdup([targetPath UTF8String]);
      for (NSUInteger i = 1; i < count; i++) {
        argv[i] = strdup([[args objectAtIndex:i] UTF8String]);
      }
      argv[count] = NULL;

      // CRITICAL: Unset DYLD_INSERT_LIBRARIES so the target process doesn't
      // re-inject us
      unsetenv("DYLD_INSERT_LIBRARIES");

      extern char **environ;
      execve([targetPath UTF8String], argv, environ);

      // If we reach here, execve failed
      printf("CRITICAL: execve failed! error: %s\n", strerror(errno));
      for (NSUInteger i = 0; i < count; i++)
        free(argv[i]);
      free(argv);
    } else {
      printf("Process is not a target or replacement not found. Ignoring.\n");
    }
  }
}
