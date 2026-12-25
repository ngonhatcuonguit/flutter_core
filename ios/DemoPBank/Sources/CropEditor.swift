import SwiftUI

struct CropEditor: View {
  let request: ImportRequest
  let draft: Settings
  var apply: (Settings, [Slice], ArtworkDestination) -> String?
  @State private var saveError: String?
  @State private var previewing = false
  @State private var aligning = false
  @State private var saving = false
  @State private var initialCut: CGRect?
  @Environment(\.dismiss) private var dismiss
  @Environment(\.displayScale) private var scale
  @State private var screenshot: Screenshot?
  @State private var slot = Slice.recommended
  @State private var groupID = UUID()
  @State private var cuts = [Slice: CGRect]()
  @State private var paired = false
  @State private var append = false
  @State private var failed = false
  @State private var ids = Dictionary(uniqueKeysWithValues: Slice.allCases.map { ($0, UUID()) })

  // A batch belongs to a keyword group, but each shot can show a different
  // part of the result. Replacing a specific image keeps its current slot.
  private var resultBatch: Bool { request.groupID != nil && request.slot == nil }

  private var targets: [Slice] {
    guard paired else { return [slot] }
    if slot == .recommended || slot == .categories { return [.recommended, .categories] }
    if slot == .before || slot == .payPay { return [.before, .payPay] }
    return [slot]
  }

  private var rect: Binding<CGRect> {
    Binding(get: { cuts[slot] ?? .zero }, set: { cuts[slot] = $0 })
  }

  private var overlap: Bool {
    guard targets.count == 2, let first = cuts[targets[0]], let second = cuts[targets[1]] else {
      return false
    }
    return first.maxY > second.minY + 0.00001
  }

