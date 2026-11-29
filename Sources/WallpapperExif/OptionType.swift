//
//  https://mczachurski.dev
//  Copyright © 2021 Marcin Czachurski and the repository contributors.
//  Licensed under the MIT License.
//

import Foundation

enum OptionType: String {
    case help = "-h"
    case version = "-v"
    case time = "--time"
    case primary = "--primary"
    case light = "--light"
    case dark = "--dark"
    case endOptions = "--"
}
