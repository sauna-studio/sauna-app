enum VisitGuide: String, Identifiable, CaseIterable {
    case privateSauna
    case sharedSauna
    case dayTent
    case overnightTent
    case combinedVisit

    var id: Self { self }

    var title: String {
        switch self {
        case .privateSauna: "貸切サウナ"
        case .sharedSauna: "共用サウナ"
        case .dayTent: "日帰りテント"
        case .overnightTent: "宿泊テント"
        case .combinedVisit: "プランの組み合わせ"
        }
    }

    var symbol: String {
        switch self {
        case .privateSauna: "house.lodge"
        case .sharedSauna: "person.2"
        case .dayTent: "sun.max"
        case .overnightTent: "moon.stars"
        case .combinedVisit: "calendar"
        }
    }

    var unit: String {
        switch self {
        case .privateSauna: "1枠ごと"
        case .sharedSauna: "人数 × 枠数"
        case .dayTent: "テントの張数 × 日数"
        case .overnightTent: "テントの張数 × 泊数"
        case .combinedVisit: "同じ施設・同じ人数でまとめて予約"
        }
    }

    var explanation: String {
        switch self {
        case .privateSauna: "サウナをグループで貸し切ります。利用する時間枠の数で料金が決まります。"
        case .sharedSauna: "ほかのお客様と同じ時間に利用します。時間枠ごとに、参加する全員の料金がかかります。"
        case .dayTent: "その日のうちにテントを利用するプランです。料金は利用日ごとに、使用するテントの数で決まります。"
        case .overnightTent: "テントに泊まるプランです。チェックインからチェックアウトまでの泊数と、使用するテントの数で料金が決まります。"
        case .combinedVisit: "同じ施設を同じ人数で利用する場合、サウナとテントを一緒に予約できます。日帰りは同じ日、宿泊はチェックイン日からチェックアウト日までが対象です。"
        }
    }

    var example: String {
        switch self {
        case .privateSauna: "2人で1枠を貸し切る場合、料金は1枠分です。"
        case .sharedSauna: "2人で2枠を利用する場合、1人1枠の料金の4倍になります。"
        case .dayTent: "1日にテントを2張使う場合、料金は2張分です。"
        case .overnightTent: "テント1張に2人で2泊する場合、1張あたりの料金が2泊分かかります。"
        case .combinedVisit: "2人でテントに1泊し、翌朝も2人でサウナへ。チェックアウト日のサウナも同じ予約に含められます。"
        }
    }
}
