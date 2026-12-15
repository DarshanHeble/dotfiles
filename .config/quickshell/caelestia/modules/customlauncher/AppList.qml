pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import "items"

StyledListView {
    id: root

    required property SearchBar search
    required property ScreenState screenState

    property string displayText
    property var navStack: [] // Navigation stack: array of { title: string, items: [...] }
    property var installedSet: ({})

    // Scan installed binaries asynchronously via non-blocking process
    Process {
        id: pkgCheckProc
        command: ["sh", "-c", "which google-chrome google-chrome-stable zen-browser brave brave-browser firefox firefox-developer-edition chromium microsoft-edge-stable microsoft-edge vivaldi kitty alacritty foot wezterm ghostty code cursor zed zed-editor nvim docker postman spotify discord vesktop telegram-desktop obsidian vlc btop fastfetch lazygit fzf 2>/dev/null"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {};
                if (text && text.trim()) {
                    const lines = text.trim().split("\n");
                    for (const line of lines) {
                        const parts = line.trim().split("/");
                        const bin = parts[parts.length - 1];
                        if (bin) map[bin] = true;
                    }
                }
                root.installedSet = map;
            }
        }
    }

    function checkInstalled(): void {
        pkgCheckProc.running = true;
    }

    function isInstalled(bins: list<string>): bool {
        for (const b of bins) {
            if (root.installedSet[b])
                return true;
        }
        return false;
    }

    // Launch installation using Caelestia Presentation Terminal
    function installPkg(name: string, pkgName: string): void {
        root.screenState.customlauncher = false;
        Quickshell.execDetached([
            "/home/darshan/.local/bin/caelestia-presentation-terminal",
            `Installing ${name}`,
            `paru -S --needed ${pkgName}`
        ]);
        // Refresh installed check after triggering
        root.checkInstalled();
        checkFontScale();
        checkPendingUpdates();
    }

    // Launch uninstallation using Caelestia Presentation Terminal
    function removePkg(name: string, pkgName: string): void {
        root.screenState.customlauncher = false;
        Quickshell.execDetached([
            "/home/darshan/.local/bin/caelestia-presentation-terminal",
            `Uninstalling ${name}`,
            `paru -Rns ${pkgName}`
        ]);
        // Refresh installed check after triggering
        root.checkInstalled();
        checkFontScale();
        checkPendingUpdates();
    }

    // 1. Browsers database
    readonly property var browsersDb: [
        {
            name: "Google Chrome",
            desc: "Fast, secure browser by Google",
            icon: "public",
            pkg: "google-chrome",
            bins: ["google-chrome", "google-chrome-stable"]
        },
        {
            name: "Zen Browser",
            desc: "Beautiful, privacy-focused Firefox-based browser",
            icon: "language",
            pkg: "zen-browser-bin",
            bins: ["zen-browser"]
        },
        {
            name: "Brave Browser",
            desc: "Privacy-focused browser with ad-blocking",
            icon: "shield",
            pkg: "brave-bin",
            bins: ["brave", "brave-browser"]
        },
        {
            name: "Firefox Developer Edition",
            desc: "The browser made for developers",
            icon: "web",
            pkg: "firefox-developer-edition",
            bins: ["firefox-developer-edition"]
        },
        {
            name: "Microsoft Edge",
            desc: "Chromium-based browser by Microsoft",
            icon: "public",
            pkg: "microsoft-edge-stable-bin",
            bins: ["microsoft-edge-stable", "microsoft-edge"]
        },
        {
            name: "Vivaldi",
            desc: "Feature-rich, customizable browser",
            icon: "language",
            pkg: "vivaldi",
            bins: ["vivaldi"]
        }
    ]

    // 2. Terminals database
    readonly property var terminalsDb: [
        {
            name: "WezTerm",
            desc: "GPU-accelerated cross-platform terminal emulator",
            icon: "terminal",
            pkg: "wezterm",
            bins: ["wezterm"]
        },
        {
            name: "Kitty",
            desc: "Fast, feature-rich, GPU-based terminal emulator",
            icon: "terminal",
            pkg: "kitty",
            bins: ["kitty"]
        },
        {
            name: "Alacritty",
            desc: "A fast, cross-platform, OpenGL terminal emulator",
            icon: "terminal",
            pkg: "alacritty",
            bins: ["alacritty"]
        },
        {
            name: "Foot",
            desc: "A fast, lightweight Wayland terminal emulator",
            icon: "terminal",
            pkg: "foot",
            bins: ["foot"]
        },
        {
            name: "Ghostty",
            desc: "Fast, feature-rich, native GPU-accelerated terminal",
            icon: "terminal",
            pkg: "ghostty",
            bins: ["ghostty"]
        }
    ]

    // 3. Code & Dev Tools database
    readonly property var devToolsDb: [
        {
            name: "Visual Studio Code",
            desc: "Code editing redefined (Official Microsoft binary)",
            icon: "code",
            pkg: "visual-studio-code-bin",
            bins: ["code"]
        },
        {
            name: "Cursor AI Code Editor",
            desc: "AI-first code editor built on VS Code foundation",
            icon: "psychology",
            pkg: "cursor-bin",
            bins: ["cursor"]
        },
        {
            name: "Zed Editor",
            desc: "High-performance, multiplayer code editor from the creators of Atom",
            icon: "edit_note",
            pkg: "zed",
            bins: ["zed", "zed-editor"]
        },
        {
            name: "Neovim",
            desc: "Vim-fork focused on extensibility and usability",
            icon: "terminal",
            pkg: "neovim",
            bins: ["nvim"]
        },
        {
            name: "Docker",
            desc: "Pack, ship and run any application as a lightweight container",
            icon: "deployed_code",
            pkg: "docker",
            bins: ["docker"]
        },
        {
            name: "Postman",
            desc: "API platform for building and using APIs",
            icon: "api",
            pkg: "postman-bin",
            bins: ["postman"]
        }
    ]

    // 4. Media & Communication database
    readonly property var mediaDb: [
        {
            name: "Spotify",
            desc: "Digital music, podcast, and video service",
            icon: "music_note",
            pkg: "spotify",
            bins: ["spotify"]
        },
        {
            name: "Vesktop (Discord)",
            desc: "Lightweight Discord desktop client with Vencord plugins pre-installed",
            icon: "forum",
            pkg: "vesktop-bin",
            bins: ["vesktop", "discord"]
        },
        {
            name: "Telegram Desktop",
            desc: "Fast and secure cloud-based mobile and desktop messaging",
            icon: "send",
            pkg: "telegram-desktop",
            bins: ["telegram-desktop"]
        },
        {
            name: "Obsidian",
            desc: "A powerful knowledge base on top of a local folder of plain text Markdown files",
            icon: "note_alt",
            pkg: "obsidian",
            bins: ["obsidian"]
        },
        {
            name: "VLC Media Player",
            desc: "Free and open source cross-platform multimedia player",
            icon: "play_circle",
            pkg: "vlc",
            bins: ["vlc"]
        }
    ]

    // 5. System Utilities database
    readonly property var sysUtilsDb: [
        {
            name: "Btop",
            desc: "Resource monitor that shows usage and stats for CPU, memory, disks and network",
            icon: "monitoring",
            pkg: "btop",
            bins: ["btop"]
        },
        {
            name: "Fastfetch",
            desc: "Neofetch-like tool for fetching system information and displaying it prettily",
            icon: "info",
            pkg: "fastfetch",
            bins: ["fastfetch"]
        },
        {
            name: "Lazygit",
            desc: "Simple terminal UI for git commands that makes branching and rebasing easy",
            icon: "fork_right",
            pkg: "lazygit",
            bins: ["lazygit"]
        },
        {
            name: "Fzf",
            desc: "Command-line fuzzy finder for files, history, and commands",
            icon: "search",
            pkg: "fzf",
            bins: ["fzf"]
        }
    ]

    // Filter uninstalled items (for Install menu)
    function filterUninstalled(db: var): var {
        const list = [];
        for (const item of db) {
            const installed = root.isInstalled(item.bins);
            if (!installed) {
                list.push({
                    name: item.name,
                    desc: item.desc,
                    icon: item.icon,
                    hasSubactions: false,
                    action: () => root.installPkg(item.name, item.pkg)
                });
            }
        }
        if (list.length === 0) {
            list.push({
                name: "All Packages Installed",
                desc: "All packages in this category are already present on your system",
                icon: "check_circle",
                hasSubactions: false,
                keepOpen: true,
                action: () => {}
            });
        }
        return list;
    }

    // Filter installed items (for Remove menu)
    function filterInstalled(db: var): var {
        const list = [];
        for (const item of db) {
            const installed = root.isInstalled(item.bins);
            if (installed) {
                list.push({
                    name: item.name,
                    desc: `Uninstall ${item.name} (${item.pkg})`,
                    icon: item.icon,
                    badge: "Installed",
                    hasSubactions: false,
                    action: () => root.removePkg(item.name, item.pkg)
                });
            }
        }
        if (list.length === 0) {
            list.push({
                name: "No Installed Packages Found",
                desc: "None of the packages in this category are currently installed",
                icon: "info",
                hasSubactions: false,
                keepOpen: true,
                action: () => {}
            });
        }
        return list;
    }

    // TLP Profiles Submenu Items
    function getTlpProfileItems(): var {
        return [
            {
                name: "Performance",
                desc: "Maximum CPU frequency and responsiveness (AC mode)",
                icon: "speed",
                isToggle: true,
                active: () => TlpProfiles.profile === 2,
                badge: () => TlpProfiles.profile === 2 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => TlpProfiles.setProfile(2)
            },
            {
                name: "Balanced",
                desc: "Standard power management balancing speed and battery",
                icon: "balance",
                isToggle: true,
                active: () => TlpProfiles.profile === 1,
                badge: () => TlpProfiles.profile === 1 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => TlpProfiles.setProfile(1)
            },
            {
                name: "Power-Saver",
                desc: "Reduced clock speeds to maximize battery endurance",
                icon: "energy_savings_leaf",
                isToggle: true,
                active: () => TlpProfiles.profile === 0,
                badge: () => TlpProfiles.profile === 0 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => TlpProfiles.setProfile(0)
            }
        ];
    }

    // Toggle Menu Sub-items
    function getToggleItems(): var {
        return [
            {
                name: "Night Light",
                desc: "Reduce blue light fatigue",
                icon: "nights_stay",
                isToggle: true,
                active: () => NightLight.active,
                badge: () => NightLight.active ? "ON" : "OFF",
                hasSubactions: false,
                keepOpen: true,
                action: () => NightLight.toggle()
            },
            {
                name: "Caffeine / Idle Inhibitor",
                desc: "Inhibit display sleep & screen locking",
                icon: "coffee",
                isToggle: true,
                active: () => IdleInhibitor.enabled,
                hasSubactions: false,
                keepOpen: true,
                action: () => {
                    IdleInhibitor.enabled = !IdleInhibitor.enabled;
                }
            },
            {
                name: "TLP Power Profiles",
                desc: "Switch CPU power scaling and battery profiles",
                icon: "bolt",
                badge: () => TlpProfiles.profile === 2 ? "Perf" : TlpProfiles.profile === 0 ? "Saver" : "Balanced",
                hasSubactions: true,
                children: () => root.getTlpProfileItems()
            },
            {
                name: "Game Mode",
                desc: "Disable compositor blur & animations for max FPS",
                icon: "gamepad",
                isToggle: true,
                active: () => GameMode.enabled,
                hasSubactions: false,
                keepOpen: true,
                action: () => {
                    GameMode.enabled = !GameMode.enabled;
                }
            },
            {
                name: "Window Transparency / Blur",
                desc: "Toggle active window opacity (Transparent vs 100% Solid)",
                icon: "opacity",
                hasSubactions: false,
                keepOpen: false,
                action: () => {
                    Quickshell.execDetached(["/home/darshan/.local/bin/hypr-window-transparency-toggle"]);
                }
            },
            {
                name: "Microphone Mute",
                desc: "Toggle input microphone state",
                icon: Audio.sourceMuted ? "mic_off" : "mic",
                isToggle: true,
                active: () => !Audio.sourceMuted,
                badge: () => Audio.sourceMuted ? "Muted" : "Live",
                hasSubactions: false,
                keepOpen: true,
                action: () => {
                    const audio = Audio.source?.audio;
                    if (audio)
                        audio.muted = !audio.muted;
                }
            },
            {
                name: "Audio Mute",
                desc: "Toggle master speaker mute state",
                icon: Audio.muted ? "volume_off" : "volume_up",
                isToggle: true,
                active: () => !Audio.muted,
                badge: () => Audio.muted ? "Muted" : `${Math.round(Audio.volume * 100)}%`,
                hasSubactions: false,
                keepOpen: true,
                action: () => {
                    const audio = Audio.sink?.audio;
                    if (audio)
                        audio.muted = !audio.muted;
                }
            }
        ];
    }

    // Material 3 Color Schemes Submenu
    function getSchemeItems(): var {
        const schemesList = [
            { id: "dynamic", flavour: "hard", name: "Dynamic Wall", desc: "Material You adaptive colors sampled from current wallpaper", icon: "auto_awesome" },
            { id: "caelestia", flavour: "default", name: "Caelestia (Teal)", desc: "Signature cyan / turquoise aesthetic", icon: "palette" },
            { id: "catppuccin", flavour: "mocha", name: "Catppuccin Mocha", desc: "Soothing pastel dark palette", icon: "coffee" },
            { id: "tokyonight", flavour: "default", name: "Tokyo Night", desc: "Clean modern deep indigo and neon theme", icon: "nightlight" },
            { id: "nord", flavour: "default", name: "Nord", desc: "Arctic, north-bluish clean palette", icon: "ac_unit" },
            { id: "rosepine", flavour: "main", name: "Rosé Pine", desc: "Warm pine, bougainvillea, and soft rose hues", icon: "local_florist" },
            { id: "dracula", flavour: "default", name: "Dracula", desc: "Dark theme with vibrant violet and pink accents", icon: "dark_mode" },
            { id: "gruvbox", flavour: "dark", name: "Gruvbox Dark", desc: "Retro groove warm earthy tones", icon: "contrast" },
            { id: "everforest", flavour: "dark", name: "Everforest (Emerald)", desc: "Natural green forest tones with high comfort", icon: "forest" },
            { id: "onedark", flavour: "default", name: "One Dark", desc: "Iconic Atom inspired developer theme", icon: "code" }
        ];

        return schemesList.map(s => ({
            name: s.name,
            desc: s.desc,
            icon: s.icon,
            isToggle: true,
            active: () => Colours.scheme === s.id,
            badge: () => Colours.scheme === s.id ? "Active" : "",
            hasSubactions: false,
            keepOpen: true,
            action: () => {
                Quickshell.execDetached(["caelestia", "scheme", "set", "-n", s.id, "-f", s.flavour]);
            }
        }));
    }


    // Font scale tracking via gsettings
    property real fontScale: 1.0

    Process {
        id: getFontScaleProc
        command: ["gsettings", "get", "org.gnome.desktop.interface", "text-scaling-factor"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const val = parseFloat(text.trim());
                if (!isNaN(val) && val > 0)
                    root.fontScale = val;
            }
        }
    }

    function checkFontScale(): void {
        getFontScaleProc.running = true;
    }

    function setFontScale(scale: real): void {
        root.fontScale = scale;
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "text-scaling-factor", String(scale)]);
    }

    // Font Styles Submenu
    function getFontItems(): var {
        return [
            {
                name: "Compact / Small Text (85%)",
                desc: "Higher information density across desktop and applications",
                icon: "format_size",
                isToggle: true,
                active: () => Math.abs(root.fontScale - 0.85) < 0.05,
                badge: () => Math.abs(root.fontScale - 0.85) < 0.05 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => root.setFontScale(0.85)
            },
            {
                name: "Standard Text (100%)",
                desc: "Default balanced typography scale",
                icon: "text_fields",
                isToggle: true,
                active: () => Math.abs(root.fontScale - 1.0) < 0.05,
                badge: () => Math.abs(root.fontScale - 1.0) < 0.05 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => root.setFontScale(1.0)
            },
            {
                name: "Medium Text (115%)",
                desc: "Comfortable reading size for higher resolution screens",
                icon: "format_size",
                isToggle: true,
                active: () => Math.abs(root.fontScale - 1.15) < 0.05,
                badge: () => Math.abs(root.fontScale - 1.15) < 0.05 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => root.setFontScale(1.15)
            },
            {
                name: "Large Text (125%)",
                desc: "Accessibility enlargement for improved legibility",
                icon: "text_increase",
                isToggle: true,
                active: () => Math.abs(root.fontScale - 1.25) < 0.05,
                badge: () => Math.abs(root.fontScale - 1.25) < 0.05 ? "Active" : "",
                hasSubactions: false,
                keepOpen: true,
                action: () => root.setFontScale(1.25)
            }
        ];
    }

    // Style & Appearance Submenu Items
    function getStyleItems(): var {
        return [
            {
                name: "Wallpapers",
                desc: "Interactive visual wallpaper browser with live desktop preview",
                icon: "wallpaper",
                hasSubactions: false,
                keepOpen: false,
                action: () => {
                    const prefix = GlobalConfig.launcher.actionPrefix || ">";
                    root.search.text = `${prefix}wallpaper `;
                }
            },
            {
                name: "Theme Mode (Dark / Light)",
                desc: "Toggle between Dark and Light palette mode",
                icon: Colours.light ? "light_mode" : "dark_mode",
                isToggle: true,
                active: () => !Colours.light,
                badge: () => Colours.light ? "Light" : "Dark",
                hasSubactions: false,
                keepOpen: true,
                action: () => {
                    Colours.setMode(Colours.light ? "dark" : "light");
                }
            },
            {
                name: "Color Schemes",
                desc: "Choose from Material 3 preset themes and palettes",
                icon: "palette",
                badge: () => Colours.scheme ?? "dynamic",
                hasSubactions: true,
                children: () => root.getSchemeItems()
            },
            {
                name: "Font & Typography Scale",
                desc: "Adjust system-wide font size and reading comfort",
                icon: "format_size",
                badge: () => `${Math.round(root.fontScale * 100)}%`,
                hasSubactions: true,
                children: () => root.getFontItems()
            }
        ];
    }


    // Tools & Diagnostics Submenu Items
    function getToolsItems(): var {
        return [
            {
                name: "Unlock Pacman (Remove db.lck)",
                desc: "Fix 'Pacman is currently in use' error when no update is running",
                icon: "lock_open",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached([
                        "/home/darshan/.local/bin/caelestia-presentation-terminal",
                        "Unlock Pacman Database",
                        "/home/darshan/.local/bin/unlock-pacman"
                    ]);
                }
            },
            {
                name: "Clean Package Cache",
                desc: "Remove old cached packages to reclaim disk space (paru -Sc)",
                icon: "cleaning_services",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached([
                        "/home/darshan/.local/bin/caelestia-presentation-terminal",
                        "Clean Package Cache",
                        "paru -Sc --noconfirm"
                    ]);
                }
            },
            {
                name: "Close All Windows",
                desc: "Safely terminate all open application windows",
                icon: "close_fullscreen",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["/home/darshan/.config/hypr/scripts/close-all-windows.sh"]);
                }
            },
            {
                name: "Cycle Audio Output",
                desc: `Current output: ${Audio.sink?.description || "Default Sink"}`,
                icon: "headphones",
                badge: "Cycle",
                hasSubactions: false,
                keepOpen: true,
                action: () => Audio.cycleNextAudioOutput()
            },
            {
                name: "System Monitor (btop)",
                desc: "Resource usage, CPU, RAM, disks, and processes",
                icon: "monitoring",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["/home/darshan/.local/bin/btop-launcher"]);
                }
            },
            {
                name: "Disk Usage Analyzer (gdu)",
                desc: "Analyze disk storage, large directories, and mount points",
                icon: "hard_drive",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["/home/darshan/.local/bin/disk-launcher"]);
                }
            },
            {
                name: "Docker Monitor (lazydocker)",
                desc: "Manage containers, images, volumes, and logs",
                icon: "deployed_code",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["/home/darshan/.local/bin/docker-launcher"]);
                }
            },
            {
                name: "Bluetooth Manager (bluetui)",
                desc: "Pair and connect Bluetooth peripherals",
                icon: "bluetooth",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["/home/darshan/.local/bin/bluetooth-launcher"]);
                }
            },
            {
                name: "Lock Screen",
                desc: "Lock the desktop with Caelestia Lock",
                icon: "lock",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["caelestia", "shell", "lock", "lock"]);
                }
            },
            {
                name: "Suspend / Sleep",
                desc: "Put computer into low-power sleep mode",
                icon: "bedtime",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["systemctl", "suspend"]);
                }
            },
            {
                name: "Reboot System",
                desc: "Restart the operating system",
                icon: "restart_alt",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["systemctl", "reboot"]);
                }
            },
            {
                name: "Power Off",
                desc: "Safely shut down the computer",
                icon: "power_settings_new",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached(["systemctl", "poweroff"]);
                }
            }
        ];
    }


    // Safe Math expression evaluator
    function evaluateMath(expr: string): var {
        const sanitized = expr.replace(/\^/g, "**").trim();
        // Only allow digits, math operators, decimal, parens, and Math functions
        if (!/^[0-9+\-*\/().\s%**]+$/.test(sanitized))
            return null;
        try {
            const res = Function(`"use strict"; return (${sanitized})`)();
            if (typeof res === "number" && !isNaN(res) && isFinite(res)) {
                return res;
            }
        } catch (e) {}
        return null;
    }


    // Pending system updates counter
    property int pendingUpdatesCount: 0

    Process {
        id: checkUpdatesProc
        command: ["sh", "-c", "paru -Qu 2>/dev/null | wc -l"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const count = parseInt(text.trim());
                if (!isNaN(count))
                    root.pendingUpdatesCount = count;
            }
        }
    }

    function checkPendingUpdates(): void {
        if (!checkUpdatesProc.running)
            checkUpdatesProc.running = true;
    }

    // Update Submenu Items
    function getUpdateItems(): var {
        return [
            {
                name: "Full System Upgrade",
                desc: "Upgrade all official repositories and AUR packages (paru -Syu)",
                icon: "system_update_alt",
                badge: root.pendingUpdatesCount > 0 ? `${root.pendingUpdatesCount} Pending` : "Up to date",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached([
                        "/home/darshan/.local/bin/caelestia-presentation-terminal",
                        "Full System Upgrade",
                        "paru -Syu"
                    ]);
                }
            },
            {
                name: "Upgrade AUR Packages Only",
                desc: "Check and upgrade packages from the Arch User Repository (paru -Sua)",
                icon: "cloud_download",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached([
                        "/home/darshan/.local/bin/caelestia-presentation-terminal",
                        "AUR Packages Upgrade",
                        "paru -Sua"
                    ]);
                }
            },
            {
                name: "Flatpak Application Updates",
                desc: "Update all installed Flatpak runtime runtimes and applications",
                icon: "deployed_code_update",
                hasSubactions: false,
                action: function() {
                    root.screenState.customlauncher = false;
                    Quickshell.execDetached([
                        "/home/darshan/.local/bin/caelestia-presentation-terminal",
                        "Flatpak Application Updates",
                        "flatpak update"
                    ]);
                }
            },
            {
                name: "Refresh Update Counts",
                desc: "Query repositories again for newly published packages",
                icon: "refresh",
                badge: "Check",
                hasSubactions: false,
                keepOpen: true,
                action: () => root.checkPendingUpdates()
            }
        ];
    }

    // Dynamic Tree Hierarchy
    readonly property var rootEntries: [
        {
            name: "Toggle",
            desc: "Toggle desktop settings, power profiles, and system states",
            icon: "toggle_on",
            hasSubactions: true,
            children: () => root.getToggleItems()
        },
        {
            name: "Style",
            desc: "Customise desktop theme, wallpapers, and appearance",
            icon: "palette",
            hasSubactions: true,
            children: () => root.getStyleItems()
        },
        {
            name: "Tools & Diagnostics",
            desc: "System maintenance, disk cleaner, task monitors, and power actions",
            icon: "build_circle",
            hasSubactions: true,
            children: () => root.getToolsItems()
        },
        {
            name: "Install",
            desc: "Install web browsers, developer tools, media, and utilities",
            icon: "download",
            hasSubactions: true,
            children: function() {
                return [
                    {
                        name: "Web Browsers",
                        desc: "Google Chrome, Zen Browser, Brave, Firefox, Edge, Vivaldi",
                        icon: "public",
                        hasSubactions: true,
                        children: () => root.filterUninstalled(root.browsersDb)
                    },
                    {
                        name: "Code & Dev Tools",
                        desc: "VS Code, Cursor AI, Zed, Neovim, Docker, Postman",
                        icon: "code",
                        hasSubactions: true,
                        children: () => root.filterUninstalled(root.devToolsDb)
                    },
                    {
                        name: "Terminal Emulators",
                        desc: "WezTerm, Kitty, Alacritty, Foot, Ghostty",
                        icon: "terminal",
                        hasSubactions: true,
                        children: () => root.filterUninstalled(root.terminalsDb)
                    },
                    {
                        name: "Media & Communication",
                        desc: "Spotify, Vesktop (Discord), Telegram, Obsidian, VLC",
                        icon: "forum",
                        hasSubactions: true,
                        children: () => root.filterUninstalled(root.mediaDb)
                    },
                    {
                        name: "System Utilities",
                        desc: "Btop, Fastfetch, Lazygit, Fzf",
                        icon: "build",
                        hasSubactions: true,
                        children: () => root.filterUninstalled(root.sysUtilsDb)
                    }
                ];
            }
        },
        {
            name: "Remove",
            desc: "Uninstall applications, tools, and system packages",
            icon: "delete",
            hasSubactions: true,
            children: function() {
                return [
                    {
                        name: "Web Browsers",
                        desc: "Uninstall currently installed browsers",
                        icon: "public",
                        hasSubactions: true,
                        children: () => root.filterInstalled(root.browsersDb)
                    },
                    {
                        name: "Code & Dev Tools",
                        desc: "Uninstall installed IDEs, code editors, and developer tools",
                        icon: "code",
                        hasSubactions: true,
                        children: () => root.filterInstalled(root.devToolsDb)
                    },
                    {
                        name: "Terminal Emulators",
                        desc: "Uninstall installed terminal emulators",
                        icon: "terminal",
                        hasSubactions: true,
                        children: () => root.filterInstalled(root.terminalsDb)
                    },
                    {
                        name: "Media & Communication",
                        desc: "Uninstall installed media players and chat clients",
                        icon: "forum",
                        hasSubactions: true,
                        children: () => root.filterInstalled(root.mediaDb)
                    },
                    {
                        name: "System Utilities",
                        desc: "Uninstall installed system monitoring and CLI utilities",
                        icon: "build",
                        hasSubactions: true,
                        children: () => root.filterInstalled(root.sysUtilsDb)
                    }
                ];
            }
        },
        {
            name: "Update",
            desc: root.pendingUpdatesCount > 0 ? `${root.pendingUpdatesCount} package updates available` : "All system packages are up to date",
            icon: "system_update_alt",
            badge: () => root.pendingUpdatesCount > 0 ? `${root.pendingUpdatesCount} New` : "Clean",
            hasSubactions: true,
            children: () => root.getUpdateItems()
        }
    ]

    // Recursive Flattener for Global Search
    function collectAllItems(itemList: var, parentTrail: string): var {
        let results = [];
        for (const item of itemList) {
            const currentTrail = parentTrail ? `${parentTrail} > ${item.name}` : item.name;
            const hasSubs = Boolean(item.hasSubactions === true || item.children !== undefined);

            if (hasSubs) {
                // If this category item has children, recurse into them
                const children = typeof item.children === "function" ? item.children() : (item.children || []);
                results = results.concat(collectAllItems(children, currentTrail));
            } else {
                // Leaf actionable item
                results.push({
                    name: item.name,
                    desc: parentTrail ? `[${parentTrail}] ${item.desc ?? ""}` : item.desc,
                    icon: item.icon,
                    isToggle: item.isToggle,
                    active: item.active,
                    badge: item.badge,
                    hasSubactions: false,
                    keepOpen: item.keepOpen,
                    action: item.action
                });
            }
        }
        return results;
    }

    // Current items based on navigation stack
    function currentLevelItems(): var {
        if (root.navStack.length === 0)
            return root.rootEntries;

        const current = root.navStack[root.navStack.length - 1];
        if (typeof current.children === "function")
            return current.children();
        return current.children || [];
    }

    // Drill down into child subaction
    function drillDown(item: var): void {
        const stackCopy = root.navStack.slice();
        stackCopy.push(item);
        root.navStack = stackCopy;
        root.search.text = "";
        root.displayText = "";
        root.currentIndex = 0;
    }

    // Jump to specific breadcrumb level
    function jumpToNav(index: int): void {
        if (index < root.navStack.length) {
            root.navStack = root.navStack.slice(0, index + 1);
            root.search.text = "";
            root.displayText = "";
            root.currentIndex = 0;
        }
    }

    // Step back one level
    function goBack(): bool {
        if (root.search.text.length > 0) {
            root.search.text = "";
            root.displayText = "";
            return true;
        }

        if (root.navStack.length > 0) {
            const stackCopy = root.navStack.slice();
            stackCopy.pop();
            root.navStack = stackCopy;
            root.search.text = "";
            root.displayText = "";
            root.currentIndex = 0;
            return true;
        }

        return false;
    }

    // Reset navigation stack to root
    function resetNav(): void {
        root.navStack = [];
        root.search.text = "";
        root.displayText = "";
        root.currentIndex = 0;
    }

    function resultsForText(text: string): var {
        const q = (text || "").toLowerCase().trim();

        // Global Search Fallback: If at root and user types a query, search globally!
        let items = (root.navStack.length === 0 && q.length > 0)
            ? root.collectAllItems(root.rootEntries, "")
            : root.currentLevelItems();

        if (q.length > 0) {
            items = items.filter(item => {
                const nameMatch = item.name && item.name.toLowerCase().includes(q);
                const descMatch = item.desc && item.desc.toLowerCase().includes(q);
                return nameMatch || descMatch;
            });

            // Inline Calculator: Check if expression evaluates to a valid number
            const mathVal = root.evaluateMath(text);
            if (mathVal !== null) {
                const formatted = Number.isInteger(mathVal) ? String(mathVal) : Number(mathVal.toFixed(6)).toString();
                items.unshift({
                    name: `= ${formatted}`,
                    desc: `Calculation result for "${text}" (Click to copy)`,
                    icon: "calculate",
                    badge: "Result",
                    hasSubactions: false,
                    keepOpen: false,
                    action: function() {
                        Quickshell.execDetached(["sh", "-c", `printf "%s" "${formatted}" | wl-copy`]);
                        root.screenState.customlauncher = false;
                    }
                });
            }
        }

        return items;
    }

    model: ScriptModel {
        values: root.resultsForText(root.displayText)
        onValuesChanged: {
            if (root.currentIndex >= count)
                root.currentIndex = Math.max(0, count - 1);
        }
    }

    spacing: Tokens.spacing.small
    orientation: Qt.Vertical
    implicitHeight: (Tokens.sizes.launcher.itemHeight + spacing) * Math.min(Config.launcher.maxShown, Math.max(1, count)) - spacing

    preferredHighlightBegin: 0
    preferredHighlightEnd: height
    highlightRangeMode: ListView.ApplyRange

    highlightFollowsCurrentItem: false
    highlight: StyledRect {
        radius: Tokens.rounding.large
        color: Colours.palette.m3onSurface
        opacity: 0.12

        y: root.currentItem?.y ?? 0
        implicitWidth: root.width
        implicitHeight: root.currentItem?.implicitHeight ?? 0

        Behavior on y {
            Anim {}
        }
    }

    delegate: CustomHubItem {
        screenState: root.screenState
        list: root
    }

    StyledScrollBar.vertical: StyledScrollBar {
        flickable: root
    }

    Component.onCompleted: {
        displayText = search.text;
        checkInstalled();
        checkFontScale();
        checkPendingUpdates();
    }

    Connections {
        function onTextChanged() {
            root.displayText = root.search.text;
        }

        target: root.search
    }

    Connections {
        function onCustomlauncherChanged() {
            if (root.screenState.customlauncher) {
                root.checkInstalled();
        checkFontScale();
        checkPendingUpdates();
                root.resetNav();
            }
        }

        target: root.screenState
    }
}
