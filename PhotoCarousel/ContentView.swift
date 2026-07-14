import SwiftUI
import PhotosUI
import WidgetKit

struct ContentView: View {
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var storedPhotos: [StoredPhoto] = []
    @State private var intervalSeconds: Double = 300
    @State private var selectedWidgetSize: WidgetSize = .medium

    let intervalOptions: [(String, Double)] = [
        ("5 sec", 5),
        ("15 sec", 15),
        ("30 sec", 30),
        ("1 min", 60),
        ("5 min", 300),
        ("15 min", 900),
        ("30 min", 1800),
        ("1 hour", 3600),
    ]

    var body: some View {
        NavigationView {
            List {
                Section {
                    PhotosPicker(
                        selection: $selectedItems,
                        maxSelectionCount: 50,
                        selectionBehavior: .ordered,
                        matching: .images
                    ) {
                        Label("Select Photos", systemImage: "photo.on.rectangle.angled")
                    }
                    .onChange(of: selectedItems) { newItems in
                        loadPhotos(from: newItems)
                    }

                    if !storedPhotos.isEmpty {
                        Text("\(storedPhotos.count) photos selected")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("Photos")
                } footer: {
                    Text("Select the photos you want in the carousel. They will cycle in the order you pick them.")
                }

                if !storedPhotos.isEmpty {
                    Section("Preview") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(storedPhotos) { photo in
                                    if let uiImage = UIImage(data: photo.imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 80, height: 80)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                Section("Rotation Interval") {
                    ForEach(intervalOptions, id: \.1) { option in
                        Button {
                            intervalSeconds = option.1
                            saveSettings()
                        } label: {
                            HStack {
                                Text(option.0)
                                Spacer()
                                if intervalSeconds == option.1 {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }

                Section("Widget Size") {
                    ForEach(WidgetSize.allCases) { size in
                        Button {
                            selectedWidgetSize = size
                            saveSettings()
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(size.displayName)
                                    Text(size.description)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                                if selectedWidgetSize == size {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }

                Section {
                    Button("Remove All Photos", role: .destructive) {
                        storedPhotos = []
                        selectedItems = []
                        savePhotos()
                        saveSettings()
                    }
                }
            }
            .navigationTitle("Photo Carousel")
            .onAppear {
                loadSavedData()
            }
        }
    }

    private func loadPhotos(from items: [PhotosPickerItem]) {
        Task {
            var newPhotos: [StoredPhoto] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let resized = image.resizedToFit(maxDimension: 800),
                   let pngData = resized.pngData() {
                    newPhotos.append(StoredPhoto(imageData: pngData))
                }
            }
            storedPhotos = newPhotos
            savePhotos()
        }
    }

    private func savePhotos() {
        PhotoStore.shared.savePhotos(storedPhotos)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func saveSettings() {
        PhotoStore.shared.saveInterval(intervalSeconds)
        PhotoStore.shared.saveWidgetSize(selectedWidgetSize)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func loadSavedData() {
        storedPhotos = PhotoStore.shared.loadPhotos()
        intervalSeconds = PhotoStore.shared.loadInterval()
        selectedWidgetSize = PhotoStore.shared.loadWidgetSize()
    }
}
