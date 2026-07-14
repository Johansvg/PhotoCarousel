import Foundation

struct StoredPhoto: Identifiable, Codable {
    let id: UUID
    let imageData: Data

    init(imageData: Data) {
        self.id = UUID()
        self.imageData = imageData
    }
}

enum WidgetSize: String, Codable, CaseIterable, Identifiable {
    case small
    case medium
    case large
    case extraLarge

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .small: return "Small (2x2)"
        case .medium: return "Medium (4x2)"
        case .large: return "Large (4x4)"
        case .extraLarge: return "Extra Large (8x4)"
        }
    }

    var description: String {
        switch self {
        case .small: return "Square, shows one photo"
        case .medium: return "Rectangle, photo with space for text"
        case .large: return "Large square, bigger photo display"
        case .extraLarge: return "Full width, largest photo display"
        }
    }
}

class PhotoStore {
    static let shared = PhotoStore()

    private let suiteName = "group.com.photocarousel.widget"

    private var defaults: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    private let photosKey = "storedPhotos"
    private let intervalKey = "rotationInterval"
    private let sizeKey = "widgetSize"

    init() {}

    func savePhotos(_ photos: [StoredPhoto]) {
        guard let data = try? JSONEncoder().encode(photos) else { return }
        defaults?.set(data, forKey: photosKey)
    }

    func loadPhotos() -> [StoredPhoto] {
        guard let data = defaults?.data(forKey: photosKey),
              let photos = try? JSONDecoder().decode([StoredPhoto].self, from: data) else {
            return []
        }
        return photos
    }

    func saveInterval(_ interval: Double) {
        defaults?.set(interval, forKey: intervalKey)
    }

    func loadInterval() -> Double {
        let val = defaults?.double(forKey: intervalKey) ?? 0
        return val == 0 ? 300 : val
    }

    func saveWidgetSize(_ size: WidgetSize) {
        defaults?.set(size.rawValue, forKey: sizeKey)
    }

    func loadWidgetSize() -> WidgetSize {
        guard let raw = defaults?.string(forKey: sizeKey),
              let size = WidgetSize(rawValue: raw) else {
            return .medium
        }
        return size
    }
}
