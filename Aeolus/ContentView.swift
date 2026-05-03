import SwiftUI

struct ContentView: View {
    @State private var vm = AeolusViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    settingsCard
                    analyzeButton
                    if vm.isLoading {
                        ProgressView("風データを取得中...")
                            .padding()
                    }
                    if let msg = vm.errorMessage {
                        errorCard(msg)
                    }
                    if vm.usedFallback && !vm.scores.isEmpty {
                        fallbackBanner
                    }
                    if !vm.scores.isEmpty {
                        windInfoCard
                        compassCard
                        rankingCard
                    }
                }
                .padding()
            }
            .navigationTitle("Aeolus")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Settings

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader("ライド設定")
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("出発").font(.caption).foregroundStyle(.secondary)
                    DatePicker("", selection: $vm.departureDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
                Spacer()
                VStack(alignment: .leading, spacing: 4) {
                    Text("帰着").font(.caption).foregroundStyle(.secondary)
                    DatePicker("", selection: $vm.arrivalDate, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
            }
            Divider()
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("平均時速").font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(vm.speed)) km/h").font(.caption).bold()
                }
                Slider(value: $vm.speed, in: 10...50, step: 1)
                    .tint(.blue)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private var analyzeButton: some View {
        Button {
            Task { await vm.analyze() }
        } label: {
            Label("現在地で分析する", systemImage: "location.fill")
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(vm.isLoading ? Color.gray : Color.blue)
                .foregroundStyle(.white)
                .font(.headline)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(vm.isLoading)
    }

    // MARK: - Result cards

    private var windInfoCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader("取得した風データ")
            if let dep = vm.windDep, let arr = vm.windArr {
                windRow(icon: "arrow.up.right.circle", label: "出発時", data: dep)
                Divider()
                windRow(icon: "arrow.down.left.circle", label: "帰着時", data: arr)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private func windRow(icon: String, label: String, data: WindData) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(.blue)
            Text(label).font(.subheadline).bold()
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(String(format: "%.1f", data.speed)) km/h")
                    .font(.subheadline).bold()
                Text(data.directionName).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private var compassCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("方向別スコア（緑 → 楽、赤 → しんどい）")
            CompassView(scores: vm.scores, minScore: vm.minScore, maxScore: vm.maxScore)
                .padding(.horizontal, 8)
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private var rankingCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            sectionHeader("おすすめランキング")
            ForEach(Array(vm.scores.enumerated()), id: \.element.id) { idx, score in
                rankRow(rank: idx + 1, score: score)
                if idx < vm.scores.count - 1 { Divider() }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
    }

    private func rankRow(rank: Int, score: DirectionScore) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(rankColor(rank))
                    .frame(width: 30, height: 30)
                Text(rank <= 3 ? ["🥇","🥈","🥉"][rank-1] : "\(rank)")
                    .font(.system(size: rank <= 3 ? 16 : 12, weight: .bold))
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(score.name).font(.subheadline).bold()
                Text("行き: \(score.outboundLabel)").font(.caption).foregroundStyle(.secondary)
                Text("帰り: \(score.returnLabel)").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            scoreTag(score: score)
        }
        .padding(.vertical, 6)
    }

    private func scoreTag(score: DirectionScore) -> some View {
        let range = vm.maxScore - vm.minScore
        let t = range > 0 ? (score.score - vm.minScore) / range : 0
        let (label, color): (String, Color) = t < 0.33 ? ("楽", .green) : t < 0.66 ? ("普通", .orange) : ("しんどい", .red)
        return Text(label)
            .font(.caption).bold()
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }

    private var fallbackBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            Text("位置情報取得失敗 → 東京でデモ表示").font(.caption)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func errorCard(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "xmark.circle.fill").foregroundStyle(.red)
            Text(message).font(.caption)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.red.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(.secondary)
            .textCase(.uppercase)
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color.yellow.opacity(0.3)
        case 2: return Color.gray.opacity(0.2)
        case 3: return Color.orange.opacity(0.3)
        default: return Color.clear
        }
    }
}

#Preview {
    ContentView()
}