  var body: some View {
    NavigationStack {
      GeometryReader { proxy in
        if let screenshot {
          ScrollView {
            VStack(alignment: .leading, spacing: 14) {
              destination(screenshot)
              if let cut = cuts[slot] {
                CutControl(image: screenshot.image, rect: rect)
                  .id(slot)
                metrics(screenshot, cut: cut, width: proxy.size.width)
              }
              HStack {
                Button("Cắt tự động", systemImage: "wand.and.stars") {
                  cuts[slot] = screenshot.suggestions[slot]
                }
                Spacer()
                Button("Toàn ảnh") { cuts[slot] = CGRect(x: 0, y: 0, width: 1, height: 1) }
              }.font(.subheadline)
              if overlap {
                Label(
                  "Hai vùng chồng lên nhau. Hãy chỉnh lại mép trên hoặc dưới.",
                  systemImage: "exclamationmark.triangle"
                )
                .font(.footnote).foregroundStyle(.orange)
              }
              Button {
                previewing = true
              } label: {
                Label("Xem trước khi ghép", systemImage: "rectangle.on.rectangle")
                  .frame(maxWidth: .infinity)
              }.buttonStyle(.bordered).disabled(overlap)
              Text("Ảnh chỉ được lưu khi bạn bấm Lưu ảnh trên màn hình xem trước.")
                .font(.footnote).foregroundStyle(.secondary)
            }.padding(.horizontal, 20).padding(.vertical, 12)
          }
        } else if failed {
          ContentUnavailableView(
            "Không đọc được ảnh", systemImage: "photo.badge.exclamationmark",
            description: Text("Hãy chọn một ảnh chụp khác hoặc kiểm tra dung lượng máy."))
        } else {
          ProgressView("Đang tìm vùng nội dung…").frame(maxWidth: .infinity, maxHeight: .infinity)
        }
      }
      .navigationTitle("Cắt ảnh").navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("Hủy") { dismiss() }.accessibilityIdentifier("cancelCrop")
        }
        ToolbarItem(placement: .confirmationAction) {
          Button("Xem trước") { previewing = true }
            .disabled(screenshot == nil || overlap).accessibilityIdentifier("previewCrop")
        }
      }
      .navigationDestination(isPresented: $previewing) {
        if let screenshot { preview(screenshot) }
      }
      .task {
        guard screenshot == nil else { return }
        do {
          let input = request
          let shot = try await Task.detached(priority: .userInitiated) {
            try await Screenshot(input)
          }.value
          guard !Task.isCancelled else { return }
          let fallback: Slice = resultBatch ? .after : .recommended
          slot = input.slot ?? (shot.foundPayPay ? .payPay : fallback)
          groupID =
            input.groupID ?? draft.result(for: "PayPay")?.id ?? draft.groups.first?.id ?? groupID
          cuts = shot.suggestions
          if let old = input.picture {
            ids[slot] = old.id
            if !input.isNewSource, let pixels = shot.original.pixelRect {
              cuts[slot] = pixels.applying(
                .init(scaleX: 1 / CGFloat(shot.image.width), y: 1 / CGFloat(shot.image.height)))
            }
          }
          let hasPrefix = (cuts[.before]?.maxY ?? 1) < (cuts[.payPay]?.minY ?? 0)
          paired =
            input.slot == nil
            && ((!resultBatch && shot.foundHome) || (shot.foundPayPay && hasPrefix))
          append = input.frame == nil && (resultBatch || input.slot != nil) && input.picture == nil
          screenshot = shot
          if input.frame != nil {
            previewing = true
          }
        } catch { failed = true }
      }
    }
  }

  @ViewBuilder private func destination(_ shot: Screenshot) -> some View {
    if request.slot == nil {
      HStack {
        Text("Vùng ảnh").font(.headline)
        Spacer()
        Picker("Vùng ảnh", selection: $slot) {
          ForEach(Slice.allCases.filter { !resultBatch || $0.isResult }) { item in
            Text(item.title).tag(item)
          }
        }.labelsHidden().accessibilityIdentifier("cropTarget")
      }
      .onChange(of: slot) { old, new in
        if old.isResult != new.isResult || new == .detail || new == .after { paired = false }
      }
      if !resultBatch && slot.isResult && draft.groups.count > 1 {
        Picker("Cụm kết quả", selection: $groupID) {
          ForEach(draft.groups) { group in Text(group.suggestions.first ?? "Cụm mới").tag(group.id)
          }
        }.pickerStyle(.menu)
      }
      if slot == .recommended || slot == .categories {
        Toggle("Tách cả おすすめ và 閲覧", isOn: $paired).accessibilityIdentifier("pairHome")
      } else if slot == .before || slot == .payPay {
        Toggle("Ghép cả phần trước và ảnh PayPay", isOn: $paired)
      }
    } else {
      Text(slot.title).font(.headline)
    }
    if targets.count == 2 {
      Picker("Chỉnh khung", selection: $slot) {
        ForEach(targets) { item in
          Text(
            item == .recommended
              ? "おすすめ" : item == .categories ? "閲覧" : item == .before ? "Phía trên" : "PayPay"
          ).tag(item)
        }
      }.pickerStyle(.segmented)
    }
    if request.frame == nil && request.picture == nil
      && targets.contains(where: { !draft[$0, groupID].isEmpty })
    {
      Picker("Cách ghép", selection: $append) {
        Text("Thay cả vùng").tag(false)
        Text("Nối ở dưới").tag(true)
      }.pickerStyle(.segmented)
    }
    Text(hint(shot)).font(.footnote).foregroundStyle(.secondary)
  }

  private func hint(_ shot: Screenshot) -> String {
    switch slot {
    case .recommended, .categories:
      return shot.foundHome
        ? "Đã tìm thấy hai danh sách. Chọn từng khung để kiểm tra. Tiêu đề do app hiển thị."
        : "Kiểm tra mép cắt. Chỉ giữ nội dung bên dưới tiêu đề, bỏ thanh tìm kiếm và thanh tab."
    case .before: return "Giữ nội dung dưới thanh tìm kiếm, dừng trước biểu tượng PayPay."
    case .payPay:
      return (shot.foundPayPay ? "Đã tìm thấy PayPay. " : "Chưa nhận ra tên PayPay. ")
        + "Chỉ giữ phần dưới hàng ứng dụng. Tên và nút Mở được giữ riêng."
    case .after:
      return "Chọn phần tiếp theo dưới ảnh PayPay. Bỏ thanh tab và nội dung trùng với ảnh trước."
    case .detail: return "Chỉ giữ vùng minh họa. App hiển thị riêng tiêu đề, nút Mở và mô tả."
    }
  }

  @ViewBuilder private func metrics(_ shot: Screenshot, cut: CGRect, width: CGFloat) -> some View {
    if let pixels = shot.picture(for: cut, id: shot.original.id).pixelRect {
      let frameWidth = max(1, width - 2 * slot.inset)
      let frameHeight = (pixels.height * frameWidth / pixels.width).rounded()
      VStack(alignment: .leading, spacing: 5) {
        Text(
          "\(Int(pixels.width)) × \(Int(pixels.height)) px  →  \(Int(frameWidth)) × \(Int(frameHeight)) pt"
        )
        .monospacedDigit().accessibilityIdentifier("cropSize")
        if pixels.width < frameWidth * scale * 0.9 {
          Label("Ảnh phải phóng lớn, chữ có thể mờ.", systemImage: "exclamationmark.triangle")
            .foregroundStyle(.orange)
        } else if slot == .recommended && abs(frameHeight - 218) > 35 {
          Label(
            "Chiều cao khác danh sách 3 ứng dụng. Kiểm tra hàng đầu và cuối.",
            systemImage: "exclamationmark.triangle"
          )
          .foregroundStyle(.orange)
        } else {
          Label("Giữ tỉ lệ gốc, tự điều chỉnh chiều cao.", systemImage: "aspectratio")
            .foregroundStyle(.secondary)
        }
      }.font(.footnote)
    }
  }

  private func updated(_ shot: Screenshot) -> Settings {
    var next = draft
    for target in targets {
      guard let cut = cuts[target], let id = ids[target] else { continue }
      let picture = shot.picture(for: cut, id: id)
      var list = next[target, groupID]
      if let old = request.picture, let index = list.firstIndex(where: { $0.id == old.id }) {
        list[index] = picture
      } else if append {
        list.append(picture)
      } else {
        list = [picture]
      }
      next[target, groupID] = list
    }
    return next
  }

  private func previewWarning(_ shot: Screenshot) -> String? {
    if overlap { return "Hai vùng đang chồng nhau. Hãy chỉnh lại trước khi lưu." }
    guard request.frame != nil else { return nil }
    if shot.foundPayPay && (slot == .recommended || slot == .categories) {
      return "Ảnh có hàng PayPay. Kiểm tra lại vùng đã chọn hoặc chọn ảnh khác."
    }
    if shot.foundHome && (slot.isResult || slot == .detail) {
      return "Ảnh có danh sách Đề xuất và Danh mục. Hãy kiểm tra lại vùng PayPay."
    }
    if slot == .payPay && !shot.foundPayPay && shot.suggestions[slot]?.height != 1 {
      return "Chưa nhận ra hàng PayPay. Chạm Cắt ảnh để kiểm tra mép."
    }
    return nil
  }

  private func preview(_ shot: Screenshot) -> some View {
    FrameCanvas(slot: slot, groupID: groupID, settings: updated(shot))
      .environment(
        \.framePreview,
        FramePreview(shot: shot, selected: ids[slot]!, rect: rect, aligning: aligning)
      )
      .navigationTitle("Xem trước").navigationBarTitleDisplayMode(.inline)
      .navigationBarBackButtonHidden(saving)
      .toolbar {
        ToolbarItem(placement: .confirmationAction) {
          Button("Lưu ảnh") { confirm(shot) }
            .disabled(saving || overlap || aligning).accessibilityIdentifier("saveCrop")
        }
      }
      .safeAreaInset(edge: .bottom, spacing: 0) {
        VStack(spacing: 10) {
          if aligning {
            alignmentControls(shot)
          } else {
            Text(targets.map(\.title).joined(separator: " + "))
              .font(.subheadline.weight(.semibold)).multilineTextAlignment(.center)
            if let warning = previewWarning(shot) {
              Label(warning, systemImage: "exclamationmark.triangle")
                .font(.footnote).foregroundStyle(.orange).accessibilityIdentifier("frameWarning")
            }
            if request.frame != nil && !draft[slot, groupID].isEmpty {
              Text("Lưu ảnh sẽ thay toàn bộ vùng này.").font(.footnote).foregroundStyle(.secondary)
            }
            HStack {
              Button("Hủy", role: .cancel) { dismiss() }.accessibilityIdentifier("cancelPreview")
              Spacer()
              Button("Cắt ảnh") { previewing = false }.accessibilityIdentifier("editCrop")
              Button("Căn ảnh", systemImage: "viewfinder") {
                initialCut = rect.wrappedValue
                aligning = true
              }.buttonStyle(.borderedProminent).accessibilityIdentifier("alignCrop")
            }
          }
        }.padding().background(.bar)
      }
      .onDisappear { aligning = false }
      .disabled(saving)
      .overlay {
        if saving {
          ProgressView("Đang lưu…").padding().background(
            .regularMaterial, in: .rect(cornerRadius: 16))
        }
      }
      .alert(
        "Chưa lưu được",
        isPresented: Binding(
          get: { saveError != nil }, set: { if !$0 { saveError = nil } })
      ) {
        Button("Đóng", role: .cancel) {}
      } message: {
        Text(saveError ?? "")
      }
  }

  @ViewBuilder private func alignmentControls(_ shot: Screenshot) -> some View {
    let zoom = Binding<CGFloat>(
      get: { 1 / max(rect.wrappedValue.width, rect.wrappedValue.height) },
      set: { rect.wrappedValue = rect.wrappedValue.zoomed(to: $0) })
    Text("Kéo ảnh bên trong viền xanh để căn vị trí.").font(.footnote).foregroundStyle(.secondary)
    HStack {
      Image(systemName: "minus.magnifyingglass")
      Slider(value: zoom, in: 1...max(5, zoom.wrappedValue))
        .accessibilityLabel("Thu phóng").accessibilityIdentifier("frameZoom")
      Image(systemName: "plus.magnifyingglass")
    }
    HStack {
      Button("Đặt lại") {
        if let initialCut { rect.wrappedValue = initialCut }
      }
      Spacer()
      if let aspect = request.frame?.aspect, aspect > 0 {
        Button("Khớp khung") {
          rect.wrappedValue = rect.wrappedValue.fitting(aspect: aspect, image: shot.image)
        }.accessibilityIdentifier("fitFrame")
        Spacer()
      }
      Button("Xong") { aligning = false }.buttonStyle(.borderedProminent)
        .accessibilityIdentifier("finishAlignment")
    }
  }

  private func confirm(_ shot: Screenshot) {
    guard !saving, !aligning, !overlap else { return }
    saving = true
    let destination = ArtworkDestination(slot: slot, groupID: groupID)
    let next = updated(shot)
    Task {
      defer { saving = false }
      if request.isNewSource {
        do {
          try await Task.detached(priority: .userInitiated) { try shot.writeSource() }.value
        } catch {
          saveError = "Không thể lưu ảnh. Hãy kiểm tra dung lượng trống."
          return
        }
      }
      saveError = apply(next, targets, destination)
      if saveError == nil {
        dismiss()
      } else if request.isNewSource {
        try? FileManager.default.removeItem(at: shot.original.url)
      }
    }
  }
}

