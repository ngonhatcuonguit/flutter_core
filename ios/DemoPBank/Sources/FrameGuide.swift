import PhotosUI
import SwiftUI

struct FrameTarget: Equatable {
  var slot: Slice
  var groupID: UUID
  var aspect: CGFloat?
}

struct FramePreview {
  let shot: Screenshot
  let selected: UUID
  let rect: Binding<CGRect>
  let aligning: Bool
}

extension EnvironmentValues {
  @Entry var framePreview: FramePreview?
  @Entry var emptyFrame: Slice?
}

struct FrameGuide: View {
  let settings: Settings
  @Binding var guide: FrameTarget?
  @Binding var request: ImportRequest?
  @State private var item: PhotosPickerItem?
  @State private var slot = Slice.recommended
  @State private var selectedGroup: UUID?
  @State private var instructions = false
  @Environment(\.openURL) private var openURL

  private var group: ResultGroup? {
    settings.groups.first { $0.id == selectedGroup } ?? settings.result(for: "PayPay")
      ?? settings.groups.first
  }

  var body: some View {
    VStack(spacing: 0) {
      VStack(alignment: .leading, spacing: 6) {
        Picker("Vùng cần thay", selection: $slot) {
          ForEach(Slice.allCases.filter { !$0.isResult || group != nil }) { slice in
            Text(slice.title).tag(slice)
          }
        }.pickerStyle(.menu).accessibilityIdentifier("frameSlot")
        if slot.isResult, settings.groups.count > 1, let group {
          Picker("Cụm kết quả", selection: Binding(get: { group.id }, set: { selectedGroup = $0 }))
          {
            ForEach(settings.groups) { Text($0.suggestions.first ?? "Cụm mới").tag($0.id) }
          }.pickerStyle(.menu)
        }
      }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal)
      Divider()
      if let guide {
        FrameCanvas(slot: slot, groupID: guide.groupID, settings: settings)
          .environment(\.emptyFrame, slot)
          .onPreferenceChange(FrameSize.self) { value in
            if let size = value[slot], size.height > 0 {
              self.guide?.aspect = size.width / size.height
            }
          }
      }
    }
    .onChange(of: slot, initial: true) { _, _ in select() }
    .onChange(of: selectedGroup) { _, _ in select() }
    .navigationTitle("Thay ảnh theo khung").navigationBarTitleDisplayMode(.inline)
    .safeAreaInset(edge: .bottom, spacing: 0) {
      VStack(spacing: 10) {
        Text(
          "Chụp phần tương ứng với khung xanh trong App Store, rồi quay lại chọn ảnh. Có thể dùng ảnh từ máy khác."
        )
        .font(.footnote).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        PhotosPicker(selection: $item, matching: .images, preferredItemEncoding: .current) {
          Label("Chọn từ thư viện", systemImage: "photo.on.rectangle").frame(maxWidth: .infinity)
        }.buttonStyle(.borderedProminent).controlSize(.large).accessibilityIdentifier(
          "guideLibrary")
        ViewThatFits(in: .horizontal) {
          HStack { shortcuts }
          VStack { shortcuts }
        }.font(.subheadline)
      }.padding().background(.bar)
    }
    .onChange(of: item) { _, item in
      guard let item, let guide else { return }
      self.item = nil
      request = ImportRequest(item: item, slot: guide.slot, groupID: guide.groupID, frame: guide)
    }
    .sheet(isPresented: $instructions) {
      NavigationStack {
        List {
          Section("Chụp thủ công") {
            Text(
              "Mở App Store của Apple, đến đúng màn hình và cuộn để thấy đủ nội dung. Chụp màn hình, lưu vào Ảnh rồi quay lại chọn từ thư viện."
            )
          }
          Section("Gửi thẳng bằng Phím tắt") {
            Text("1. Trong Phím tắt, tạo phím tắt với hai tác vụ theo thứ tự.")
            Label("Chụp ảnh màn hình", systemImage: "camera.viewfinder")
            Label("Nạp ảnh vào 🟠 App Store", systemImage: "square.and.arrow.down")
            Text("2. Gán phím tắt này cho Chạm vào mặt sau trong Cài đặt → Trợ năng → Cảm ứng.")
            Text(
              "3. Chọn khung ở đây, chuyển sang App Store và chạy phím tắt khi thấy đủ nội dung. Kiểm tra ảnh trước khi bấm Lưu ảnh."
            )
          }
        }.navigationTitle("Cách chụp").navigationBarTitleDisplayMode(.inline)
          .toolbar { Button("Xong") { instructions = false } }
      }
    }
  }

  @ViewBuilder private var shortcuts: some View {
    Button("Cách chụp", systemImage: "questionmark.circle") { instructions = true }
    Spacer(minLength: 8)
    Button("Mở App Store", systemImage: "arrow.up.right.square") {
      openURL(URL(string: "https://apps.apple.com/")!) { opened in
        if !opened { instructions = true }
      }
    }
  }

  private func select() {
    guide = FrameTarget(slot: slot, groupID: group?.id ?? UUID())
  }
}

