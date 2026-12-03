import SwiftUI

struct ScreenSectionTitle: View {
    let title: String
    let subtitle: String?
    init(_ title: String, subtitle: String? = nil) { self.title = title; self.subtitle = subtitle }
    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(title).font(.headline).foregroundStyle(.white)
            Spacer()
            if let subtitle { Text(subtitle).font(.caption2).foregroundStyle(AquaStyle.muted) }
        }.padding(.top, 2)
    }
}
