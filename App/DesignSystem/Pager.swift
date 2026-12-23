import SwiftUI

/// Full-width pages that follow the layout direction.
struct Pager<Page: View>: View {
    let count: Int
    @Binding var page: Int?
    @ViewBuilder let content: (Int) -> Page

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { index in
                    content(index).containerRelativeFrame([.horizontal, .vertical])
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.paging)
        .scrollPosition(id: $page)
    }
}
