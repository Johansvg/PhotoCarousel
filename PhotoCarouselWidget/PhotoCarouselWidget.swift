import WidgetKit
import SwiftUI

struct PhotoCarouselEntry: TimelineEntry {
    let date: Date
    let imageData: Data?
    let photoIndex: Int
    let totalPhotos: Int
}

struct PhotoTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PhotoCarouselEntry {
        PhotoCarouselEntry(date: Date(), imageData: nil, photoIndex: 0, totalPhotos: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (PhotoCarouselEntry) -> Void) {
        let store = PhotoStore()
        let photos = store.loadPhotos()
        let entry = PhotoCarouselEntry(
            date: Date(),
            imageData: photos.first?.imageData,
            photoIndex: 0,
            totalPhotos: photos.count
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PhotoCarouselEntry>) -> Void) {
        let store = PhotoStore()
        let photos = store.loadPhotos()
        let interval = store.loadInterval()

        guard !photos.isEmpty else {
            let entry = PhotoCarouselEntry(date: Date(), imageData: nil, photoIndex: 0, totalPhotos: 0)
            let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(interval)))
            completion(timeline)
            return
        }

        var entries: [PhotoCarouselEntry] = []
        let now = Date()

        for index in 0..<photos.count {
            let entryDate = now.addingTimeInterval(TimeInterval(index) * interval)
            let entry = PhotoCarouselEntry(
                date: entryDate,
                imageData: photos[index].imageData,
                photoIndex: index,
                totalPhotos: photos.count
            )
            entries.append(entry)
        }

        let cycleDuration = TimeInterval(photos.count) * interval
        let nextUpdate = now.addingTimeInterval(cycleDuration)
        let timeline = Timeline(entries: entries, policy: .after(nextUpdate))
        completion(timeline)
    }
}

struct PhotoCarouselWidgetEntryView: View {
    var entry: PhotoCarouselEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black

                if let data = entry.imageData, let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundColor(.white.opacity(0.6))
                        Text("Add photos")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                    }
                }

                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        if entry.totalPhotos > 1 {
                            Text("\(entry.photoIndex + 1)/\(entry.totalPhotos)")
                                .font(.caption2)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(.black.opacity(0.5))
                                .clipShape(Capsule())
                                .padding(8)
                        }
                    }
                }
            }
        }
    }
}

struct PhotoCarouselWidget: Widget {
    let kind: String = "PhotoCarouselWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PhotoTimelineProvider()) { entry in
            PhotoCarouselWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Photo Carousel")
        .description("Cycles through your selected photos.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct PhotoCarouselWidgetBundle: WidgetBundle {
    var body: some Widget {
        PhotoCarouselWidget()
    }
}
