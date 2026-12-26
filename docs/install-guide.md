# Build and install Routing, step by step

This guide is for anyone who has never built a program from its source code. You will type a few
commands, wait while your computer builds SolidCraft with the **Routing** tab, install it, and then
add the CAMCarve plugins. Copy each command exactly; you don't need to understand it.

![SolidCraft with the Routing tab open, showing a sign cut out with a profile toolpath](images/install/routing-tab.png)

*What you will have at the end: SolidCraft with its **Routing** tab (ringed), ready to make
toolpaths and G-code.*

> [!WARNING]
> **This is CAMCarve's copy of SolidCraft, not a SolidCraft release.** SolidCraft's maintainers
> have not reviewed it. It still carries SolidCraft's name, so:
> - **Report problems in [Routing's issues](https://github.com/CAMCarve/routing/issues)**, not with
>   the app's **Report a bug** button, which goes to SolidCraft's maintainers.
> - On a Mac, installing it replaces an installed SolidCraft. On every computer it shares
>   SolidCraft's settings and plugins; your designs stay where they are.
> - A copy you build yourself never offers SolidCraft's own updates.

**What you need**

| | |
|---|---|
| A computer | A Mac (Apple silicon or Intel), Windows 10 or 11, or Linux |
| Free disk space | About **25 GB** while building, **45 GB** on a Mac if you do both Step 4 and Step 5. The finished app is much smaller. |
| Internet | To download the tools and the code |
| Time | About an hour the first time, most of it waiting |

## The road map

![The six steps: open a terminal, install the tools, get the code, build and try it, install the app, add the plugins](images/install/roadmap.svg)

Steps 1 to 3 differ a little between Mac, Windows and Linux. Open the part for your computer and
skip the others.

---

## Step 1: Open a terminal

A terminal is a window where you type commands. Every command in this guide goes there: paste it,
then press **Return** (Mac) or **Enter** (Windows, Linux).

![How to open a terminal on Mac, Windows and Linux](images/install/open-terminal.svg)

> [!TIP]
> Paste with **⌘ V** on a Mac, **Ctrl V** in Windows PowerShell, and **Ctrl Shift V** in most
> Linux terminals. When a command is running, wait until the terminal shows its prompt again
> (`%`, `$` or `>`) before you type the next one.

---

## Step 2: Install the tools

You need three things: **Git** (downloads the code), **Rust** (builds it) and your system's
**build tools**. You only do this once.

<details open>
<summary><b>Mac</b></summary>

1. Install Apple's command-line tools, which include Git:

   ```sh
   xcode-select --install
   ```

   A window asks to install them. Click **Install**, accept the licence and wait (5–15 minutes).
   If the terminal says they are *already installed*, go on.

2. Install Rust:

   ```sh
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

   When it asks, press **Return** to choose the default installation.

3. **Close the terminal window and open a new one**, so it finds Rust. Then check:

   ```sh
   cargo --version
   ```

   It should print a line starting `cargo 1.`. If it says *command not found*, see
   [When something goes wrong](#when-something-goes-wrong).

</details>

<details>
<summary><b>Windows</b></summary>

1. In PowerShell, install Git and the Rust installer:

   ```powershell
   winget install --id Git.Git -e
   winget install --id Rustlang.Rustup -e
   ```

   Answer **Y** if it asks to accept the source's terms.

2. Rust on Windows needs Microsoft's C++ build tools. Install them with:

   ```powershell
   winget install --id Microsoft.VisualStudio.2022.BuildTools -e --override "--quiet --wait --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
   ```

   This is a large download (a few GB) and takes a while. Windows may ask for permission: say yes.

3. **Close PowerShell and open a new one**, then check:

   ```powershell
   cargo --version
   ```

   It should print a line starting `cargo 1.`.

</details>

<details>
<summary><b>Linux</b></summary>

1. Install the build tools and Git.

   On **Ubuntu, Debian, Mint or Pop!_OS**:

   ```sh
   sudo apt update
   sudo apt install -y build-essential git curl pkg-config libdbus-1-dev libxkbcommon-x11-0 libvulkan1 mesa-vulkan-drivers
   ```

   On **Fedora**:

   ```sh
   sudo dnf install -y gcc gcc-c++ git curl pkgconf-pkg-config dbus-devel libxkbcommon-x11 vulkan-loader mesa-vulkan-drivers
   ```

   `sudo` asks for your password. Nothing shows while you type it; that is normal.

2. Install Rust:

   ```sh
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
   ```

   Press **Return** to choose the default installation.

3. **Close the terminal and open a new one**, then check:

   ```sh
   cargo --version
   ```

</details>

You don't need to pick a Rust version: the code names the one it needs, and Rust downloads it by
itself during the first build.

---

## Step 3: Get the code

This downloads Routing's code (about 1.5 GB) into a new folder called `routing-solidcraft` in your
home folder, then moves the terminal into that folder. It is the same on every computer:

```sh
cd ~
git clone -b routing-v0.1.0 https://github.com/CAMCarve/routing-solidcraft.git
cd routing-solidcraft
```

> [!NOTE]
> `routing-v0.1.0` is the tested release. The
> [latest release page](https://github.com/CAMCarve/routing/releases/latest) names the newest one:
> use its tag in place of `routing-v0.1.0`. To get the newest fixes before they are released, use
> `routing` instead. It is the branch the work happens on, so it is less tested.

**Every command from here on runs inside this folder.** If you close the terminal, open a new one
and type `cd ~/routing-solidcraft` first.

---

## Step 4: Build it and try it

```sh
cargo run --release -p solidcraft
```

This builds SolidCraft with Routing, then opens it. The first build is the long part:

![What the terminal shows while it builds: many Compiling lines for 20 to 60 minutes, then Finished and Running, and then SolidCraft opens](images/install/build-output.svg)

- Let it run. Your computer's fans may get loud, and other programs may feel slow. Keep the
  computer awake and plugged in.
- Lines that say `warning` are not a problem. Only an **`error`** at the end means the build
  stopped: see [When something goes wrong](#when-something-goes-wrong).
- When SolidCraft opens, click the **Routing** tab at the top. If you see it, the build worked.

You can use SolidCraft like this, started from the terminal. To start it the same way again later
(it takes seconds now):

```sh
cd ~/routing-solidcraft
cargo run --release -p solidcraft
```

Step 5 makes it a normal app, which you start like any other.

---

## Step 5: Install it as an app

<details open>
<summary><b>Mac</b></summary>

Close SolidCraft, then make a disk image (DMG). On an **Apple silicon** Mac (M1, M2, M3 and later):

```sh
bash packaging/macos/package.sh --arch aarch64
```

On an **Intel** Mac, use `--arch x86_64` instead. (Not sure which you have? Open the Apple menu ›
**About This Mac**: it says *Chip Apple M…* or *Processor Intel*.)

This builds SolidCraft again, in the form a Mac app needs, so expect another long wait and about
20 GB more disk space. (If you know you want the app, you can skip Step 4 on a Mac and run this
instead. Short of space? Run `cargo clean` first: it deletes Step 4's build files.) When it ends
with `==> done`:

![Installing on a Mac: make the disk image, double-click it, and drag SolidCraft onto Applications](images/install/mac-install.svg)

1. Open the folder with the disk image:

   ```sh
   open dist/release
   ```

2. Double-click the `.dmg` file (`solidcraft-0.69.0-macos-aarch64.dmg` or similar).
3. Drag **SolidCraft** onto **Applications**. If it asks, choose **Replace**.
4. Eject the disk image, then start SolidCraft from Launchpad or the Applications folder.

</details>

<details>
<summary><b>Windows</b></summary>

The build from Step 4 is already a working program:
`routing-solidcraft\target\release\solidcraft.exe` in your home folder.

1. Open that folder in File Explorer:

   ```powershell
   explorer target\release
   ```

2. Right-click **solidcraft.exe**, then **Send to** › **Desktop (create shortcut)**. (On Windows
   11, **Send to** is under **Show more options**.)
3. Start SolidCraft from that shortcut. You can also drag the shortcut onto the Start menu or the
   taskbar.

Keep the `routing-solidcraft` folder: the shortcut points into it.

</details>

<details>
<summary><b>Linux</b></summary>

Copy the program into your own programs folder:

```sh
install -Dm755 target/release/solidcraft ~/.local/bin/solidcraft
```

Then type `solidcraft` in a terminal to start it. (If it says *command not found*, log out and back
in once: most systems add `~/.local/bin` to the search path when it exists.)

To start it from your apps menu as well, add a menu entry:

```sh
mkdir -p ~/.local/share/applications
printf '[Desktop Entry]\nType=Application\nName=SolidCraft (Routing)\nExec=%s\nTerminal=false\nCategories=Graphics;Engineering;\n' "$HOME/.local/bin/solidcraft" > ~/.local/share/applications/solidcraft-routing.desktop
```

**SolidCraft (Routing)** then appears with your other apps.

</details>

---

## Step 6: Add the plugins

The Routing tab works with no plugins. Four CAMCarve plugins add design tools that write their own
toolpaths into the Routing job:

| Plugin | What it makes | Type this in step c |
|---|---|---|
| **Lightbox Frame** | A lightbox frame's boards with their joints and panel slots | `CAMCarve/lightbox` |
| **Cabinet Door** | One-piece MDF cabinet doors with frames, panels and fluting | `CAMCarve/cabinet-door` |
| **Euro Hinge** | Cabinet doors with Euro hinge cup pockets and screw holes | `CAMCarve/euro-hinge` |
| **Surfacing** | Flattening passes for a spoilboard or a slab | `CAMCarve/surfacing` |

Install them one at a time, from inside SolidCraft:

**a. Open Preferences** with the gear button at the top right of the window (or press **Ctrl ,**,
or **⌘ ,** on a Mac):

![The gear button at the top right of SolidCraft's window](images/install/open-preferences.png)

**b. Choose ① Plugins**, then **② Install from URL…**:

![Preferences, Plugins page: 1 Plugins, 2 Install from URL](images/install/prefs-plugins.png)

**c. Type the plugin's name from the table ①**, then click **② Review package**:

![The Install from URL box with CAMCarve/lightbox typed in, and the Review package button](images/install/install-from-url.png)

**d. Read what it asks for, then click Install.** The orange line *Not in the Workshop, not
reviewed* is normal: the CAMCarve plugins come from GitHub, not from SolidCraft's plugin
Workshop. Check that the second line names **github.com/CAMCarve/…**.

![The Install plugin review screen for CAMCarve Lightbox Frame 0.7.0, with the Install button ringed](images/install/install-review.png)

**e. Repeat b to d** for each plugin you want. They are listed under **Installed**. *Approved for
nothing yet* under each one is normal: that line lists extra access, such as folders, and these
plugins ask for none.

![Preferences, Plugins page with four CAMCarve plugins installed](images/install/plugins-installed.png)

Click **OK** to close Preferences.

> [!TIP]
> **Offline, or Install from URL refused?** Download the plugin's `.zip` from its releases page
> ([Lightbox Frame](https://github.com/CAMCarve/lightbox/releases/latest),
> [Cabinet Door](https://github.com/CAMCarve/cabinet-door/releases/latest),
> [Euro Hinge](https://github.com/CAMCarve/euro-hinge/releases/latest),
> [Surfacing](https://github.com/CAMCarve/surfacing/releases/latest)), then use **Install plugin…**
> (beside Install from URL…) and choose the `.zip`. Don't unzip it first.

---

## Check that it all worked

Open the **Routing** tab. The plugins have their own buttons at its right end:

![The Routing tab's ribbon, with the Cabinet Door, Euro Hinge, Lightbox Frame and Surfacing buttons ringed](images/install/plugin-buttons.png)

To start your first job, click **① Job Setup** and enter the size of your board **②**:

![Job Setup open on the Routing tab: 1 the Job Setup button, 2 the form with the board's width, height and thickness](images/install/job-setup.png)

Then follow the user guide's
[first router job](https://github.com/CAMCarve/routing-solidcraft/blob/routing/docs/book/src/guide/routing-first-router-job.md)
from sketch to G-code. The [Routing guide](https://github.com/CAMCarve/routing-solidcraft/blob/routing/docs/book/src/guide/routing.md)
covers every toolpath.

> [!CAUTION]
> Feeds, speeds and depths are starting points. Check every new job on scrap material first, and
> watch the machine while it cuts.

---

## Updating later

When a new release comes out, open a terminal and type, with the new tag from the
[latest release page](https://github.com/CAMCarve/routing/releases/latest) in place of
`routing-v0.1.0`:

```sh
cd ~/routing-solidcraft
git fetch --tags
git checkout routing-v0.1.0
cargo run --release -p solidcraft
```

On the `routing` branch, use `git pull` in place of the two middle lines. Then repeat
[Step 5](#step-5-install-it-as-an-app). Updates build much faster than the first time.

To update a plugin, install it again from its URL (Step 6): the newer version replaces the old one.

---

## When something goes wrong

| What you see | What to do |
|---|---|
| `command not found: cargo` or `cargo is not recognized` | Close the terminal and open a new one. Still there? Run the Rust installer again (Step 2). |
| `rustup could not choose a version of cargo to run` | Run `rustup default stable`, then try again. |
| `xcrun: error: invalid active developer path` (Mac) | The command-line tools are missing: run `xcode-select --install`. |
| `linker 'link.exe' not found` (Windows) | The C++ build tools are missing: run Step 2's third `winget` command. |
| `The system library 'dbus-1' … was not found` (Linux) | Install `libdbus-1-dev` (Ubuntu, Debian) or `dbus-devel` (Fedora). |
| `No space left on device` | Free some disk space. `cargo clean` deletes the build files (20 GB or more); the next build starts again from the beginning. |
| `fatal: destination path 'routing-solidcraft' already exists` | You already have the code. Type `cd ~/routing-solidcraft` and go on from Step 4. |
| The build stopped with a red `error` | Copy the last 30 lines and [open an issue](https://github.com/CAMCarve/routing/issues/new) with them, and say which computer you use. |
| *"SolidCraft" can't be opened* (Mac) | Open **System Settings › Privacy & Security**, scroll down and click **Open Anyway**. |
| No **Routing** tab | You opened another SolidCraft. Start the one you built (Step 4 or 5). |
| A plugin's button is missing | In **Preferences › Plugins**, check its switch is on. |

Still stuck? Ask in [Routing's issues](https://github.com/CAMCarve/routing/issues).
