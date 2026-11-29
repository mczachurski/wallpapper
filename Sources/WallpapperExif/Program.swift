//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation
import WallpapperLib

private struct WallpaperEntry: Encodable {
    let fileName: String
    var altitude: Double?
    var azimuth: Double?
    var time: String?
    var isPrimary: Bool?
    var isForLight: Bool?
    var isForDark: Bool?
}

class Program {
    let consoleIO = ConsoleIO()
    private var inputFileNames: [String] = []
    private var useCaptureTime = false
    private var selectedFrames: [OptionType: String] = [:]
    
    func run() -> Bool {
        
        let (shouldBreak, resultCode) = self.proceedCommandLineArguments()
        if shouldBreak {
            return resultCode
        }
        
        return self.generateWallpaperEntries()
    }
    
    private func generateWallpaperEntries() -> Bool {
        let extractor = LocationExtractor()
        var entries: [WallpaperEntry] = []
        for inputFileName in inputFileNames {
            let fileURL = URL(fileURLWithPath: inputFileName)
            let name = fileURL.lastPathComponent
            do {
                self.consoleIO.writeMessage("Reading file: '\(fileURL.absoluteString)'...\n", to: .debug)
                let inputFileContents = try Data(contentsOf: fileURL)
                var entry = WallpaperEntry(fileName: useCaptureTime ? fileURL.path : inputFileName)
                if useCaptureTime {
                    entry.time = try extractor.extractCaptureTime(imageData: inputFileContents)
                } else {
                    let imageLocation = try extractor.extract(imageData: inputFileContents)
                    let position = SunCalculations(imageLocation: imageLocation).getSunPosition()
                    entry.altitude = position.altitude
                    entry.azimuth = position.azimuth
                }
                if selectedFrames[.primary] == name { entry.isPrimary = true }
                if selectedFrames[.light] == name { entry.isForLight = true }
                if selectedFrames[.dark] == name { entry.isForDark = true }
                entries.append(entry)
            } catch {
                let message = (error as? WallpapperError)?.message ?? error.localizedDescription
                self.consoleIO.writeMessage("\(inputFileName): \(message)", to: .error)
                return false
            }
        }

        do {
            try self.printJsonString(entries: entries)
            return true
        } catch {
            self.consoleIO.writeMessage("Unexpected error occurs: \(error)", to: .error)
            return false
        }
    }
    
    private func printJsonString(entries: [WallpaperEntry]) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted

        let jsonData = try encoder.encode(entries)
        self.consoleIO.writeMessage(String(decoding: jsonData, as: UTF8.self))
    }
    
    private func proceedCommandLineArguments() -> (Bool, Bool) {
        if CommandLine.arguments.count == 1 {
            self.printUsage()
            return (true, false)
        }

        var optionIndex = 1
        arguments: while optionIndex < CommandLine.arguments.count {

            let option = CommandLine.arguments[optionIndex]
            switch OptionType(rawValue: option) {
            case .help:
                self.printUsage()
                return (true, true)
            case .version:
                self.printVersion()
                return (true, true)
            case .time:
                useCaptureTime = true
            case .endOptions:
                inputFileNames.append(contentsOf: CommandLine.arguments.dropFirst(optionIndex + 1))
                break arguments
            case let frameOption?:
                let valueIndex = optionIndex + 1
                guard valueIndex < CommandLine.arguments.count,
                      OptionType(rawValue: CommandLine.arguments[valueIndex]) == nil else {
                    self.consoleIO.writeMessage("\(option) requires an exact filename.", to: .error)
                    return (true, false)
                }
                selectedFrames[frameOption] = CommandLine.arguments[valueIndex]
                optionIndex = valueIndex
            case nil:
                inputFileNames.append(option)
            }

            optionIndex = optionIndex + 1
        }

        if self.inputFileNames.count == 0 {
            self.consoleIO.writeMessage("unknown input file names.", to: .error)
            return (true, false)
        }

        let fileNames = inputFileNames.map { URL(fileURLWithPath: $0).lastPathComponent }
        for option in [OptionType.primary, .light, .dark] {
            if let name = selectedFrames[option], fileNames.filter({ $0 == name }).count != 1 {
                self.consoleIO.writeMessage("\(option.rawValue) must match exactly one input filename: '\(name)'.", to: .error)
                return (true, false)
            }
        }

        return (false, false)
    }
    
    private func printVersion() {
        self.consoleIO.writeMessage("1.9.0")
    }
    
    private func printUsage() {

        let executableName = (CommandLine.arguments[0] as NSString).lastPathComponent

        self.consoleIO.writeMessage("\(executableName) [options] [--] file1 [file2 ...]")
        self.consoleIO.writeMessage("Command options are:")
        self.consoleIO.writeMessage(" -h\t\t\tshow this message and exit")
        self.consoleIO.writeMessage(" -v\t\t\tshow program version and exit")
        self.consoleIO.writeMessage(" --time\t\tgenerate a schedule from capture times")
        self.consoleIO.writeMessage(" --primary NAME\tuse NAME as the primary image")
        self.consoleIO.writeMessage(" --light NAME\tuse NAME for the static Light option")
        self.consoleIO.writeMessage(" --dark NAME\tuse NAME for the static Dark option")
    }
}
