# Ebook Reader

A simple, private EPUB reader for Windows. It is a single HTML file that runs in Microsoft Edge's app mode, so there is nothing to compile and nothing to download besides this folder. Your books never leave your computer.

![Two-page view with search open](docs/screenshot.jpg)

## Features

- **Library**: add `.epub` files with a button or by dragging them in. Covers, titles and authors are read from the book. Search and sort by title, author, recently read or recently added.
- **Shelves**: All books, Reading, Finished, To read, Favorites, plus shelves you create. Books are marked finished when you reach the last page, or by hand from the ⋯ menu.
- **Reading**: turn pages with the arrows, keyboard or mouse wheel, or switch to scrolling. Two pages side by side on wide windows. Light, sepia and dark themes; adjustable text size, font and line width.
- **Highlights and notes**: select text to highlight it in one of four colours and attach a note. Filter notes by page, chapter or whole book, and export them all as a text file.
- **Bookmarks**: mark any page and jump back to it from the Bookmarks tab.
- **Search inside the book** (Ctrl+F): every match in every chapter, with the surrounding text; click one to go there.
- **Time left in chapter**: estimated from how fast you read.
- **Backup and restore**: save your whole library (books, notes, bookmarks, shelves and reading positions) to a single `.ebrbackup` file, and merge it back in later or on another PC.
- Remembers where you stopped in every book.

## Requirements

- Windows 10 or 11
- Microsoft Edge (installed with Windows)

## Install

1. Download this repository (**Code → Download ZIP**) and unzip it.
2. Double-click **`Install.cmd`** and approve the Windows admin prompt.

This copies the app into `C:\Program Files\Ebook Reader` and adds shortcuts to the Start Menu and your desktop.

Or, from PowerShell in this folder (without `-Desktop` there is no desktop shortcut):

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Desktop
```

> If Windows blocks the script because it was downloaded, right-click the ZIP → **Properties** → tick **Unblock** before unzipping.

To try it without installing, open `index.html` in Edge or Chrome.

## Where your books are stored

The reader runs in its own Edge profile at `%LOCALAPPDATA%\Ebook Reader`. Your books, notes and reading positions are saved there, separately from your everyday browser, so clearing your normal Edge browsing data does not touch them. Use **Back up** in the library to keep a copy somewhere safe.

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

This removes the app and its shortcuts but keeps your library, so reinstalling brings everything back. Add `-RemoveLibrary` to delete your books and notes too.

## Keyboard shortcuts

| Key | Action |
| --- | --- |
| ← / → , Page Up / Page Down, Space | Previous / next page |
| Home / End | Start / end of chapter |
| Ctrl+F | Search the book |
| B | Bookmark this page |
| N | Show or hide notes |
| T | Show or hide the table of contents |
| + / − | Bigger / smaller text |
| Esc | Close a panel, or go back to the library |

## Project layout

| Path | What it is |
| --- | --- |
| `index.html` | The whole app: HTML, CSS and JavaScript, no libraries |
| `icon.ico`, `icon.png` | App icon |
| `Install.cmd`, `install.ps1` | Installer |
| `uninstall.ps1` | Uninstaller |
| `tools/make-icon.ps1` | Redraws the icon (`powershell -File tools\make-icon.ps1`) |
| `test-books/` | Two small sample books for testing |

## Development

Edit `index.html` and reload. Opening the file directly works, but for testing it is easier to serve the folder, for example:

```powershell
python -m http.server 8765 --bind 127.0.0.1
```

then visit `http://127.0.0.1:8765/` and add the books in `test-books/`.

Notes on how it works:

- EPUB files are unzipped in the browser with a small built-in ZIP reader and the native `DecompressionStream`.
- Each chapter is rendered in a shadow root with the book's own styles; scripts, iframes and forms in books are removed.
- Paged mode uses CSS columns; page turns are a `translateX` on the chapter.
- Books are stored in IndexedDB; settings, progress, notes and bookmarks in `localStorage`.
