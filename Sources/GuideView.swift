import SwiftUI

struct GuideView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("nusach") private var nusach = "edot"
    @State private var step = 0

    private let pages = [
        ("magnifyingglass", "כותבים מה אוכלים", "חיפוש אחד, ומיד רואים איזו ברכה ראשונה ואיזו אחרונה."),
        ("circle.circle", "צלחת ומפית", "בצלחת הברכה שלפני האכילה, במפית שמתחתיה הברכה שאחריה והנוסח המלא."),
        ("book", "באיזה נוסח?", "אפשר להחליף בכל רגע בראש המסך. הכול פועל גם בלי אינטרנט."),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button("דלג") { dismiss() }.font(.headline).frame(minHeight: 44)
                }
                Image(systemName: pages[step].0)
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.cobalt)
                    .frame(width: 160, height: 160)
                    .background(Theme.tile, in: Circle())
                    .overlay(Circle().stroke(Theme.cobalt, lineWidth: 10))
                    .accessibilityHidden(true)
                Text(verbatim: pages[step].1).font(.title.bold()).multilineTextAlignment(.center)
                Text(verbatim: pages[step].2).font(.title3).multilineTextAlignment(.center)
                if step == pages.count - 1 {
                    ForEach(nusachOrder, id: \.self) { key in
                        Button { nusach = key } label: {
                            Label(BrachaData.shared.nusach[key]!.name,
                                  systemImage: nusach == key ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .card()
                        .accessibilityAddTraits(nusach == key ? .isSelected : [])
                    }
                }
                Button(step == pages.count - 1 ? "מתחילים" : "הבא") {
                    if step == pages.count - 1 { dismiss() } else { step += 1 }
                }
                .buttonStyle(BigButton())
                .accessibilityIdentifier("guideNext")
            }
            .padding(24)
        }
        .background(Theme.page)
    }
}
