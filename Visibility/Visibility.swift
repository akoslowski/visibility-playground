import Foundation
import SwiftUI

// MARK: - Public interface

extension View {
    /// Step 1: Track contrainer frame
    public func trackContainerFrame() -> some View {
        modifier(ContainerFrameModifier())
    }

    /// Step 2: Read visibility
    public func visibilityInContainerFrame(_ reader: @escaping (CGFloat) -> Void) -> some View {
        modifier(TrackVisibilityModifier(visibilityReader: reader))
    }
}

// https://talk.objc.io/episodes/S01E280-large-scrolling-graph-part-3

private struct FrameKey: PreferenceKey {
    static var defaultValue: CGRect? = nil
    static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
        value = value ?? nextValue()
    }
}

extension View {
    fileprivate func onFrameChange(_ onChange: @escaping (CGRect) -> Void) -> some View {
        background(
            GeometryReader { proxy in
                Color.clear.preference(key: FrameKey.self, value: proxy.frame(in: .global))
            }
        )
        .onPreferenceChange(FrameKey.self) {
            onChange($0!)
        }
    }
}

// MARK: -

private struct ContainerFrameKey: EnvironmentKey {
    static let defaultValue: Binding<CGRect> = .constant(.zero)
}

extension EnvironmentValues {
    fileprivate var containerFrame: Binding<CGRect> {
        get { self[ContainerFrameKey.self] }
        set { self[ContainerFrameKey.self] = newValue }
    }
}

// MARK: - View Modifiers

private struct ContainerFrameModifier: ViewModifier {
    @State var containerFrame: CGRect = .zero

    func body(content: Content) -> some View {
        content
            .environment(\.containerFrame, $containerFrame)
            .onFrameChange { containerFrame = $0 }
    }
}

private struct TrackVisibilityModifier: ViewModifier {
    @Environment(\.containerFrame) var container

    let visibilityReader: (CGFloat) -> Void

    func body(content: Content) -> some View {
        content.onFrameChange {
            visibilityReader(
                visibility(of: $0, in: container.wrappedValue)
            )
        }
    }

    /// Calculates the visible area of a given rect in a container-rect.
    ///
    /// - Parameters:
    ///   - rect: A rect that can appear fully or partially in the container
    ///   - container: A rect that acts as a container
    /// - Returns: the visible area of the given rect in the given container
    private func visibility(of rect: CGRect, in container: CGRect) -> CGFloat {
        let intersection = rect.intersection(container)
        let intersectionArea = intersection.size.height * intersection.size.width
        let rectArea = rect.size.height * rect.size.width
        let visibleArea = intersectionArea / rectArea
        return visibleArea
    }
}
