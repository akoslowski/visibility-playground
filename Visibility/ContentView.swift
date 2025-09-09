import SwiftUI

struct ContentView: View {
    var body: some View {
        List(names) { name in
            if name.value == "Alpaca" {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        NameView(name: name)
                        NameView(name: name)
                        NameView(name: name)
                    }
                }
                .listRowInsets(.init())
            } else {
                NameView(name: name)
            }
        }
        .listStyle(.plain)
        .border(Color.red, width: 1)

        // Step 1: Track contrainer frame
        .trackContainerFrame()
    }
}

struct NameView: View {
    let name: Name

    @State var visibility: Double = 0.0

    var percentage: some View {
        Text(
            visibility.formatted(
                .percent.precision(.fractionLength(2))
            )
        )
        .monospaced()
        .padding(2)
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack(alignment: .topTrailing) {
                Text(name.value)
                    .font(
                        .system(
                            size: 90,
                            weight: .bold,
                            design: .rounded
                        )
                    )
                    .padding()
                    .background(
                        Color(
                            hue: visibility,
                            saturation: 0.75,
                            brightness: 1.0
                        )
                    )

                percentage
            }

            if visibility < 1 {
                percentage
            }
        }

        // Step 2: Read visibility
        .visibilityInContainerFrame {
            visibility = $0
        }

        .listRowInsets(.init())
    }
}

#Preview {
    ContentView()
}
