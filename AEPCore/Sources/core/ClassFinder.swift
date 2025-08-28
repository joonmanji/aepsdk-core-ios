//
// Copyright 2023 Adobe. All rights reserved.
// This file is licensed to you under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License. You may obtain a copy
// of the License at http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software distributed under
// the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR REPRESENTATIONS
// OF ANY KIND, either express or implied. See the License for the specific language
// governing permissions and limitations under the License.
//

import Foundation

struct ClassFinder {
    
    static func classConformsToProtocol(_ cls: AnyClass?, `protocol`: Protocol) -> Bool {
        guard let cls = cls else { return false }
        
        var currentClass: AnyClass? = cls
        while let someClass = currentClass {
            // Verify class has valid metadata before calling runtime functions
            guard NSStringFromClass(someClass) != nil else {
                return false
            }
            
            // Wrap in autoreleasepool to prevent memory issues
            let conforms = autoreleasepool { () -> Bool in
                return class_conformsToProtocol(someClass, `protocol`)
            }
            
            if conforms { return true }
            currentClass = class_getSuperclass(someClass)
        }
        return false
    }
    
    static func classes(conformToProtocol `protocol`: Protocol) -> [AnyClass] {
        var classCount: UInt32 = 0
        guard let classList = objc_copyClassList(&classCount) else { return [] }
        defer { free(UnsafeMutableRawPointer(classList)) }
        
        guard classCount > 0 else { return [] }
        
        let classes = UnsafeBufferPointer(start: classList, count: Int(classCount))
        // Filter safely, skipping classes with invalid metadata
        let filteredClasses = classes.compactMap { cls -> AnyClass? in
            // Skip if class metadata is not accessible
            guard NSStringFromClass(cls) != nil else { return nil }
            
            let conforms = autoreleasepool { () -> Bool in
                return classConformsToProtocol(cls, protocol: `protocol`)
            }
            return conforms ? cls : nil
        }
        return filteredClasses
    }
}
