# 💻 wallpapper / wallpapper-exif

![Build Status](https://github.com/mczachurski/wallpapper/workflows/Build/badge.svg)
[![Swift 6.4](https://img.shields.io/badge/Swift-6.4-orange.svg?style=flat)](https://www.swift.org/install/macos/)
[![Swift Package Manager](https://img.shields.io/badge/SPM-compatible-4BC51D.svg?style=flat)](https://swift.org/package-manager/)
[![Platforms OS X | Linux](https://img.shields.io/badge/Platforms-macOS%20-lightgray.svg?style=flat)](https://developer.apple.com/swift/)

![wallpaper](Images/wallpaper.png)

This is a console application for macOS 12 and later that creates the dynamic wallpapers introduced in macOS Mojave. [Here](https://www.youtube.com/watch?v=TVqfPzdsbzY) you can watch how dynamic wallpapers work. Also, you can read more about dynamic wallpapers in the following articles:

- [macOS Mojave dynamic wallpaper](https://itnext.io/macos-mojave-dynamic-wallpaper-fd26b0698223)
- [macOS Mojave dynamic wallpapers (II)](https://itnext.io/macos-mojave-dynamic-wallpapers-ii-f8b1e55c82f)
- [macOS Mojave dynamic wallpapers (III)](https://itnext.io/macos-mojave-wallpaper-iii-c747c30935c4)

## Examples

Below you can download prepared dynamic wallpapers:

- Earth view ([download](https://www.dropbox.com/s/kd2g59qswchsd0v/Earth%20View.heic?dl=0))
![earth](Images/earth-01.gif)

- Cyberpunk 2077 ([download](https://www.dropbox.com/s/54iupz5kmveh61j/cyberpunk-01.heic?dl=0))
![cyberpunk](Images/cyberpunk-01.gif)

## Build and install

Building from source requires Swift 6.4 or later and the macOS SDK from Xcode 27 or later. CI uses Swift 6.4.3.

### Homebrew

Open your terminal and run the following commands.

```bash
brew tap mczachurski/wallpapper
brew install wallpapper
```

### Manually

Open your terminal and run the following commands.

```bash
$ git clone https://github.com/mczachurski/wallpapper.git
$ cd wallpapper
$ swift build --configuration release
$ bin_path=$(swift build --configuration release --show-bin-path)
$ sudo cp "$bin_path/wallpapper" "$bin_path/wallpapper-exif" /usr/local/bin/
```

You can also use `build.sh` to build both executables and copy them to `output/`.

```bash
$ git clone https://github.com/mczachurski/wallpapper.git
$ cd wallpapper
$ ./build.sh
$ sudo cp output/wallpapper output/wallpapper-exif /usr/local/bin/
```

Now in the console you can run `wallpapper -h` and you should get a response similar to the following one.

```bash
wallpapper: [command_option] [-i jsonFile] [-e heicFile]
Command options are:
 -h            show this message and exit
 -v            show program version and exit
 -o            output file name (default is 'output.heic')
 -i            input .json file with wallpaper description
 -e            input .heic file to extract metadata
 -q            quality of the output images (default is 1.0)
```

That's all. Now you can build your own dynamic wallpapers.

### Troubleshooting

If you get an error during the Swift build portion of the install, try downloading the entire Xcode IDE (not just the tools) from the App Store. Then run 

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer 
```

and run the installation command again.

## Getting started

If you have done the above commands, now you can build a dynamic wallpaper. It's really easy. First, you have to put all your pictures into one folder and, in the same folder, create a `json` file with the pictures' descriptions. The application supports three kinds of dynamic wallpapers. 

### Solar

For a wallpaper that is based on solar coordinates, the `json` file has to have a structure like the snippet below.

```json
[
  {
    "fileName": "1.png",
    "isPrimary": true,
    "isForLight": true,
    "altitude": 27.95,
    "azimuth": 279.66
  },
  {
    "fileName": "2.png",
    "altitude": -31.05,
    "azimuth": 4.16
  },
  ...
  {
    "fileName": "16.png",
    "isForDark": true,
    "altitude": -28.63,
    "azimuth": 340.41
  }
]
```

Properties:

- `fileName` - name of the picture file (you can use the same file for a few nodes).
- `isPrimary` - information about the image that is the primary image (it will be visible after creating the `heic` file). Only one of the files can be primary.
- `isForLight` - if `true`, the picture will be displayed when the user chooses "Light (static)" wallpaper
- `isForDark` - if `true`, the picture will be displayed when the user chooses "Dark (static)" wallpaper
- `altitude` - is the angle between the Sun and the observer's local horizon.
- `azimuth` - that is the angle of the Sun around the horizon.

To calculate proper altitude and azimuth, you can use the `wallpapper-exif` application or a web page: [https://gml.noaa.gov/grad/solcalc/azel.html](https://gml.noaa.gov/grad/solcalc/azel.html) or [https://www.omnicalculator.com/physics/sun-angle](https://www.omnicalculator.com/physics/sun-angle). On the web page, you have to enter the place where you take a photo and the date. Then the system generates for you the altitude and azimuth of the Sun during the whole day.

#### Solar frames change too early

macOS selects the displayed frame using the solar positions stored in the HEIC. If the dawn image appears around midnight, try adding a solar position for your night image on the eastern side of the sky. If the daytime image changes too early around noon, try adding a position for that image on the western side. You can reuse the same `fileName` for multiple positions. Wallpapper embeds each image once.

For the configuration in [issue #78](https://github.com/mczachurski/wallpapper/issues/78), add these two entries to the existing JSON array and regenerate the HEIC:

```json
[
  { "fileName": "night.jpeg", "altitude": -20, "azimuth": 60 },
  { "fileName": "day.jpeg", "altitude": 60, "azimuth": 250 }
]
```

These coordinates are a starting point for that example. Adjust the positions for your location and desired transitions. For changes at fixed local times, use a [time-based wallpaper](#time).

### Time

For a wallpaper that is based on the OS time `json` file have to have a structure like the snippet below.

```json
[
    {
        "fileName": "1.png",
        "isPrimary": true,
        "time": "10:25:43"
    },
    {
        "fileName": "2.png",
        "time": "14:32:12"
    },
    {
        "fileName": "3.png",
        "time": "18:12:01"
    },
    {
        "fileName": "4.png",
        "time": "20:10:45"
    }
]
```

Properties:

- `fileName` - name of picture file (you can use the same file for a few nodes).
- `isPrimary` - information about the image that is the primary image (it will be visible after creating the `heic` file). Only one of the files can be primary.
- `time` - local time of the transition in `HH:mm:ss` format. Wallpapper stores transitions with minute precision. If you supply a timestamp with a time zone offset, Wallpapper converts it to the local time zone of the Mac that generates the HEIC.

If the schedule has no transition at midnight, Wallpapper uses the last scheduled frame of the previous day from `00:00` until the first transition. Add an explicit `00:00:00` entry to choose a different frame at midnight.

A time-based wallpaper cannot also offer the "Light (static)" and "Dark (static)" options, so Wallpapper ignores `isForLight` and `isForDark` here. Given a time schedule together with light and dark images, macOS (checked on 27.3) shows the first image at every hour, or follows the system appearance and ignores the schedule, depending on how the two are stored. This is reported to Apple as FB25787943, and the flags can be honoured again once it is fixed.

### Appearance

For wallpapers based on OS appearance settings (light/dark), we have to prepare a much simpler JSON file, and we have to use only two images (one for light and one for dark theme). 

```json
[
    {
        "fileName": "1.png",
        "isPrimary": true,
        "isForLight": true
    },
    {
        "fileName": "2.png",
        "isForDark": true
    }
]
```

Properties:

- `fileName` - name of the picture file.
- `isPrimary` - information about the image that is the primary image (it will be visible after creating the `heic` file). Only one of the files can be primary.
- `isForLight` - if `true`, the picture will be displayed when the user uses the light theme
- `isForDark` - if `true`, the picture will be displayed when the user uses the dark theme

### Preparing wallpapers

When you have a `json` file and all pictures, then you can generate a `heic` file. You have to run the following command:

```bash
wallpapper -i wallpapper.json
```

You should get a new file: `output.heic`. Set this file as a new wallpaper and enjoy your own dynamic wallpaper! 

### Extracting metadata

You can extract metadata from an existing `heic` file. You have to run the following command:

```bash
wallpapper -e Catalina.heic
```

Metadata should be printed as output on the console.

Also, it's possible to extract and save the whole `plist` file:

```bash
wallpapper -e Catalina.heic -o output.plist
```

### Calculating sun position

If your photos contain GPS Exif metadata and creation time, you can use the `wallpapper-exif` application to generate a `json` file with Sun `altitude` and `azimuth`. Example application usage:

```bash
$ wallpapper-exif 1.jpeg 2.jpeg 3.jpeg
```

`json` should be produced as output on the console.

Sun calculations have been created based on the [JavaScript library](https://github.com/mourner/suncalc) created by [Vladimir Agafonkin](http://agafonkin.com/en) ([@mourner](https://github.com/mourner)).

### Creating a schedule from photo capture times

Use `wallpapper-exif --time` to generate a [time-based](#time) configuration from the local capture times stored in your photos. This mode works with photos that have no GPS metadata.

```bash
wallpapper-exif --time --primary day.jpg --light day.jpg --dark night.jpg photos/*.jpg > wallpapper.json
wallpapper -i wallpapper.json
```

The optional `--primary`, `--light` and `--dark` flags take exact filenames, including the extension. Each must match exactly one input. The generated JSON contains absolute image paths, so you can save it in a different directory. Capture time comes from EXIF `DateTimeOriginal`, with XMP `CreateDate` as a fallback. The schedule uses the clock time recorded in the photo. If a capture date is missing or invalid, the command reports the file and exits with an error.
