# Photo Carousel Widget for macOS

A custom macOS widget that cycles through your selected photos like a carousel. Pick your photos, set the rotation speed, add the widget to your desktop, and enjoy.

## Features

- **Photo Selection**: Pick up to 50 photos from your library
- **Custom Interval**: Choose how fast the carousel rotates (5 sec to 1 hour)
- **Multiple Widget Sizes**: Small, Medium, and Large
- **Photo Counter**: Shows current/total in the corner
- **Auto Cycle**: Photos loop continuously

## Requirements

- macOS 14.0+ (Sonoma or later)
- Xcode 15.0+
- Apple Silicon Mac (M1/M2/M3/M4)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (to generate the Xcode project)

## Setup on Mac

### Step 1: Clone the repo

```bash
git clone https://github.com/YOUR_USERNAME/PhotoCarousel.git
cd PhotoCarousel
```

### Step 2: Install XcodeGen (if you don't have it)

```bash
brew install xcodegen
```

### Step 3: Generate the Xcode project

```bash
xcodegen generate
```

This creates `PhotoCarousel.xcodeproj` from the `project.yml`.

### Step 4: Open in Xcode

```bash
open PhotoCarousel.xcodeproj
```

### Step 5: Configure App Group (IMPORTANT)

Both the app and the widget need to share data through an App Group. You need to:

1. In Xcode, select the **PhotoCarousel** target → **Signing & Capabilities**
2. Click **+ Capability** → Add **App Groups**
3. Click the **+** under App Groups and create: `group.com.photocarousel.widget`
4. Repeat for the **PhotoCarouselWidget** target
5. Make sure both targets use the **same** App Group ID

### Step 6: Set your Team

1. Select **PhotoCarousel** target → **Signing & Capabilities** → Set your **Team**
2. Select **PhotoCarouselWidget** target → **Signing & Capabilities** → Set your **Team**

### Step 7: Build and Run

1. Select the **PhotoCarousel** scheme
2. Press `Cmd + R` to build and run
3. The app will open — select your photos and configure the interval

### Step 8: Add the Widget

1. Right-click on your desktop
2. Click **Edit Widgets**
3. Search for **Photo Carousel**
4. Choose your preferred size and click **Add Widget**

## How It Works

- The **main app** lets you pick photos and set the rotation interval
- Photos are stored in an App Group container shared with the widget
- The **widget** uses WidgetKit's timeline to cycle through photos
- Each timeline entry shows the next photo in the sequence
- After all photos are shown, the cycle restarts automatically

## Project Structure

```
PhotoCarousel/
├── PhotoCarousel/                  # Main app
│   ├── PhotoCarouselApp.swift      # App entry point
│   ├── ContentView.swift           # Photo picker + settings UI
│   ├── PhotoStore.swift            # Shared data storage
│   ├── UIImage+Resize.swift        # Image resizing utility
│   ├── Info.plist
│   └── PhotoCarousel.entitlements
├── PhotoCarouselWidget/            # Widget extension
│   ├── PhotoCarouselWidget.swift   # Widget + timeline provider
│   ├── PhotoStore.swift            # Shared data storage (copy)
│   ├── Info.plist
│   └── PhotoCarouselWidget.entitlements
├── project.yml                     # XcodeGen spec
├── .gitignore
└── README.md
```

## Troubleshooting

**Widget shows "Add photos" placeholder:**
- Make sure you ran the main app first and selected photos
- Check that both targets share the same App Group ID

**Build errors about signing:**
- Make sure your Apple Developer account is added in Xcode → Settings → Accounts
- Set the correct Team in both targets' Signing & Capabilities

**Widget doesn't update:**
- The widget updates on its timeline. After changing settings in the app, it may take a moment for the widget to refresh
- You can force refresh by removing and re-adding the widget