private struct CutControl: View {
  let image: CGImage
  @Binding var rect: CGRect
  @State private var selected = Edge.top
  @State private var initial: CGRect?

  enum Edge: String, CaseIterable {
    case top = "Trên"
    case bottom = "Dưới"
    case left = "Trái"
    case right = "Phải"
    var vertical: Bool { self == .top || self == .bottom }
    func value(_ rect: CGRect) -> CGFloat {
      switch self {
      case .top: rect.minY
      case .bottom: rect.maxY
      case .left: rect.minX
      case .right: rect.maxX
      }
    }
  }

  private func pixels(_ edge: Edge) -> CGFloat {
    CGFloat(edge.vertical ? image.height : image.width)
  }

  private func set(_ edge: Edge, _ value: CGFloat, in rect: CGRect) {
    let p = pixels(edge)
    let v = min(1, max(0, (value * p).rounded() / p))
    let gap = min(1, 12 / p)
    var x = rect.minX
    var y = rect.minY
    var right = rect.maxX
    var bottom = rect.maxY
    switch edge {
    case .top: y = min(bottom - gap, v)
    case .bottom: bottom = max(y + gap, v)
    case .left: x = min(right - gap, v)
    case .right: right = max(x + gap, v)
    }
    self.rect = CGRect(x: x, y: y, width: right - x, height: bottom - y)
  }

