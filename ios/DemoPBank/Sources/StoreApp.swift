import SwiftUI

@main
struct StoreApp: App {
  @State private var settings = Settings()
  @State private var failed = false
  @State private var preserveFiles = false
  @State private var tab = 4
  @State private var configuring = false
  @State private var unfinished: Settings?
  @State private var applied: ArtworkDestination?
  @ObservedObject private var inbox = ScreenshotInbox.shared

  init() {
    do {
      _settings = State(initialValue: try Settings.load())
    } catch {
      _failed = State(initialValue: true)
      _preserveFiles = State(initialValue: true)
    }
  }

  var body: some Scene {
    WindowGroup {
      TabView(selection: $tab) {
        ForEach(StoreSection.allCases, id: \.self) { section in
          StoreScreen(
            section: section, settings: settings, configuring: $configuring,
            applied: section == .search ? applied : nil
          )
          .tabItem {
            section.symbol
            Text(section.title)
          }
          .tag(section.rawValue)
        }
      }
      .onChange(of: inbox.pending?.id, initial: true) { _, id in
        if id != nil { configuring = true }
      }
      .accessibilityHidden(configuring)
      .fullScreenCover(
        isPresented: $configuring,
        onDismiss: {
          if !preserveFiles { settings.discardUnusedImages(keeping: unfinished) }
        }
      ) {
        Configuration(
          draft: unfinished ?? settings,
          saved: Binding(
            get: { settings },
            set: {
              settings = $0
              preserveFiles = false
            })
        ) { remaining, screen in
          unfinished = remaining
          if let screen {
            tab = StoreSection.search.rawValue
            applied = screen
          }
          configuring = false
        }
      }
      .alert("Không đọc được cấu hình", isPresented: $failed) {
        Button("Đóng", role: .cancel) {}
      } message: {
        Text("Đang dùng mẫu mặc định. Khi bạn lưu, cấu hình mới sẽ thay dữ liệu cũ.")
      }
    }
  }
}

enum StoreSection: Int, CaseIterable {
  case today, games, apps, arcade, search
  var title: String { ["Today", "ゲーム", "アプリ", "Arcade", "Tìm kiếm"][rawValue] }
  var symbol: Image {
    switch self {
    case .today: Image(systemName: "newspaper")
    case .games: Image(uiImage: Self.rocket)
    case .apps: Image(systemName: "square.stack.3d.up.fill")
    case .arcade: Image(uiImage: Self.joystick)
    case .search: Image(systemName: "magnifyingglass")
    }
  }

  private static let rocket = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 24)).image {
    output in
    let ctx = output.cgContext
    ctx.translateBy(x: 12, y: 12)
    ctx.rotate(by: .pi / 4)
    ctx.move(to: CGPoint(x: 0, y: -14))
    ctx.addQuadCurve(to: CGPoint(x: 5, y: 1), control: CGPoint(x: 6, y: -10))
    for point in [(9, 5), (9, 10), (4, 7), (-4, 7), (-9, 10), (-9, 5), (-5, 1)] {
      ctx.addLine(to: CGPoint(x: point.0, y: point.1))
    }
    ctx.addQuadCurve(to: CGPoint(x: 0, y: -14), control: CGPoint(x: -6, y: -10))
    ctx.fillPath()
    ctx.fillEllipse(in: CGRect(x: -2, y: 9, width: 4, height: 5))
    ctx.setBlendMode(.clear)
    ctx.fillEllipse(in: CGRect(x: -2, y: -6, width: 4, height: 4))
  }.withRenderingMode(.alwaysTemplate)

  private static let joystick = UIGraphicsImageRenderer(size: CGSize(width: 24, height: 24)).image {
    output in
    let ctx = output.cgContext
    for offset in [0, 4] {
      ctx.move(to: CGPoint(x: 0, y: 14 + offset))
      ctx.addLine(to: CGPoint(x: 12, y: 9 + offset))
      ctx.addLine(to: CGPoint(x: 24, y: 14 + offset))
      ctx.addLine(to: CGPoint(x: 12, y: 19 + offset))
      ctx.closePath()
      if offset == 0 {
        ctx.fillPath()
      } else {
        ctx.setLineWidth(2)
        ctx.strokePath()
      }
    }
    ctx.clear(CGRect(x: 9, y: 7, width: 6, height: 7))
    ctx.fill(CGRect(x: 11, y: 6, width: 2, height: 7))
    ctx.fillEllipse(in: CGRect(x: 8, y: 0, width: 8, height: 8))
  }.withRenderingMode(.alwaysTemplate)
}

