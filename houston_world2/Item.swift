//
//  Item.swift
//  houston_world2
//
//  Created by Adam Socki on 2/10/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
