//
//  UIBezierPathPathStringTests.swift
//  SwiftSVG
//
//  `UIBezierPath(pathString:)` must produce exactly the path `SVGPath` does,
//  without creating a layer.
//

import XCTest
@testable import SwiftSVG

#if os(iOS) || os(tvOS)
class UIBezierPathPathStringTests: XCTestCase {

    private let samples: [String] = [
        "M10,20 Q15,18 20,22 L25,30 Z M40.5,60.25 L41,61 Z",
        "M10.3,20.7 L11.2,21.9 Q12.4,22.1 13.8,23.5 C14,24 15.2,25.6 16.1,26 Z M30,40 L31,41 Q32,42 33,43 Z",
        "M30 20 L25 15 l10 50z M40 60 l80 10 l 35 55z",
        "M100,100 H200 V200 h-50 v-50 Z",
        "M10,80 C40,10 65,10 95,80 S150,150 180,80",
        "M10,80 Q52.5,10 95,80 T180,80 t30,0",
        "m5,5 l10,0 0,10 -10,0 z",
        "M-1.5,-2.25 L-3,-4.5 L1e2,2 Z",
    ]

    private func points(_ path: CGPath) -> [CGPoint] {
        var result: [CGPoint] = []
        path.applyWithBlock { element in
            let count: Int
            switch element.pointee.type {
            case .moveToPoint, .addLineToPoint: count = 1
            case .addQuadCurveToPoint: count = 2
            case .addCurveToPoint: count = 3
            case .closeSubpath: count = 0
            @unknown default: count = 0
            }
            result.append(.init(x: CGFloat(element.pointee.type.rawValue), y: -1))
            for index in 0 ..< count { result.append(element.pointee.points[index]) }
        }
        return result
    }

    func testMatchesSVGPathElementForElement() {
        for sample in samples {
            let expected = SVGPath(singlePathString: sample).svgLayer.path
            XCTAssertNotNil(expected, sample)
            XCTAssertEqual(points(UIBezierPath(pathString: sample).cgPath), points(expected!), sample)
        }
    }

    func testOffMainThreadMatchesMainThread() {
        let sample = samples[1]
        let onMain = points(UIBezierPath(pathString: sample).cgPath)
        var offMain: [CGPoint] = []
        let done = expectation(description: "parsed off main")
        Thread.detachNewThread {
            offMain = self.points(UIBezierPath(pathString: sample).cgPath)
            done.fulfill()
        }
        wait(for: [done], timeout: 10)
        XCTAssertEqual(offMain, onMain)
    }
}
#endif
