//
//  UIBezierPath+SVG.swift
//  SwiftSVG
//
//
//  Copyright (c) 2017 Michael Choe
//  http://www.github.com/mchoe
//  http://www.straussmade.com/
//  http://www.twitter.com/_mchoe
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to deal
//  in the Software without restriction, including without limitation the rights
//  to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
//  copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
//  OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
//  THE SOFTWARE.



#if os(iOS) || os(tvOS)
    import UIKit
#elseif os(OSX)
    import AppKit
#endif

/**
 Convenience initializer that can parse a single path string and returns a `UIBezierPath`
 */

public extension UIBezierPath {
    
    /**
     Parses a single path string. Parses synchronously, with the same lexer and
     commands as `SVGPath(singlePathString:)`, but builds the path directly
     instead of through `SVGPath`, whose `svgLayer` is a `CAShapeLayer`.
     Creating no layer means this is safe on any thread: a layer created, changed
     or released off the main thread opens a Core Animation transaction there.
     - Parameter pathString: The path `d` string to parse.
     */
    convenience init(pathString: String) {
        #if os(iOS) || os(tvOS)
        self.init()
        let workingString = pathString.trimWhitespace()
        assert(workingString.hasPrefix("M") || workingString.hasPrefix("m"), "Path d attribute must begin with MoveTo Command (\"M\")")
        autoreleasepool { () -> () in
            self.move(to: CGPoint.zero)
            var previousCommand: PreviousCommand? = nil
            for thisPathCommand in PathDLexer(pathString: workingString) {
                thisPathCommand.execute(on: self, previousCommand: previousCommand)
                previousCommand = thisPathCommand
            }
        }
        #elseif os(OSX)
        self.init()
        #endif
    }
    
    
    @available(*, deprecated, message: "This method is deprecated. If you want to parse a single path, instantiate a new instance of SVGPath using the SVGPath(singlePathString:) initializer and pass the path string.")
    class func pathWithSVGURL(_ SVGURL: URL) -> UIBezierPath? {
        assert(false, "This method is deprecated")
        return nil
    }
    
}
