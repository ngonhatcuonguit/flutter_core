import SwiftUI

// These PNGs are shared with Flutter, outside the Xcode asset catalog.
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

  var body: some View {
    Group {
      if let image {
        Image(uiImage: image).resizable().aspectRatio(contentMode: fill ? .fill : .fit)
          .accessibilityLabel(fill ? "Ảnh đại diện" : "Ảnh minh họa")
      } else {
        Color(uiColor: .secondarySystemBackground)
          .frame(minHeight: 64).overlay { Image(systemName: "photo") }
      }
    }
    .task(id: picture) {
      let photo = picture
      let result = await Task.detached { () -> UIImage? in
        guard let source = UIImage(contentsOfFile: photo.url.path)?.cgImage else { return nil }
        let height = CGFloat(source.height)
        let rect = CGRect(
          x: 0, y: height * photo.top, width: CGFloat(source.width),
          height: height * (1 - photo.top - photo.bottom))
        return source.cropping(to: rect).map { UIImage(cgImage: $0) }
      }.value
      if !Task.isCancelled { image = result }
    }
  }
}

private struct SectionHeading: View {
  let title: String

  var body: some View {
    HStack(spacing: 5) {
      Text(title).font(.callout.weight(.semibold))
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
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(Color(uiColor: .systemBlue))
      .fixedSize()
      .padding(.horizontal, 16).padding(.vertical, 6)
      .frame(minWidth: 76, minHeight: 32)
      .background(Color(uiColor: .tertiarySystemFill), in: Capsule())
  }
}

private struct ListingTitle: View {
  let title: String
  let subtitle: String
  @Environment(\.dynamicTypeSize) private var textSize

  var body: some View {
    VStack(alignment: .leading, spacing: 3) {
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
  var showDetails: () -> Void
  @State private var ready = false

  var body: some View {
    if section == .search && !settings.home.isEmpty {
      LazyVStack(spacing: 0) {
        if ready {
          ForEach(settings.home) { photo in
            PhotoView(picture: photo)
          }
        } else {
          Color.clear.frame(height: 1)
        }
      }
      .task(id: settings.home) {
        ready = false
        try? await Task.sleep(for: .milliseconds(settings.homeDelay))
        if !Task.isCancelled { ready = true }
      }
    } else {
      VStack(alignment: .leading, spacing: 15) {
        if section == .today || section == .apps {
          Text(section == .today ? "今日のおすすめ" : "注目のアプリ").font(.title2.bold())
          BankRow(showDetails: showDetails)
          Gallery()
          Divider()
        }
        SectionHeading(title: "おすすめ")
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
              VStack(spacing: 3) {
                StoreActionLabel(title: "入手")
                Text("アプリ内購入").font(.caption2).foregroundStyle(Color(uiColor: .secondaryLabel))
              }
            }
          }
        }
        SectionHeading(title: "閲覧").padding(.top, 20)
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
          ForEach(categories.indices, id: \.self) { index in
            let item = categories[index]
            ZStack(alignment: .bottomLeading) {
              RoundedRectangle(cornerRadius: 12)
                .fill(
                  LinearGradient(
                    colors: [item.2.opacity(0.4), item.2.opacity(0.92)],
                    startPoint: .top, endPoint: .bottom)
                )
                .aspectRatio(1.78, contentMode: .fit)
                .overlay(alignment: .topTrailing) {
                  Text(item.1).font(.system(size: 40)).padding(.trailing, 15).padding(.top, 6)
                }
              Text(item.0).font(.callout.weight(.semibold)).foregroundStyle(.white)
                .lineLimit(2).minimumScaleFactor(0.8).padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                  LinearGradient(
                    colors: [.clear, .black.opacity(0.24)],
                    startPoint: .top, endPoint: .bottom))
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
          }
        }
      }
      .padding(20)
    }
  }

  private var categories: [(String, String, Color)] {
    let items: [(String, String, Color)] = [
      ("トップダウンロード\nアプリ", "🏆", .blue), ("トップダウンロード\nゲーム", "🏆", .orange),
      ("トップセールス\nアプリ", "🥇", .green), ("トップセールス\nゲーム", "🥇", .indigo),
      ("ソーシャルネット\nワーキング", "💬", .purple), ("ファイナンス", "💳", .green),
      ("写真／ビデオ", "📷", .orange), ("ライフスタイル", "🛋️", .pink),
      ("ビジネス", "💼", .blue), ("スポーツ", "⚽️", .orange),
      ("ストラテジー\nゲーム", "🧩", .green), ("雑誌／新聞", "📰", .cyan),
    ]
    if section == .games || section == .arcade { return items.filter { $0.0.contains("ゲーム") } }
    return items
  }
}

struct Results: View {
  let group: ResultGroup
  var showDetails: () -> Void

  var body: some View {
    let position = min(max(0, group.rowIndex), group.pictures.count)
    ForEach(group.pictures.prefix(position)) { photo in
      PhotoView(picture: photo).accessibilityIdentifier("resultImage")
    }
    VStack(alignment: .leading, spacing: 14) {
      BankRow(showDetails: showDetails)
      if group.pictures.isEmpty {
        HStack {
          Label("ファイナンス", systemImage: "folder.fill")
          Spacer()
          Label("日本語", systemImage: "globe")
        }.font(.footnote.weight(.medium)).foregroundStyle(Color(uiColor: .secondaryLabel))
        Button(action: showDetails) { Gallery() }.buttonStyle(.plain)
        Divider()
      }
    }
    .padding(20)
    ForEach(group.pictures.dropFirst(position)) { photo in
      PhotoView(picture: photo).accessibilityIdentifier("resultImage")
    }
  }
}

private struct BankRow: View {
  var showDetails: (() -> Void)?
  @Environment(\.openURL) private var openURL
  @State private var missing = false

  var body: some View {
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
        Text("Hãy kiểm tra xem PayPay銀行 デモ đã được cài trên iPhone này chưa.")
      }
    }
  }

  private var label: some View {
    HStack(spacing: 10) {
      sharedImage("Icon-App-1024x1024@1x").resizable().frame(width: 62, height: 62)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(.quaternary, lineWidth: 0.5))
      ListingTitle(title: "PayPay銀行 デモ", subtitle: "残高照会・明細・振込の練習")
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
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        BankRow().padding(.horizontal, 20)
        Divider()
        if settings.details.isEmpty {
          Gallery().padding(.horizontal, 20)
        } else {
          ForEach(settings.details) { picture in PhotoView(picture: picture) }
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
    .navigationBarTitleDisplayMode(.inline)
    .toolbar { ToolbarItem(placement: .principal) { StoreName() } }
  }
}
