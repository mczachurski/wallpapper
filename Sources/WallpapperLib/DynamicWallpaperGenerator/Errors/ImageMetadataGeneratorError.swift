//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation

public enum ImageMetadataGeneratorError: WallpapperError {
    case addTagIntoImageFailed
    case imageDestinationNotCreated
    case imageNotReadable(URL)
    case imageNotFinalized
    case namespaceNotRegistered
    case notSupportedSystem
    
    public var message: String {
        switch self {
        case .addTagIntoImageFailed:
            return "Add tag into image failed."
        case .imageDestinationNotCreated:
            return "Could not create the HEIC image destination."
        case .imageNotReadable(let url):
            return "Could not read image '\(url.path)'."
        case .imageNotFinalized:
            return "Image has not be finilized."
        case .namespaceNotRegistered:
            return "Namespace cannot be registered."
        case .notSupportedSystem:
            return "Not supported operating system."
        }
    }
}