struct StoreName: View {
  static let displayName =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
    ?? ProcessInfo.processInfo.processName

  var body: some View {
    Text(Self.displayName)
      .font(.footnote.weight(.semibold))
      .foregroundStyle(Color(uiColor: .secondaryLabel))
      .lineLimit(1)
      .minimumScaleFactor(0.85)
      .accessibilityIdentifier("storeTitle")
  }
}

private struct StoreScreen: View {
  let section: StoreSection
  let settings: Settings
  @Binding var configuring: Bool
  let applied: ArtworkDestination?
  @State private var immediate = false
  @State private var lastAppliedID: UUID?
  @FocusState private var focused: Bool
  @State private var query = ""
  @State private var compact = false
  @State private var submitted: String?
  @State private var loading = false
  @State private var showingDetails = false
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.dynamicTypeSize) private var textSize

  private var separateTitle: Bool { compact || textSize > .large }
  @Environment(\.colorScheme) private var scheme

  var body: some View {
    NavigationStack {
      VStack(spacing: 0) {
        VStack(spacing: compact ? 2 : 10) {
          if separateTitle { StoreName() }
          if !compact {
            HStack(spacing: 10) {
              Text(section.title)
                .font(.largeTitle.weight(.bold)).tracking(-0.45).offset(y: -1)
                .foregroundStyle(
                  scheme == .light ? Color(red: 0.07, green: 0.10, blue: 0.16) : Color.primary
                )
                .minimumScaleFactor(0.8)
              Spacer(minLength: 0)
              if !separateTitle { StoreName().fixedSize() }
              Button {
                configuring = true
              } label: {
                if let avatar = settings.avatar {
                  PhotoView(picture: avatar, fill: true)
                    .frame(width: 46, height: 46).clipShape(Circle())
                } else {
                  Image(systemName: "person.fill").font(.system(size: 32)).offset(y: 2)
                    .foregroundStyle(Color(red: 0.72, green: 0.77, blue: 0.82))
                    .frame(width: 46, height: 46)
                    .background(Color(red: 0.91, green: 0.93, blue: 0.95), in: Circle())
                }
              }
              .offset(x: -3).accessibilityLabel("Cấu hình")
              .accessibilityIdentifier("settings")
            }
          }
          if section == .search { searchBar }
        }
        .padding(.horizontal, 20).padding(.top, 2).padding(.bottom, compact ? 9 : 17)
        .background(
          LinearGradient(
            stops: [
              .init(color: Color(uiColor: .systemBackground), location: 0.15),
              .init(
                color: scheme == .light
                  ? Color(white: 0.93) : Color(uiColor: .secondarySystemBackground), location: 0.65),
              .init(
                color: scheme == .light
                  ? Color(white: 0.96) : Color(uiColor: .secondarySystemBackground).opacity(0.7),
                location: 1),
            ],
            startPoint: .top, endPoint: .bottom
          )
          .ignoresSafeArea(edges: .top)
        )
        .zIndex(1)
        ScrollView {
          LazyVStack(alignment: .leading, spacing: 0) {
            if let submitted {
              if !loading {
                if let group = settings.result(for: submitted) {
                  Results(group: group) { showingDetails = true }
                } else {
                  ContentUnavailableView.search(text: submitted).padding(.top, 80)
                }
              }
            } else if compact {
              suggestions
            } else {
              Browse(section: section, settings: settings, immediate: immediate) {
                showingDetails = true
              }
            }
          }
          .padding(.bottom, 18)
        }
        .scrollDismissesKeyboard(.interactively)
        .id(
          submitted
            ?? (compact ? "suggestions" : (immediate ? applied?.id.uuidString : nil) ?? "home")
        )
        .task(id: submitted) {
          guard submitted != nil, loading else { return }
          try? await Task.sleep(for: .milliseconds(settings.searchDelay))
          if !Task.isCancelled { loading = false }
        }
      }
      .animation(reduceMotion ? nil : .easeInOut(duration: 0.22), value: compact)
      .toolbar(.hidden, for: .navigationBar)
      .toolbar(focused ? .hidden : .visible, for: .tabBar)
      .navigationDestination(isPresented: $showingDetails) {
        DetailScreen(settings: settings)
      }
      .onChange(of: applied?.id, initial: true) { _, _ in
        guard let applied, lastAppliedID != applied.id else { return }
        lastAppliedID = applied.id
        focused = false
        loading = false
        immediate = true
        let group = settings.groups.first { $0.id == applied.groupID }
        let term = applied.slot.isResult ? group?.suggestions.first : nil
        query = term ?? ""
        compact = term != nil
        submitted = term
        showingDetails = applied.slot == .detail
      }
      .onChange(of: focused) { _, active in
        if active {
          immediate = false
          compact = true
          submitted = nil
        }
      }
    }
  }

  private var searchBar: some View {
    HStack(spacing: 10) {
      HStack(spacing: 8) {
        Image(systemName: "magnifyingglass").font(.body.weight(.medium))
        // SwiftUI dims a native prompt again, which made Japanese text hard to read.
        ZStack(alignment: .leading) {
          if query.isEmpty {
            Text("ゲーム、アプリ、ストーリーなど")
              .font(.callout.weight(.semibold)).tracking(0.7)
              .foregroundStyle(
                scheme == .light ? Color(white: 0.40) : Color(uiColor: .secondaryLabel)
              )
              .lineLimit(1)
              .allowsHitTesting(false).accessibilityHidden(true)
          }
          TextField("", text: $query)
            .font(.body)
            .textInputAutocapitalization(.never).autocorrectionDisabled()
            .submitLabel(.search).focused($focused)
            .onSubmit { submit(query) }
            .accessibilityLabel("Tìm kiếm")
            .accessibilityIdentifier("search")
        }
        if query.isEmpty {
          Image(systemName: "mic").accessibilityHidden(true)
        } else {
          Button {
            query = ""
            submitted = nil
            focused = true
          } label: {
            Image(systemName: "xmark.circle.fill")
          }
          .accessibilityLabel("Xóa từ khóa")
        }
      }
      .padding(.horizontal, 13).frame(minHeight: 44)
      .background {
        if scheme == .light {
          Capsule().fill(Color(white: 0.945))
            .overlay(Capsule().strokeBorder(.white.opacity(0.9), lineWidth: 1))
            .shadow(color: .black.opacity(0.06), radius: 9, y: 3)
        } else {
          Color.clear.storeGlass()
        }
      }
      if compact {
        Button {
          focused = false
          compact = false
          submitted = nil
          query = ""
        } label: {
          Image(systemName: "xmark").font(.title3)
            .frame(width: 44, height: 44).storeGlass()
        }
        .accessibilityLabel("Đóng tìm kiếm").accessibilityIdentifier("cancelSearch")
      }
    }
    .foregroundStyle(.primary)
  }

  @ViewBuilder private var suggestions: some View {
    if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      ForEach(settings.suggestions(for: query), id: \.self) { label in
        Button {
          submit(label)
        } label: {
          HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(.callout.weight(.medium))
            suggestionText(label).font(.callout).frame(maxWidth: .infinity, alignment: .leading)
          }
          .foregroundStyle(Color(uiColor: .secondaryLabel))
          .frame(minHeight: 44).contentShape(Rectangle())
        }.buttonStyle(.plain)
        Divider()
      }.padding(.horizontal, 20)
    }
  }

  private func suggestionText(_ label: String) -> Text {
    var value = AttributedString(label)
    if let range = value.range(of: query, options: [.caseInsensitive, .widthInsensitive]) {
      value[range].foregroundColor = .primary
      value[range].inlinePresentationIntent = .stronglyEmphasized
    }
    return Text(value)
  }

  private func submit(_ text: String) {
    guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
    focused = false
    query = text
    immediate = false
    loading = true
    submitted = text
  }
}

extension View {
  @ViewBuilder fileprivate func storeGlass() -> some View {
    if #available(iOS 26, *) {
      glassEffect(.regular, in: Capsule())
    } else {
      background(Color(uiColor: .secondarySystemBackground), in: Capsule())
        .overlay(Capsule().stroke(.quaternary, lineWidth: 0.5))
    }
  }
}
