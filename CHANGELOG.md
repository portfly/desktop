# Changelog

## 1.0.18

- The header is lower, and lower still in full screen, so more of your work fits on the screen.
- Buttons, tabs and filters in the header and toolbars are smaller and share one style.

## 1.0.17

- Your sign-in is now kept encrypted in the system keychain: Windows protected storage, macOS Keychain, or the GNOME/KDE keyring on Linux. You stay signed in after the update.
- A copied sign-in no longer works on another computer: every request is signed with a key that stays on this device.
- The first time `portfly` runs on macOS, the system asks to let it use the Portfly keychain item. Choose "Always Allow".

## 1.0.16

- `portfly upgrade` installs the latest version from the terminal, and `portfly version` tells you when a new one is out.
- Manage ports from the terminal: create and change a port, invite people, answer join requests, invites and job offers.
- `portfly chat <port> --follow` keeps showing new messages; with `--json` each message is one line for bots and scripts.
- Press Tab to complete commands and options. On Linux it works in bash, zsh and fish right away; elsewhere see `portfly completion --help`.

## 1.0.15

- Portfly now works from the terminal. Type `portfly help` to see the commands: your tasks, ports, timer, time reports, chat and notifications. Add `--json` to use the output in scripts and other programs.
- `portfly` with no command still opens the app.
- On Windows the command works in CMD and PowerShell after installing. Open a new terminal window first.
- On macOS, link the command once: `sudo ln -sf /Applications/Portfly.app/Contents/Resources/bin/portfly /usr/local/bin/portfly`.

## 1.0.14

- On Windows, typing `portfly` in CMD or PowerShell opens Portfly. Open a new terminal window after installing.
- The program has one name everywhere: `portfly`. The old `portfly_app` command and folder are gone.

## 1.0.13

- The update button is now a small icon next to full screen. Point at it to see "Upgrade", click to install.
- Settings are shorter: the language is picked from one dropdown, and the app version is shown at the very end.
- The verified and Premium marks look like on the website: a blue seal next to your name and a briefcase on the Premium label.

## 1.0.12

- New versions show up sooner: Portfly checks every hour, and right away when you come back to the window if the last check was more than 15 minutes ago.

## 1.0.11

- Updates now come only through the Install button at the top. On Windows the separate update window no longer pops up, and on macOS updates are no longer checked in the background with their own window.
- Downloaded update files are removed after installing.
- While an update downloads without a known size, the button says "Downloading…" instead of staying at 0%.

## 1.0.10

- When a new version is out, an Install button appears next to the full-screen button. One click downloads and installs it, and Portfly opens again. In a narrow window only the icon shows.
- Portfly now opens by itself when the computer starts, quietly in the tray. You can turn this off in Settings → On this computer.
- The tray icon is now a single-color briefcase, like other apps in the panel: white on a dark panel, dark on a light one.
- Smaller rounded corners on the window on Linux.

## 1.0.9

- Right-click menus open exactly where you clicked, not lower down the screen.
- A softer, slightly blue background in the light theme.
- On Ubuntu, App Center now shows Portfly with its icon, publisher and an Open button.

## 1.0.8

- The program is now called `portfly`: `portfly.exe` on Windows, `/usr/bin/portfly` on Linux. The old `portfly_app` command still works on Linux.
- On Windows your data now lives in `%APPDATA%\Portfly`. It moves there by itself the first time 1.0.8 opens, and you stay signed in.
- Opening Portfly when the computer starts keeps working after the update, and a taskbar pin on Windows keeps pointing to Portfly.

## 1.0.7

- Reply to a chat message: the quote shows above your message, and clicking it jumps to the original.
- Point at a message to see Reply and Delete next to it.
- Attach, message and status menus now open as small menus next to where you clicked, not as a large window in the middle of the screen.
- Portfly stays a desktop app at every window size: the top bar, the Board and the chat list next to the conversation never switch to a phone layout. The window can be made as small as 760×560.

## 1.0.6

- The timer panel now looks like frosted glass: the time and task stay easy to read while you can still see what is behind it.
- On Linux with Wayland the timer panel now really stays on top of other windows.

## 1.0.5

- While your timer runs, a small clock stays on top of other windows. It is faint until you point at it, can be moved anywhere and resized, and lists your open tasks so you can switch with one click. Turn it off in Settings → On this computer.

## 1.0.4

- On Windows and macOS, notifications are now Portfly's own cards in the corner of the screen, with the sender's photo. They need no permission.
- A card waits while the mouse is over it or you are away from the computer. Click it to open the chat or task, or close it with ×.

## 1.0.3

- Notifications now pop up while Portfly is in front too. Only the chat you have open stays quiet.
- A chat you left for another tab no longer marks new messages as read.
- Notifications keep coming after the computer wakes up or changes network.
- The app icon has clean edges: the dark line around its corners is gone.
- On Windows the icon is sharp at every size.

## 1.0.2

- Add professions and skills to a port, when you create it or later in its settings.
- The port page shows which professions and skills the port is looking for.

## 1.0.1

- Portfly stays by the clock: closing the window keeps it running, a red dot shows that something is unread, and the menu quits it completely.
- New messages, tasks and requests pop up on the screen with a sound when Portfly is not in front. Click one to open it.
- The app tells you when a new version is out.
- Settings → On this computer: choose notifications, what closing does, and whether Portfly opens when the computer starts.
- The Messages tab shows a dot while a chat has unread messages.
- Starting Portfly again brings back the window that is already open.

## 1.0.0

- First release of Portfly for Windows, macOS and Linux.
- Run your ports: tasks, backlog, documents and team in one place.
- Track time on tasks, attach images by choosing files or pasting with Ctrl+V.
- Talk to your team in port chats.
- 10 languages, light and dark themes.
