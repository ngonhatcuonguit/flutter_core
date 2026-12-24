import PhotosUI
import SwiftUI

struct Configuration: View {
  @State var draft: Settings
  var onSave: (Settings) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var failure: String?
  @State private var importing = false

  var body: some View {
    NavigationStack {
      List {
        NavigationLink {
          Form {
            Section("Ảnh đại diện") {
              PictureList(
                pictures: Binding(
                  get: { draft.avatar.map { [$0] } ?? [] },
                  set: { draft.avatar = $0.first }), importing: $importing, avatar: true)
            }
            Section("Banner") {
              PictureList(pictures: $draft.home, importing: $importing)
              delay("Thời gian chờ", value: $draft.homeDelay)
            }
          }.navigationTitle("Ảnh trang chủ")
        } label: {
          menu("Ảnh trang chủ", "Thay ảnh đại diện và sắp xếp các banner.")
        }.accessibilityIdentifier("homeSettings")
        NavigationLink {
          resultsEditor
        } label: {
          menu("Tìm kiếm & kết quả", "Từ khóa gợi ý, ảnh kết quả và vị trí của PayPay.")
        }.accessibilityIdentifier("resultSettings")
        NavigationLink {
          Form {
            Section("Ảnh màn chi tiết") {
              PictureList(pictures: $draft.details, importing: $importing)
            }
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
    .disabled(importing)
    .overlay {
      if importing {
        ProgressView("Đang nhập ảnh…").padding().background(
          .regularMaterial, in: .rect(cornerRadius: 20))
      }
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
              Section {
                Stepper(
                  "Đặt PayPay sau \(group.rowIndex) ảnh", value: $group.rowIndex,
                  in: 0...group.pictures.count)
                PictureList(pictures: $group.pictures, importing: $importing)
                  .onChange(of: group.pictures.count) { _, count in
                    group.rowIndex = min(count, group.rowIndex)
                  }
              } header: {
                Text("Ảnh kết quả")
              } footer: {
                Text(
                  "Dùng Cắt ảnh để bỏ thanh tìm kiếm, các tab và hàng PayPay cũ. Chọn vị trí chèn hàng PayPay có nút Mở. Các ảnh khác chỉ dùng để hiển thị."
                )
              }
            }.navigationTitle("Cụm kết quả")
          } label: {
            LabeledContent(
              group.suggestions.first ?? "Cụm mới", value: "\(group.pictures.count) ảnh")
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

private struct PictureList: View {
  @Binding var pictures: [Picture]
  @Binding var importing: Bool
  var avatar = false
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
          Button("Đổi ảnh") {
            replace = photo.id
            selecting = true
          }
          Button("Xóa", role: .destructive) {
            let id = photo.id
            pictures.removeAll { $0.id == id }
          }
        }.buttonStyle(.borderless)
        if !avatar {
          DisclosureGroup("Cắt ảnh") {
            trim("Trên", $photo.top, opposite: photo.bottom)
            trim("Dưới", $photo.bottom, opposite: photo.top)
          }
        }
      }.padding(.vertical, 6)
    }
    if !avatar || pictures.isEmpty {
      Button("Thêm ảnh", systemImage: "photo.badge.plus") {
        replace = nil
        selecting = true
      }.accessibilityIdentifier("addPhoto")
    }
    // A separate host keeps the picker alive when the last image is replaced.
    Color.clear.frame(height: 0).listRowInsets(.init()).listRowSeparator(.hidden)
      .photosPicker(
        isPresented: $selecting, selection: $picked,
        maxSelectionCount: avatar || replace != nil ? 1 : 20,
        selectionBehavior: .ordered, matching: .images
      )
      .onChange(of: picked) { _, selection in
        guard !selection.isEmpty else { return }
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
