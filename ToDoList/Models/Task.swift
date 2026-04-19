import Foundation

struct Task: Identifiable, Equatable {
    let id: UUID
    var title: String
    var note: String
    var date: Date
    var isCompleted: Bool
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        date: Date,
        isCompleted: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.date = date
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }
}

extension Task {
    static func samples(calendar: Calendar = .current) -> [Task] {
        let today = calendar.startOfDay(for: .now)
        let offsets: [(Int, String, String, Bool)] = [
            (-3, "整理桌面", "把散落的便签和充电线收好", true),
            (-2, "复盘会议纪要", "补充两条行动项", true),
            (-1, "买水果", "草莓和橙子", false),
            (0, "完成首页视觉细节", "把毛玻璃卡片和标题层次再润一下", false),
            (0, "散步 20 分钟", "傍晚出门透透气", true),
            (0, "给朋友回消息", "确认周末见面时间", false),
            (1, "阅读 30 分钟", "继续看设计系统相关内容", false),
            (2, "整理照片", "挑选四月封面", true),
            (4, "采购咖啡豆", "试试新的中深烘焙", false),
            (7, "月度小结", "写三条做得不错的事", false),
        ]

        return offsets.enumerated().map { index, item in
            let day = calendar.date(byAdding: .day, value: item.0, to: today) ?? today
            let createdAt = calendar.date(byAdding: .minute, value: index * 11, to: day) ?? day
            return Task(
                title: item.1,
                note: item.2,
                date: day,
                isCompleted: item.3,
                createdAt: createdAt
            )
        }
    }
}
