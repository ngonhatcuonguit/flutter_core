import SwiftUI

// The bank icon and store previews are bundled outside the Xcode asset catalog.
private func sharedImage(_ name: String) -> Image {
  guard let path = Bundle.main.path(forResource: name, ofType: "png"),
    let image = UIImage(contentsOfFile: path)
  else { return Image(systemName: "photo") }
  return Image(uiImage: image)
}

struct PhotoView: View {
  let picture: Picture
  var fill = false
  @State private var image: UIImage?
  @Environment(\.framePreview) private var preview

  var body: some View {
    Group {
      if let preview, picture.url == preview.shot.original.url {
        if preview.selected == picture.id && preview.aligning {
          AlignedPhoto(image: preview.shot.image, rect: preview.rect)
        } else if let pixels = picture.pixelRect, let cut = preview.shot.image.cropping(to: pixels)
        {
          Image(cut, scale: 1, label: Text("Ảnh minh họa")).resizable().scaledToFit()
        }
      } else if let image {
        Image(uiImage: image).resizable().aspectRatio(contentMode: fill ? .fill : .fit)
          .accessibilityLabel(fill ? "Ảnh đại diện" : "Ảnh minh họa")
      } else if let rect = picture.pixelRect, !fill {
        Color(uiColor: .secondarySystemBackground)
          .aspectRatio(rect.width / rect.height, contentMode: .fit)
      } else {
        Color(uiColor: .secondarySystemBackground)
          .frame(minHeight: 64).overlay { Image(systemName: "photo") }
      }
    }
    .id(picture.id)
    .task(id: picture) {
      guard preview?.shot.original.url != picture.url else { return }
      let photo = picture
      let result = await Task.detached { () -> UIImage? in
        guard let source = UIImage(contentsOfFile: photo.url.path)?.cgImage else { return nil }
        let rect = photo.cropRect(width: source.width, height: source.height)
        guard !rect.isEmpty else { return nil }
        return source.cropping(to: rect).map { UIImage(cgImage: $0) }
      }.value
      if !Task.isCancelled { image = result }
    }
  }
}

private struct SectionHeading: View {
  let title: String

  var body: some View {
    HStack(spacing: 3) {
      Text(title).font(.body.weight(.bold))
      Image(systemName: "chevron.forward")
        .font(.footnote.weight(.bold))
        .foregroundStyle(Color(uiColor: .secondaryLabel))
        .accessibilityHidden(true)
    }
  }
}

private struct StoreActionLabel: View {
  let title: String

  var body: some View {
    Text(title)
      .font(.callout.weight(.semibold))
      .foregroundStyle(Color(uiColor: .systemBlue))
      .fixedSize()
      .padding(.horizontal, 16).padding(.vertical, 6)
      .frame(minWidth: 74, minHeight: 32)
      .background(Color(uiColor: .quaternarySystemFill), in: Capsule())
  }
}

