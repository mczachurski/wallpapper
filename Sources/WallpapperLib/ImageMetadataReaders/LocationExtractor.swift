//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation
import ImageIO

public class LocationExtractor {
    
    public init() {
    }
    
    public func extract(imageData: Data) throws -> ImageLocation {
        let source = try imageSource(from: imageData)
        guard let imageMetadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil) else {
            throw MetadataExtractorError.imageMetadataNotCreated
        }
        
        var latRaw: String?
        var lat: Double?
        
        var lngRaw: String?
        var lng: Double?
        
        CGImageMetadataEnumerateTagsUsingBlock(imageMetadata, nil, nil) { (value, metadataTag) -> Bool in

            let valueString = value as String
            let tag = CGImageMetadataTagCopyValue(metadataTag)
            
            switch valueString {
            case "exif:GPSLatitude":
                guard let valueTag = tag as? String else {
                    return false
                }
                
                latRaw = valueTag
                lat = self.toDecimalDegrees(value: valueTag)
                break
            case "exif:GPSLongitude":
                guard let valueTag = tag as? String else {
                    return false
                }

                lngRaw = valueTag
                lng = self.toDecimalDegrees(value: valueTag)
                break
            default:
                break
            }
            
            return true
        }

        guard latRaw != nil else {
            throw ExifExtractorError.missingLatitude
        }
        
        guard lngRaw != nil else {
            throw ExifExtractorError.missingLongitude
        }

        guard let latitude = lat else {
            throw ExifExtractorError.notSupportedLatitude(latitude: latRaw)
        }
        
        guard let longitude = lng else {
            throw ExifExtractorError.notSupportedLongitude(longitiude: lngRaw)
        }

        let createDate = try captureDate(in: source, metadata: imageMetadata, preferOriginal: false).date
        return ImageLocation(latitude: latitude, longitude: longitude, createDate: createDate)
    }

    public func extractCaptureTime(imageData: Data) throws -> String {
        let source = try imageSource(from: imageData)
        let metadata = CGImageSourceCopyMetadataAtIndex(source, 0, nil)
        return try captureDate(in: source, metadata: metadata, preferOriginal: true).time
    }

    private func imageSource(from imageData: Data) throws -> CGImageSource {
        guard let source = CGImageSourceCreateWithData(imageData as CFData, nil) else {
            throw MetadataExtractorError.imageSourceNotCreated
        }
        return source
    }

    private func captureDate(
        in source: CGImageSource, metadata: CGImageMetadata?, preferOriginal: Bool
    ) throws -> (date: Date, time: String) {
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any]
        let exif = properties?[kCGImagePropertyExifDictionary as String] as? [String: Any]
        let original = exif?[kCGImagePropertyExifDateTimeOriginal as String] as? String
        let offset = exif?[kCGImagePropertyExifOffsetTimeOriginal as String] as? String
        let xmpDate = metadata.flatMap {
            CGImageMetadataCopyStringValueWithPath($0, nil, "xmp:CreateDate" as CFString) as String?
        }
        let candidates = preferOriginal ? [(original, offset), (xmpDate, nil)] : [(xmpDate, nil), (original, offset)]
        let timeZone = preferOriginal ? (TimeZone(secondsFromGMT: 0) ?? .current) : .current

        for (value, offset) in candidates {
            if let value, let parsed = parseCaptureDate(value, offset: offset, timeZone: timeZone) {
                return parsed
            }
        }

        if let (value, _) = candidates.first(where: { $0.0 != nil }) {
            throw ExifExtractorError.notSupportedCreationDate(date: value)
        }
        throw ExifExtractorError.missingCreationDate
    }

    private func parseCaptureDate(
        _ value: String, offset: String?, timeZone: TimeZone
    ) -> (date: Date, time: String)? {
        let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = #"^(?<date>[0-9]{4}[-:][0-9]{2}[-:][0-9]{2})[T ](?<time>[0-9]{2}:[0-9]{2}:[0-9]{2})(?<fraction>\.[0-9]+)?(?<zone>Z|[+-][0-9]{2}:?[0-9]{2})?$"#
        guard let match = try? NSRegularExpression(pattern: pattern).firstMatch(
            in: value, range: NSRange(value.startIndex..., in: value)
        ) else {
            return nil
        }

        func field(_ name: String) -> String? {
            Range(match.range(withName: name), in: value).map { String(value[$0]) }
        }

        guard let day = field("date"), let time = field("time") else {
            return nil
        }
        let fraction = field("fraction")
        let zone = field("zone") ?? offset ?? ""
        let normalizedDay = day.replacingOccurrences(of: ":", with: "-")
        let normalized = "\(normalizedDay)T\(time)\(fraction ?? "")\(zone)"
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = timeZone
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss" + (fraction == nil ? "" : ".SSS") + (zone.isEmpty ? "" : "XXXXX")
        guard let date = dateFormatter.date(from: normalized) else {
            return nil
        }
        return (date, time)
    }
    
    func toDecimalDegrees(value: String) -> Double? {
        let coordinate = value.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let hemisphere = coordinate.last.flatMap { "NSEW".contains($0) ? $0 : nil }
        let numbers = hemisphere == nil ? coordinate[...] : coordinate.dropLast()
        let parts = numbers.split(separator: ",", omittingEmptySubsequences: false)
        guard parts.count == 2,
              let degrees = Double(parts[0].trimmingCharacters(in: .whitespaces)),
              degrees.isFinite,
              let minutes = Double(parts[1].trimmingCharacters(in: .whitespaces)),
              (0..<60).contains(minutes) else {
            return nil
        }

        let magnitude = abs(degrees) + minutes / 60
        switch hemisphere {
        case "S", "W": return -magnitude
        case "N", "E": return magnitude
        default: return degrees.sign == .minus ? -magnitude : magnitude
        }
    }
}
