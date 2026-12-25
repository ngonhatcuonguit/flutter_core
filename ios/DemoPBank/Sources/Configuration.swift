import PhotosUI
import SwiftUI

struct Configuration: View {
  @State var draft: Settings
  var onSave: (Settings) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var failure: String?
  @State private var importing = false
  @State private var request: ImportRequest?
  @State private var queue = [ImportRequest]()
  @ObservedObject private var inbox = ScreenshotInbox.shared

  var body: some View {
    NavigationStack {
      List {
        Section {
          CaptureButton(title: "Nạp ảnh chụp màn hình", request: $request)
            .accessibilityIdentifier("importScreenshot")
        } footer: {
          Text(
            "Chọn ảnh nguyên màn hình để tách danh sách hoặc ảnh PayPay. Trong Phím tắt, bạn cũng có thể nối “Chụp ảnh màn hình” với “Nạp ảnh vào App Store Demo”."
          )
        }
        NavigationLink {
          Form {
            Section("Ảnh đại diện") {
              PictureList(
                pictures: Binding(
                  get: { draft.avatar.map { [$0] } ?? [] },
                  set: { draft.avatar = $0.first }), importing: $importing, avatar: true)
            }
            region(.recommended)
            region(.categories)
            if !draft.home.isEmpty {
              Section {
                PictureList(pictures: $draft.home, importing: $importing)
              } header: {
                Text("Banner cũ")
              } footer: {
                Text("Banner cũ chỉ hiển thị khi cả hai danh sách ở trên đều trống.")
              }
            }
            Section { delay("Thời gian chờ", value: $draft.homeDelay) }
          }.navigationTitle("Ảnh trang chủ")
        } label: {
          menu("Ảnh trang chủ", "Ảnh đại diện, おすすめ và 閲覧.")
        }.accessibilityIdentifier("homeSettings")
        NavigationLink {
          resultsEditor
        } label: {
          menu("Tìm kiếm & kết quả", "Từ khóa gợi ý, ảnh kết quả và vị trí của PayPay.")
        }.accessibilityIdentifier("resultSettings")
        NavigationLink {
          Form {
            region(.detail)
            Section("Mô tả") {
              TextField("Mô tả", text: $draft.description, axis: .vertical).lineLimit(3...10)
            }
            Section("Hướng dẫn") {
              TextField("Hướng dẫn", text: $draft.instructions, axis: .vertical).lineLimit(3...10)
            }
          }.navigationTitle("Màn chi tiết")
        } label: {
          menu("Màn chi tiết", "Ảnh, mô tả và hướng dẫn khi chạm vào PayPay.")
        }
      }
      .navigationTitle("Cấu hình")
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Hủy") { dismiss() }
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Lưu") { save() }.accessibilityIdentifier("saveSettings")
        }
      }
      .alert(
        "Chưa lưu được",
        isPresented: Binding(
          get: { failure != nil },
          set: { if !$0 { failure = nil } })
      ) {
        Button("Đóng") { failure = nil }
      } message: {
        Text(failure ?? "")
      }
    }
    .onChange(of: inbox.pending?.id, initial: true) { _, _ in receiveScreenshot() }
    .fullScreenCover(item: $request, onDismiss: receiveScreenshot) { input in
      CropEditor(request: input, draft: $draft)
    }
    .disabled(importing)
    .overlay {
      if importing {
        ProgressView("Đang nhập ảnh…").padding().background(
          .regularMaterial, in: .rect(cornerRadius: 20))
      }
    }
  }

  private func receiveScreenshot() {
    guard request == nil else { return }
    if !queue.isEmpty {
      request = queue.removeFirst()
    } else if let incoming = inbox.pending {
      request = incoming
      inbox.pending = nil
    }
  }

  private func region(_ slot: Slice, group: UUID? = nil) -> some View {
    let id = group ?? draft.groups.first?.id ?? UUID()
    return Section(slot.title) {
      PictureList(
        pictures: $draft[slot, id], importing: $importing,
        crop: $request, slot: { _ in slot }, groupID: id)
    }
  }

  private func menu(_ title: String, _ subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(title).font(.headline)
      Text(subtitle).foregroundStyle(.secondary).font(.subheadline)
    }.padding(.vertical, 8)
  }

  private func delay(_ label: String, value: Binding<Int>) -> some View {
    Stepper("\(label) · \(value.wrappedValue) ms", value: value, in: 0...5000, step: 20)
  }

  private var resultsEditor: some View {
    Form {
      Section { delay("Thời gian chờ", value: $draft.searchDelay) }
      Section {
        ForEach($draft.groups) { $group in
          NavigationLink {
            Form {
              Section {
                TextField("PayPay, PayPay銀行", text: $group.keywords, axis: .vertical)
                  .lineLimit(2...8).autocorrectionDisabled()
                  .accessibilityIdentifier("keywords")
              } header: {
                Text("Từ khóa và gợi ý")
              } footer: {
                Text(
                  "Phân cách bằng dấu phẩy hoặc xuống dòng. Khi gõ, các gợi ý được lọc theo ký tự đầu."
                )
              }
              NavigationLink("Xem trước kết quả") {
                ScrollView {
                  VStack(spacing: 0) {
                    Results(group: group) {}
                      .allowsHitTesting(false)
                  }
                }
                .navigationTitle("Xem trước kết quả")
                .navigationBarTitleDisplayMode(.inline)
              }
              region(.payPay, group: group.id)
              Section {
                Stepper(
                  "Đặt PayPay sau \(group.rowIndex) ảnh", value: $group.rowIndex,
                  in: 0...group.pictures.count)
                PictureList(
                  pictures: $group.pictures, importing: $importing, crop: $request,
                  slot: { index in index < group.rowIndex ? .before : .after },
                  groupID: group.id,
                  enqueue: { items in
                    queue = items.map { ImportRequest(item: $0, groupID: group.id) }
                    receiveScreenshot()
                  }, removedBefore: { group.rowIndex = max(0, group.rowIndex - 1) }
                )
                .onChange(of: group.pictures.count) { _, count in
                  group.rowIndex = min(count, group.rowIndex)
                }
              } header: {
                Text("Trước và sau PayPay")
              } footer: {
                Text(
                  "Chọn nhiều ảnh theo thứ tự, cắt từng ảnh rồi chỉnh vị trí hàng có nút Mở. Để tách cùng lúc phần trước và ảnh PayPay, dùng Nạp ảnh chụp màn hình ở trang Cấu hình."
                )
              }
            }.navigationTitle("Cụm kết quả")
          } label: {
            LabeledContent(
              group.suggestions.first ?? "Cụm mới",
              value: "\(group.pictures.count + (group.payPay?.count ?? 0)) ảnh")
          }
          .accessibilityIdentifier("group-\(group.id)")
          .deleteDisabled(draft.groups.count == 1)
        }.onDelete { draft.groups.remove(atOffsets: $0) }
        Button("Thêm cụm kết quả", systemImage: "plus") { draft.groups.append(ResultGroup()) }
      } header: {
        Text("Cụm kết quả")
      } footer: {
        Text("Từ khóa dài hơn được ưu tiên. Vuốt sang trái để xóa một cụm.")
      }
    }.navigationTitle("Tìm kiếm & kết quả")
  }

  private func save() {
    guard draft.groups.allSatisfy({ !$0.suggestions.isEmpty }) else {
      failure = "Mỗi cụm kết quả cần ít nhất một từ khóa."
      return
    }
    var aliases = Set<String>()
    for group in draft.groups {
      let keys = Set(group.suggestions.map(ResultGroup.key))
      guard aliases.isDisjoint(with: keys) else {
        failure = "Một từ khóa đang nằm trong nhiều cụm. Hãy giữ mỗi từ khóa trong một cụm."
        return
      }
      aliases.formUnion(keys)
    }
    guard aliases.contains("paypay") else {
      failure = "Hãy giữ từ khóa PayPay trong một cụm kết quả."
      return
    }
    do {
      try draft.save()
      onSave(draft)
      dismiss()
    } catch {
      failure = "Không thể ghi cấu hình trên thiết bị. Hãy kiểm tra dung lượng trống."
    }
  }
}