private struct ListingTitle: View {
  let title: String
  let subtitle: String
  @Environment(\.dynamicTypeSize) private var textSize

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      Text(title)
        .font(.callout.weight(.medium))
        .foregroundStyle(Color(uiColor: .label))
        .lineLimit(textSize.isAccessibilitySize ? nil : 2)
      Text(subtitle)
        .font(.footnote)
        .foregroundStyle(Color(uiColor: .secondaryLabel))
        .lineLimit(textSize.isAccessibilitySize ? nil : 1)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct Browse: View {
  let section: StoreSection
  let settings: Settings
  var immediate = false
  var showDetails: () -> Void
  @Environment(\.emptyFrame) private var emptyFrame
  @State private var ready = false

  private var customized: Bool {
    section == .search && (settings.usesSections || !settings.home.isEmpty)
  }

  var body: some View {
    Group {
      if customized && !ready && !immediate {
        Color.clear.frame(height: 1)
      } else if customized && !settings.usesSections && emptyFrame == nil {
        ForEach(settings.home) { photo in PhotoView(picture: photo) }
      } else {
        content
      }
    }
    .task(id: customized) {
      guard customized && !immediate else { return }
      try? await Task.sleep(for: .milliseconds(settings.homeDelay))
      if !Task.isCancelled { ready = true }
    }
  }

  private var content: some View {
    VStack(alignment: .leading, spacing: 14) {
      if section == .today || section == .apps {
        Text(section == .today ? "今日のおすすめ" : "注目のアプリ").font(.title2.bold())
        BankRow(showDetails: showDetails)
        Gallery()
        Divider()
      }
      SectionHeading(title: "おすすめ")
      FrameRegion(slot: .recommended) {
        if section == .search, let pictures = settings.recommended, !pictures.isEmpty {
          strips(pictures, id: "recommendedImage")
        } else {
          apps
        }
      }
      SectionHeading(title: "閲覧").padding(.top, 28)
      FrameRegion(slot: .categories) {
        if section == .search, let pictures = settings.categories, !pictures.isEmpty {
          strips(pictures, id: "categoryImage")
        } else {
          grid
        }
      }
    }
    .padding([.horizontal, .bottom], 20).padding(.top, 18.5)
  }

  private func strips(_ pictures: [Picture], id: String) -> some View {
    LazyVStack(spacing: 0) {
      ForEach(pictures) { photo in
        PhotoView(picture: photo).accessibilityIdentifier(id)
      }
    }
  }

  private var apps: some View {
    VStack(spacing: 8) {
      ForEach(0..<3) { index in
        if index > 0 { Divider().padding(.leading, 72) }
        HStack(spacing: 10) {
          sharedImage(["games", "garage_band", "spotify"][index]).resizable()
            .frame(width: 62, height: 62)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
          ListingTitle(
            title: ["Apple Games", "GarageBand", "Spotify：音楽とポッドキャスト"][index],
            subtitle: ["ゲームをもっと楽しく", "ミュージック", "お気に入りの音楽を聴こう"][index])
          VStack(spacing: 6) {
            StoreActionLabel(title: "入手")
            Text("アプリ内購入").font(.system(size: 8, weight: .medium)).foregroundStyle(.secondary)
          }.offset(y: 7)
        }
      }
    }
  }

  private var grid: some View {
    LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
      ForEach(categories.indices, id: \.self) { index in
        let item = categories[index]
        ZStack(alignment: .bottomLeading) {
          RoundedRectangle(cornerRadius: 12)
            .fill(
              LinearGradient(
                colors: [item.2.opacity(0.43), item.2],
                startPoint: .top, endPoint: .bottom)
            )
            .aspectRatio(1.78, contentMode: .fit)
            .overlay(alignment: .topTrailing) {
              Text(item.1).font(.system(size: 40)).padding(.trailing, 15).padding(.top, 6)
            }
          Text(item.0).font(.callout.weight(.semibold)).foregroundStyle(.white)
            .lineLimit(2).minimumScaleFactor(0.8).padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)

        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
      }
    }
  }

  private var categories: [(String, String, Color)] {
    let blue = Color(red: 0.43, green: 0.63, blue: 0.92)
    let violet = Color(red: 0.49, green: 0.39, blue: 1)
    let green = Color(red: 0.34, green: 0.75, blue: 0.36)
    let orange = Color(red: 0.95, green: 0.57, blue: 0.26)
    let items: [(String, String, Color)] = [
      ("トップダウンロード\nアプリ", "🏆", blue), ("トップダウンロード\nゲーム", "🏆", orange),
      ("トップセールス\nアプリ", "🥇", green), ("トップセールス\nゲーム", "🥇", violet),
      ("ソーシャルネット\nワーキング", "💬", violet), ("ファイナンス", "💳", green),
      ("写真／ビデオ", "📷", .orange), ("ライフスタイル", "🛋️", .pink),
      ("ビジネス", "💼", .blue), ("スポーツ", "⚽️", .orange),
      ("ストラテジー\nゲーム", "🧩", .green), ("雑誌／新聞", "📰", .cyan),
    ]
    if section == .games || section == .arcade { return items.filter { $0.0.contains("ゲーム") } }
    return items
  }
}

struct Results: View {
  @Environment(\.framePreview) private var preview
  let group: ResultGroup
  var showDetails: () -> Void