  var body: some View {
    let ratio = CGFloat(image.width) / CGFloat(image.height)
    Image(decorative: image, scale: 1)
      .resizable().aspectRatio(ratio, contentMode: .fit)
      .overlay {
        GeometryReader { proxy in
          let size = proxy.size
          let box = rect.applying(.init(scaleX: size.width, y: size.height))
          Path { path in
            path.addRect(CGRect(origin: .zero, size: size))
            path.addRect(box)
          }.fill(.black.opacity(0.55), style: FillStyle(eoFill: true))
          Rectangle().stroke(.white, lineWidth: 1).frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY)
          ForEach(Edge.allCases, id: \.self) { edge in
            Capsule().fill(selected == edge ? Color.orange : Color.blue)
              .frame(width: edge.vertical ? 32 : 6, height: edge.vertical ? 6 : 32)
              .shadow(radius: 1)
              .frame(width: 44, height: 44).contentShape(Rectangle())
              .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .global)
                  .onChanged { drag in
                    let baseline = initial ?? rect
                    initial = baseline
                    selected = edge
                    let delta =
                      edge.vertical
                      ? drag.translation.height / size.height : drag.translation.width / size.width
                    set(edge, edge.value(baseline) + delta, in: baseline)
                  }.onEnded { _ in initial = nil }
              )
              .position(
                x: edge.vertical ? box.midX : edge.value(rect) * size.width,
                y: edge.vertical ? edge.value(rect) * size.height : box.midY)
          }
        }
      }
      .frame(maxWidth: .infinity, maxHeight: 340).padding(.vertical, 8)
    Picker("Chỉnh mép", selection: $selected) {
      ForEach(Edge.allCases, id: \.self) { edge in Text(edge.rawValue).tag(edge) }
    }.pickerStyle(.segmented)
    HStack {
      Button {
        nudge(-1)
      } label: {
        Image(systemName: "minus.circle").font(.title2)
      }
      .accessibilityLabel("Giảm 1 pixel")
      Slider(
        value: Binding(get: { selected.value(rect) }, set: { set(selected, $0, in: rect) }),
        in: 0...1
      )
      .accessibilityLabel(selected.rawValue)
      Button {
        nudge(1)
      } label: {
        Image(systemName: "plus.circle").font(.title2)
      }
      .accessibilityLabel("Tăng 1 pixel")
      Text("\(Int((selected.value(rect) * pixels(selected)).rounded())) px").font(
        .caption.monospacedDigit()
      )
      .frame(minWidth: 54, alignment: .trailing)
    }
  }

  private func nudge(_ amount: CGFloat) {
    set(selected, selected.value(rect) + amount / pixels(selected), in: rect)
  }
}
