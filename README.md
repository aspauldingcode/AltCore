# AltCore

Replace all of macOS's core DE Apps with custom core apps.

## What the ... fuck?

Yeah, that's kinda what I'm feeling right now. I think it's great.
The way this software works is by injecting system applications at runtime, and then replacing the executed application with a custom one.
This is fully customizable, probably. 

For now, I will take a few applications I would like to use instead, and then bundle them and replace a couple core macOS applications, such as Finder.

### Included Replacements:

- **CoverFlowFinder**: A custom Finder Front-end developed by Elliotttate.
  - Source: [https://github.com/elliotttate/CoverFlowFinder](https://github.com/elliotttate/CoverFlowFinder)
- **Notesies**: A custom Notes Front-end developed by aspauldingcode.

---

## Requirements

- macOS Ventura or later (tested on Sonoma and Sequoia)
- [Ammonia](https://github.com/CoreBedtime/ammonia) injection system installed

### System Security Settings

For AltCore injection to work, System Integrity Protection (SIP) must be disabled.

1. Boot into Recovery Mode:
   - **Apple Silicon**: Hold power button -> Options -> Select User/Password.
   - **Intel**: Hold Command-R during startup.
2. Open Terminal (Utilities menu) and run:
   ```bash
   csrutil disable
   ```
3. Restart your Mac.
4. For Apple Silicon Macs, enable the preview ABI:
   ```bash
   sudo nvram boot-args="-arm64e_preview_abi"
   ```

## Installation

1. Ensure you have the Ammonia injector installed:
   ```bash
   git clone https://github.com/CoreBedtime/ammonia
   cd ammonia
   ./install.sh
   ```

2. Build and install AltCore:
   ```bash
   git clone https://github.com/aspauldingcode/AltCore
   cd AltCore
   make
   sudo make install
   ```

## How It Works

AltCore utilizes the Ammonia injection framework to intercept the launch of system applications. It swizzles entry points or replaces the UI layer at runtime to redirect the user experience to the specified custom front-ends (like CoverFlowFinder for Finder).

## Contributing

Contributions are welcome! If you have a custom core app replacement or want to improve the injection logic, feel free to open a PR.

## License

Licensed under the [MIT License](./LICENSE).

## ⚠️ Security Notice

This project requires disabling macOS security features. Only proceed if you understand the implications of running your system with reduced security.