private struct CaptureButton: View {
  let title: String
  @Binding var request: ImportRequest?
  var slot: Slice?
  var groupID: UUID?
  var replace: Picture?
  @State private var selection: PhotosPickerItem?

  var body: some View {
    PhotosPicker(selection: $selection, matching: .images, preferredItemEncoding: .current) {
      Label(title, systemImage: "photo.badge.plus")
    }
    .onChange(of: selection) { _, item in
      guard let item else { return }
      selection = nil
      request = ImportRequest(item: item, picture: replace, slot: slot, groupID: groupID)
    }
  }
}

private struct PictureList: View {
  @Binding var pictures: [Picture]
  @Binding var importing: Bool
  var avatar = false
  var crop: Binding<ImportRequest?>?
  var slot: ((Int) -> Slice)?
  var groupID: UUID?
  var enqueue: (([PhotosPickerItem]) -> Void)?
  var removedBefore: (() -> Void)?
  @State private var picked = [PhotosPickerItem]()
  @State private var replace: UUID?
  @State private var selecting = false
  @State private var error = false

  var body: some View {
    ForEach($pictures) { $photo in
      VStack(spacing: 12) {
        PhotoView(picture: photo)
          .frame(maxWidth: .infinity, maxHeight: avatar ? 88 : 208)
        HStack(spacing: 18) {
          if !avatar {
            Button {
              move(photo, by: -1)
            } label: {
              Image(systemName: "arrow.up")
            }
            .disabled(pictures.first == photo).accessibilityLabel("Lên")
            Button {
              move(photo, by: 1)
            } label: {
              Image(systemName: "arrow.down")
            }
            .disabled(pictures.last == photo).accessibilityLabel("Xuống")
          }
          Spacer()
          if let crop, let slot {
            let target = slot(pictures.firstIndex(where: { $0.id == photo.id }) ?? 0)
            CaptureButton(
              title: "Đổi ảnh", request: crop, slot: target,
              groupID: groupID, replace: photo
            )
            .labelStyle(.titleOnly)
            Button("Cắt ảnh") {
              crop.wrappedValue = ImportRequest(picture: photo, slot: target, groupID: groupID)
            }.accessibilityIdentifier("recrop-" + target.rawValue)
          } else {
            Button("Đổi ảnh") {
              replace = photo.id
              selecting = true
            }
          }
          Button("Xóa", role: .destructive) {
            let id = photo.id
            let before = slot?(pictures.firstIndex(where: { $0.id == id }) ?? 0) == .before
            pictures.removeAll { $0.id == id }
            if before { removedBefore?() }
          }
        }.buttonStyle(.borderless)
        if !avatar && crop == nil {
          DisclosureGroup("Cắt ảnh") {
            trim("Trên", $photo.top, opposite: photo.bottom)
            trim("Dưới", $photo.bottom, opposite: photo.top)
          }
        }
      }.padding(.vertical, 6)
    }
    if let crop, let slot, enqueue == nil {
      CaptureButton(title: "Thêm ảnh", request: crop, slot: slot(0), groupID: groupID)
        .accessibilityIdentifier("add-" + slot(0).rawValue)
    } else if (avatar && pictures.isEmpty) || enqueue != nil {
      Button(enqueue != nil ? "Thêm ảnh kết quả" : "Thêm ảnh", systemImage: "photo.badge.plus") {
        replace = nil
        selecting = true
      }.accessibilityIdentifier("addPhoto")
    }
    // A separate host keeps the picker alive when the last image is replaced.
    Color.clear.frame(height: 0).listRowInsets(.init()).listRowSeparator(.hidden)
      .photosPicker(
        isPresented: $selecting, selection: $picked,
        maxSelectionCount: avatar || replace != nil ? 1 : 20,
        selectionBehavior: .ordered, matching: .images, preferredItemEncoding: .current
      )
      .onChange(of: picked) { _, selection in
        guard !selection.isEmpty else { return }
        if let enqueue {
          picked = []
          enqueue(selection)
          return
        }
        importing = true
        Task {
          defer {
            picked = []
            importing = false
          }
          do {
            var photos = [Picture]()
            for item in selection {
              photos.append(try await Picture.read(item))
            }
            if let replace, let index = pictures.firstIndex(where: { $0.id == replace }) {
              pictures[index] = photos[0]
            } else {
              pictures += photos
            }
          } catch { self.error = true }
        }
      }
      .alert("Không thể đọc ảnh. Hãy chọn lại ảnh khác.", isPresented: $error) {
        Button("Đóng", role: .cancel) {}
      }
  }

