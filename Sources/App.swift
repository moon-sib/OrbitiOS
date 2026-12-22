import SwiftUI

let red = Color(red: 0.84, green: 0.10, blue: 0.13)
let card = Color(white: 0.11)

@main struct OrbitApp: App {
    var body: some Scene { WindowGroup { Root().preferredColorScheme(.dark) } }
}

struct Server: Identifiable, Equatable {
    let id = UUID()
    let flag, name, proto: String
}

let servers = [
    Server(flag: "🇩🇪", name: "DE G", proto: "VLESS / GRPC / REALITY"),
    Server(flag: "🇩🇪", name: "DE G", proto: "VLESS / TCP / REALITY"),
    Server(flag: "🇵🇱", name: "PL P", proto: "VLESS / TCP / REALITY"),
    Server(flag: "🇵🇱", name: "PL P", proto: "VLESS / XHTTP / REALITY")
]

struct Root: View {
    @State private var selected = servers[0]
    @State private var since: Date?
    @State private var shown = false
    @Namespace private var ns

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                Text("ORBIT").font(.system(.title2, design: .monospaced).bold()).tracking(8)
                PowerButton(since: $since).padding(.vertical, 24)
                Text(since == nil ? "Отключено" : "Демо: туннеля нет, трафик не защищён")
                    .font(.footnote).foregroundStyle(.secondary)
                    .contentTransition(.opacity)
                ForEach(Array(servers.enumerated()), id: \.element.id) { i, s in
                    row(s)
                        .offset(y: shown ? 0 : 60)
                        .opacity(shown ? 1 : 0)
                        .animation(.spring(duration: 0.6, bounce: 0.35).delay(Double(i) * 0.08), value: shown)
                        .scrollTransition { v, p in
                            v.scaleEffect(p.isIdentity ? 1 : 0.9).opacity(p.isIdentity ? 1 : 0.4)
                        }
                }
            }.padding()
        }
        .background(DotGrid().ignoresSafeArea())
        .onAppear { shown = true }
        .sensoryFeedback(.selection, trigger: selected)
    }

    func row(_ s: Server) -> some View {
        Button {
            withAnimation(.spring(duration: 0.45, bounce: 0.3)) { selected = s }
        } label: {
            HStack(spacing: 14) {
                Text(s.flag).font(.largeTitle)
                    .symbolEffect(.bounce, value: selected == s)
                VStack(alignment: .leading) {
                    Text(s.name).bold()
                    Text(s.proto).font(.caption.monospaced()).foregroundStyle(.secondary)
                }
                Spacer()
                if selected == s {
                    Circle().fill(red).frame(width: 10, height: 10)
                        .matchedGeometryEffect(id: "dot", in: ns)
                }
            }
            .padding()
            .background(card, in: RoundedRectangle(cornerRadius: 22))
        }
        .buttonStyle(Press())
    }
}

struct Press: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View {
        c.label.scaleEffect(c.isPressed ? 0.94 : 1)
            .animation(.spring(duration: 0.3, bounce: 0.5), value: c.isPressed)
    }
}

struct PowerButton: View {
    @Binding var since: Date?
    var on: Bool { since != nil }

    var body: some View {
        Button {
            withAnimation(.spring(duration: 0.7, bounce: 0.45)) { since = on ? nil : .now }
        } label: {
            ZStack {
                TimelineView(.animation) { t in
                    let time = t.date.timeIntervalSinceReferenceDate
                    ZStack {
                        ForEach(0..<48, id: \.self) { i in
                            let wave = (sin(time * 4 - Double(i) * 0.4) + 1) / 2
                            Circle().fill(on && i % 12 == 0 ? red : .white)
                                .frame(width: 5, height: 5)
                                .scaleEffect(on ? 0.6 + wave : 0.8)
                                .opacity(on ? 0.3 + wave * 0.7 : 0.35)
                                .offset(y: -115)
                                .rotationEffect(.degrees(Double(i) * 7.5 + (on ? time * 20 : 0)))
                        }
                    }
                }
                Circle().fill(on ? red : card).frame(width: 200, height: 200)
                    .shadow(color: red.opacity(on ? 0.7 : 0), radius: 40)
                VStack(spacing: 10) {
                    Image(systemName: "power").font(.system(size: 56, weight: .light))
                        .symbolEffect(.bounce, value: on)
                    if let since {
                        Text(since, style: .timer).monospacedDigit()
                            .transition(.scale.combined(with: .opacity))
                    }
                }.foregroundStyle(.white)
            }.frame(width: 240, height: 240)
        }
        .buttonStyle(Press())
        .sensoryFeedback(.impact(weight: .heavy), trigger: on)
    }
}

struct DotGrid: View {
    var body: some View {
        Canvas { c, size in
            for x in stride(from: 0, to: size.width, by: 14) {
                for y in stride(from: 0, to: size.height, by: 14) {
                    c.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2, height: 2)),
                           with: .color(.white.opacity(0.09)))
                }
            }
        }.background(.black)
    }
}
