import XCTest

#if OPENCOMBINE_COMPATIBILITY_TEST
import Combine
#else
import OpenCombine
#endif

@available(macOS 10.15, iOS 13.0, *)
final class MergeTests: XCTestCase {

    func testMergeInterleavesAndWaitsForBothPublishers() {
        let first = PassthroughSubject<Int, Never>()
        let second = PassthroughSubject<Int, Never>()
        var values = [Int]()
        var completions = 0

        let cancellable = first.merge(with: second).sink(
            receiveCompletion: { _ in completions += 1 },
            receiveValue: { values.append($0) }
        )

        first.send(1)
        second.send(2)
        first.send(completion: .finished)
        XCTAssertEqual(completions, 0)
        second.send(3)
        second.send(completion: .finished)

        XCTAssertEqual(values, [1, 2, 3])
        XCTAssertEqual(completions, 1)
        cancellable.cancel()
    }

    func testMergeManySubscribesToEveryPublisher() {
        let first = PassthroughSubject<Int, Never>()
        let second = PassthroughSubject<Int, Never>()
        let third = PassthroughSubject<Int, Never>()
        var values = [Int]()
        var completions = 0

        let cancellable = Publishers.MergeMany([first, second, third]).sink(
            receiveCompletion: { _ in completions += 1 },
            receiveValue: { values.append($0) }
        )

        second.send(2)
        first.send(1)
        third.send(3)
        first.send(completion: .finished)
        second.send(completion: .finished)
        XCTAssertEqual(completions, 0)
        third.send(completion: .finished)

        XCTAssertEqual(values, [2, 1, 3])
        XCTAssertEqual(completions, 1)
        cancellable.cancel()
    }
}