  private func trim(_ title: String, _ amount: Binding<Double>, opposite: Double) -> some View {
    // Full-screen captures can put the useful card near either edge.
    let limit = min(0.94, (95 - (opposite * 100).rounded()) / 100)
    return HStack {
      Text(title)
      Slider(value: amount, in: 0...limit, step: 0.01)
      Text(amount.wrappedValue, format: .percent).monospacedDigit()
    }
  }

  private func move(_ picture: Picture, by delta: Int) {
    if let index = pictures.firstIndex(of: picture), pictures.indices.contains(index + delta) {
      pictures.swapAt(index, index + delta)
    }
  }
}

extension Picture {
  static func read(_ item: PhotosPickerItem) async throws -> Picture {
    guard let data = try await item.loadTransferable(type: Data.self),
      let source = CGImageSourceCreateWithData(data as CFData, nil),
      let cgImage = CGImageSourceCreateThumbnailAtIndex(
        source, 0,
        [
          kCGImageSourceCreateThumbnailFromImageAlways: true,
          kCGImageSourceCreateThumbnailWithTransform: true,
          kCGImageSourceThumbnailMaxPixelSize: 3200,
        ] as CFDictionary),
      let jpeg = UIImage(cgImage: cgImage).jpegData(compressionQuality: 0.95)
    else { throw CocoaError(.fileReadCorruptFile) }
    let picture = Picture(id: UUID())
    try Settings.prepareFolder()
    try jpeg.write(to: picture.url, options: .atomic)
    return picture
  }
}