// The empty region is measured from the same views that display the saved strips.
private struct FrameSize: PreferenceKey {
  static var defaultValue: [Slice: CGSize] { [:] }
  static func reduce(value: inout [Slice: CGSize], nextValue: () -> [Slice: CGSize]) {
    value.merge(nextValue()) { _, next in next }
  }
}

struct FrameRegion<Content: View>: View {
  let slot: Slice
  @ViewBuilder let content: () -> Content
  @Environment(\.emptyFrame) private var emptyFrame

  var body: some View {
    if emptyFrame == slot {
      VStack(spacing: 0) { content() }
        .frame(maxWidth: .infinity, minHeight: 110)
        .hidden()
        .overlay {
          GeometryReader { proxy in
            RoundedRectangle(cornerRadius: 12)
              .fill(Color.accentColor.opacity(0.06))
              .overlay {
                RoundedRectangle(cornerRadius: 12)
                  .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 2, dash: [8, 5]))
              }
              .overlay {
                Label("Vùng cần thay", systemImage: "viewfinder")
                  .font(.headline).foregroundStyle(.tint).accessibilityIdentifier("frameHole")
              }
              .preference(key: FrameSize.self, value: [slot: proxy.size])
          }
        }.id(slot)
    } else {
      content()
    }
  }
}

struct FrameCanvas: View {
  let slot: Slice
  let groupID: UUID
  let settings: Settings
  @Environment(\.framePreview) private var preview

  var body: some View {
    ScrollViewReader { reader in
      ScrollView {
        VStack(alignment: .leading, spacing: 0) {
          if slot == .detail {
            DetailContent(settings: settings)
          } else if slot.isResult, let group = settings.groups.first(where: { $0.id == groupID }) {
            Results(group: group) {}
          } else {
            Browse(section: .search, settings: settings, immediate: true) {}
          }
        }
      }
      .scrollDisabled(preview?.aligning == true)
      .onChange(of: preview?.aligning) { _, aligning in
        if aligning == true, let preview { reader.scrollTo(preview.selected, anchor: .center) }
      }
      .task(id: slot) {
        await Task.yield()
        if let preview {
          reader.scrollTo(preview.selected, anchor: .center)
        } else {
          reader.scrollTo(slot, anchor: .center)
        }
      }
    }
    .environment(\.openURL, OpenURLAction { _ in .handled })
  }
}

// Coordinates are fractions of the unscaled, orientation-corrected source.
extension CGRect {
  func centeredCrop(width w: CGFloat, height h: CGFloat) -> CGRect {
    let width = min(1, w)
    let height = min(1, h)
    return CGRect(
      x: min(1 - width, max(0, midX - width / 2)),
      y: min(1 - height, max(0, midY - height / 2)), width: width, height: height)
  }

  func fitting(aspect: CGFloat, image: CGImage) -> CGRect {
    let ratio = aspect * CGFloat(image.height) / CGFloat(image.width)
    return centeredCrop(width: min(width, height * ratio), height: min(height, width / ratio))
  }

  func zoomed(to value: CGFloat) -> CGRect {
    let scale = 1 / (max(width, height) * value)
    return centeredCrop(width: width * scale, height: height * scale)
  }
}

struct AlignedPhoto: View {
  let image: CGImage
  @Binding var rect: CGRect
  @State private var initial: CGRect?

  var body: some View {
    Color.clear
      .aspectRatio(
        CGFloat(image.width) * rect.width / (CGFloat(image.height) * rect.height), contentMode: .fit
      )
      .overlay {
        GeometryReader { proxy in
          let width = proxy.size.width / rect.width
          let height = proxy.size.height / rect.height
          Image(decorative: image, scale: 1).resizable()
            .frame(width: width, height: height)
            .offset(x: -rect.minX * width, y: -rect.minY * height)
        }
      }
      .clipped()
      .overlay { Rectangle().strokeBorder(Color.accentColor, lineWidth: 2).allowsHitTesting(false) }
      .contentShape(Rectangle())
      .overlay {
        GeometryReader { proxy in
          Color.clear.contentShape(Rectangle())
            .gesture(
              DragGesture(minimumDistance: 1)
                .onChanged { value in
                  let start = initial ?? rect
                  initial = start
                  let x =
                    start.minX - value.translation.width * start.width / max(1, proxy.size.width)
                  let y =
                    start.minY - value.translation.height * start.height / max(1, proxy.size.height)
                  rect.origin = CGPoint(
                    x: min(1 - start.width, max(0, x)), y: min(1 - start.height, max(0, y)))
                }
                .onEnded { _ in initial = nil })
        }
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("Kéo ảnh trong khung")
      .accessibilityIdentifier("alignedPhoto")
  }
}