  var body: some View {
    let position = min(max(0, group.rowIndex), group.pictures.count)
    FrameRegion(slot: .before) {
      ForEach(group.pictures.prefix(position)) { photo in
        PhotoView(picture: photo).accessibilityIdentifier("resultImage")
      }
    }
    VStack(alignment: .leading, spacing: 14) {
      BankRow(showDetails: showDetails)
      FrameRegion(slot: .payPay) {
        if let pictures = group.payPay, !pictures.isEmpty {
          let gallery = VStack(spacing: 0) {
            ForEach(pictures) { photo in
              PhotoView(picture: photo)
            }
          }
          if preview != nil {
            gallery
          } else {
            Button(action: showDetails) { gallery }.buttonStyle(.plain).accessibilityIdentifier(
              "payPayImage")
          }
        } else if group.pictures.allSatisfy({ $0.sourceID != nil }) {
          HStack {
            Label("ファイナンス", systemImage: "folder.fill")
            Spacer()
            Label("日本語", systemImage: "globe")
          }.font(.caption.weight(.semibold)).foregroundStyle(Color(uiColor: .secondaryLabel))
          Button(action: showDetails) { Gallery() }.buttonStyle(.plain)
          Divider()
        }
      }
    }
    .padding(20)
    FrameRegion(slot: .after) {
      ForEach(group.pictures.dropFirst(position)) { photo in
        PhotoView(picture: photo).accessibilityIdentifier("resultImage")
      }
    }
  }
}

private struct BankRow: View {
  @Environment(\.emptyFrame) private var emptyFrame
  @Environment(\.framePreview) private var preview
  var showDetails: (() -> Void)?
  @Environment(\.openURL) private var openURL
  @State private var missing = false

  var body: some View {
    if emptyFrame != nil || preview != nil {
      HStack(spacing: 12) {
        label
        StoreActionLabel(title: "Mở").frame(minHeight: 44)
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel("PayPay銀行 · Hàng minh họa")
      .accessibilityIdentifier(preview == nil ? "guideBankRow" : "previewBankRow")
    } else {
      interactive
    }
  }

  private var interactive: some View {
    HStack(spacing: 12) {
      if let showDetails {
        Button(action: showDetails) { label }.buttonStyle(.plain)
          .accessibilityIdentifier("bankDetail")
      } else {
        label
      }
      Button {
        openURL(URL(string: "jpbankdemo-training-vn://open")!) { accepted in
          missing = !accepted
        }
      } label: {
        StoreActionLabel(title: "Mở")
          .frame(minHeight: 44).contentShape(Rectangle())
      }
      .buttonStyle(.plain)
      .accessibilityIdentifier("openBank")
      .accessibilityLabel("Mở PayPay ngân hàng mô phỏng")
      .alert("Không mở được ứng dụng luyện tập", isPresented: $missing) {
        Button("Đóng", role: .cancel) {}
      } message: {
        Text("Hãy kiểm tra xem ứng dụng luyện tập PayPay銀行 đã được cài trên iPhone này chưa.")
      }
    }
  }

  private var label: some View {
    HStack(spacing: 10) {
      sharedImage("Icon-App-1024x1024@1x").resizable().frame(width: 62, height: 62)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.quaternary, lineWidth: 0.5))
      ListingTitle(title: "PayPay銀行", subtitle: "残高照会・明細・振込の練習")
    }.contentShape(Rectangle())
  }
}

private struct Gallery: View {
  var body: some View {
    HStack(alignment: .top, spacing: 6) {
      ForEach(["04-overview", "07-statement", "08-transfer"], id: \.self) { name in
        sharedImage(name).resizable().scaledToFit()
          .clipShape(RoundedRectangle(cornerRadius: 12))
          .overlay(RoundedRectangle(cornerRadius: 12).stroke(.quaternary, lineWidth: 0.5))
      }
    }
  }
}

struct DetailScreen: View {
  let settings: Settings
  var body: some View {
    ScrollView { DetailContent(settings: settings) }
      .navigationBarTitleDisplayMode(.inline)
      .toolbar { ToolbarItem(placement: .principal) { StoreName() } }
  }
}

struct DetailContent: View {
  let settings: Settings
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      BankRow().padding(.horizontal, 20)
      Divider()
      FrameRegion(slot: .detail) {
        if settings.details.isEmpty {
          Gallery().padding(.horizontal, 20)
        } else {
          VStack(spacing: 0) {
            ForEach(settings.details) { picture in
              PhotoView(picture: picture).accessibilityIdentifier("detailImage").padding(
                .horizontal, picture.left == nil ? 0 : 20)
            }
          }
        }
      }
      VStack(alignment: .leading, spacing: 12) {
        Text(settings.description).font(.callout).lineSpacing(3)
        if !settings.instructions.isEmpty {
          Divider()
          Text("Hướng dẫn").font(.title3.bold())
          Text(settings.instructions).font(.callout).lineSpacing(3)
            .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
      }.padding(.horizontal, 20)
    }
  }
}
