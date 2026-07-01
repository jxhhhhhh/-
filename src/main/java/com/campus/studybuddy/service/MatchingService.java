package com.campus.studybuddy.service;

import com.campus.studybuddy.dao.DemandDAO;
import com.campus.studybuddy.dao.MatchRecordDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.MatchRecord;
import com.campus.studybuddy.model.StudyDemand;
import com.campus.studybuddy.model.User;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class MatchingService {
    private UserDAO userDAO = new UserDAO();
    private DemandDAO demandDAO = new DemandDAO();
    private MatchRecordDAO matchRecordDAO = new MatchRecordDAO();

    // 常见位置分组（同一组内视为"同区"）
    private static final List<Set<String>> LOCATION_GROUPS = List.of(
        Set.of("图书馆", "自习室", "阅览室"),
        Set.of("教学楼", "教室", "实验楼", "实验室"),
        Set.of("操场", "体育馆", "球场", "健身房"),
        Set.of("食堂", "咖啡厅", "宿舍"),
        Set.of("线上", "网络", "远程")
    );

    // 学科同义词映射（用于模糊匹配）
    private static final List<Set<String>> SUBJECT_SYNONYMS = List.of(
        Set.of("java", "编程", "程序设计", "java程序设计"),
        Set.of("python", "py"),
        Set.of("数学", "高数", "高等数学", "线性代数", "线代", "概率论"),
        Set.of("英语", "四六级", "cet4", "cet6", "大学英语", "雅思", "托福"),
        Set.of("算法", "数据结构", "算法与数据结构"),
        Set.of("机器学习", "深度学习", "ml", "dl", "人工智能", "ai"),
        Set.of("物理", "大学物理"),
        Set.of("考研", "研究生考试"),
        Set.of("竞赛", "acm", "数学建模", "数学竞赛"),
        Set.of("秋招", "春招", "求职", "面试")
    );

    /**
     * 智能匹配推荐算法（六维加权）
     * 匹配度计算：
     * - 学科匹配度 (25%) — 标签交集/并集 + 同义词扩展
     * - 时间匹配度 (25%) — 解析时间段 + 星期信息，计算重叠比例
     * - 位置匹配度 (15%) — 同楼100 / 同区70 / 不同30 / 未知50
     * - 信誉度   (15%) — reputation / 5.0 * 100
     * - 学习方式 (10%) — 相同方式100 / 相近50 / 不同20
     * - 分类加分 (10%) — 同分类100 / 不同0
     */
    public List<MatchResult> getRecommendations(User currentUser, int limit) {
        List<MatchResult> results = new ArrayList<>();

        StudyDemand currentDemand = demandDAO.findLatestByUserId(currentUser.getUserId());
        if (currentDemand == null) {
            return results;
        }

        // 优先从同分类用户中匹配，排除已匹配的用户
        List<User> candidates = userDAO.findCandidates(currentUser.getUserId());
        List<MatchRecord> myMatches = matchRecordDAO.findByUserId(currentUser.getUserId());

        for (User candidate : candidates) {
            // 跳过已有活跃匹配记录的用户
            int a = Math.min(currentUser.getUserId(), candidate.getUserId());
            int b = Math.max(currentUser.getUserId(), candidate.getUserId());
            boolean alreadyMatched = false;
            for (MatchRecord r : myMatches) {
                if ("active".equals(r.getStatus()) && r.getUserAId() == a && r.getUserBId() == b) {
                    alreadyMatched = true;
                    break;
                }
            }
            if (alreadyMatched) continue;

            StudyDemand candidateDemand = demandDAO.findLatestByUserId(candidate.getUserId());
            if (candidateDemand == null) {
                continue;
            }

            MatchResult result = calculateMatchResult(currentUser, currentDemand, candidate, candidateDemand);
            results.add(result);
        }

        results.sort((a, b) -> Double.compare(b.getScore(), a.getScore()));

        return results.subList(0, Math.min(limit, results.size()));
    }

    /**
     * 计算匹配结果（含各维度分数明细）
     */
    private MatchResult calculateMatchResult(User user1, StudyDemand demand1, User user2, StudyDemand demand2) {
        double subjectScore = calculateSubjectScore(demand1.getSubjectTag(), demand2.getSubjectTag());
        double timeScore = calculateTimeScore(demand1.getSchedule(), demand2.getSchedule());
        double locationScore = calculateLocationScore(demand1.getLocationPref(), demand2.getLocationPref());
        double reputationScore = (user2.getReputation() / 5.0) * 100;
        double methodScore = calculateMethodScore(demand1.getStudyMethod(), demand2.getStudyMethod());
        double categoryScore = calculateCategoryBonus(demand1.getCategory(), demand2.getCategory());

        // 六维加权：学科25% + 时间25% + 位置15% + 信誉15% + 学习方式10% + 分类加分10%
        double score = subjectScore * 0.25
                     + timeScore * 0.25
                     + locationScore * 0.15
                     + reputationScore * 0.15
                     + methodScore * 0.10
                     + categoryScore * 0.10;
        score = Math.round(score * 100) / 100.0;

        MatchResult result = new MatchResult(user2, score);
        result.setSubjectScore(Math.round(subjectScore * 10) / 10.0);
        result.setTimeScore(Math.round(timeScore * 10) / 10.0);
        result.setLocationScore(Math.round(locationScore * 10) / 10.0);
        result.setReputationScore(Math.round(reputationScore * 10) / 10.0);
        result.setMethodScore(Math.round(methodScore * 10) / 10.0);
        result.setCategoryScore(Math.round(categoryScore * 10) / 10.0);
        return result;
    }

    /**
     * 学科标签模糊匹配（支持同义词扩展）
     * 将逗号/顿号分隔的标签拆分，计算 Jaccard 相似度（交集/并集）
     * 同时支持子串包含和同义词匹配
     */
    private double calculateSubjectScore(String tag1, String tag2) {
        if (tag1 == null || tag2 == null || tag1.isEmpty() || tag2.isEmpty()) return 0;

        Set<String> tags1 = parseTags(tag1);
        Set<String> tags2 = parseTags(tag2);

        if (tags1.isEmpty() || tags2.isEmpty()) return 0;

        // 完全相等直接满分
        if (tags1.equals(tags2)) return 100;

        // 精确匹配：Jaccard 相似度
        Set<String> intersection = new HashSet<>(tags1);
        intersection.retainAll(tags2);
        Set<String> union = new HashSet<>(tags1);
        union.addAll(tags2);

        if (!intersection.isEmpty()) {
            return (double) intersection.size() / union.size() * 100;
        }

        // 同义词匹配：扩展标签后重新计算
        Set<String> expanded1 = expandSynonyms(tags1);
        Set<String> expanded2 = expandSynonyms(tags2);
        Set<String> synIntersection = new HashSet<>(expanded1);
        synIntersection.retainAll(expanded2);
        if (!synIntersection.isEmpty()) {
            // 同义词匹配给 60-80 分
            Set<String> synUnion = new HashSet<>(expanded1);
            synUnion.addAll(expanded2);
            return Math.max(60, (double) synIntersection.size() / synUnion.size() * 100);
        }

        // 子串包含关系
        for (String t1 : tags1) {
            for (String t2 : tags2) {
                if (t1.contains(t2) || t2.contains(t1)) {
                    return 40;
                }
            }
        }

        return 0;
    }

    /**
     * 展开标签的同义词
     */
    private Set<String> expandSynonyms(Set<String> tags) {
        Set<String> expanded = new HashSet<>(tags);
        for (String tag : tags) {
            String lower = tag.toLowerCase();
            for (Set<String> group : SUBJECT_SYNONYMS) {
                if (group.contains(lower)) {
                    expanded.addAll(group);
                    break;
                }
            }
        }
        return expanded;
    }

    private Set<String> parseTags(String tagStr) {
        Set<String> tags = new HashSet<>();
        for (String tag : tagStr.split("[,，、/\\s]+")) {
            String t = tag.trim().toLowerCase();
            if (!t.isEmpty()) {
                tags.add(t);
            }
        }
        return tags;
    }

    /**
     * 时间匹配度（支持星期+时间段双重重叠）
     * 尝试解析时间段（如"周一至周五晚上7-9点"），计算重叠比例
     * 如果无法解析，则做字符串相似度比较
     */
    private double calculateTimeScore(String schedule1, String schedule2) {
        if (schedule1 == null || schedule2 == null || schedule1.isEmpty() || schedule2.isEmpty()) return 0;
        if (schedule1.equals(schedule2)) return 100;

        // 解析星期信息
        int dayScore = calculateDayOverlap(schedule1, schedule2);

        // 解析时间段
        int[] range1 = parseTimeRange(schedule1);
        int[] range2 = parseTimeRange(schedule2);

        if (range1 != null && range2 != null) {
            // 计算重叠小时数
            int overlapStart = Math.max(range1[0], range2[0]);
            int overlapEnd = Math.min(range1[1], range2[1]);
            int overlap = Math.max(0, overlapEnd - overlapStart);

            if (overlap > 0) {
                int totalStart = Math.min(range1[0], range2[0]);
                int totalEnd = Math.max(range1[1], range2[1]);
                int total = totalEnd - totalStart;
                int timeScore = total > 0 ? (int) ((double) overlap / total * 100) : 0;

                // 综合星期和时间段分数
                if (dayScore > 0) {
                    return (dayScore * 0.4 + timeScore * 0.6);
                }
                return timeScore * 0.8; // 没有星期信息，时间匹配打折
            } else if (dayScore > 0) {
                // 时间不重叠但星期重叠
                return dayScore * 0.5;
            }
        }

        // 无法解析时，检查关键词重叠
        String[] keywords1 = schedule1.split("[,，、/\\s]+");
        String[] keywords2 = schedule2.split("[,，、/\\s]+");
        Set<String> kw1 = new HashSet<>(Arrays.asList(keywords1));
        Set<String> kw2 = new HashSet<>(Arrays.asList(keywords2));
        kw1.retainAll(kw2);
        if (!kw1.isEmpty()) {
            return 50;
        }

        return 0;
    }

    /**
     * 计算星期信息重叠度
     * 支持："周一至周五"、"周六周日"、"周末"、"每天" 等
     */
    private int calculateDayOverlap(String s1, String s2) {
        Set<Integer> days1 = parseDays(s1);
        Set<Integer> days2 = parseDays(s2);

        if (days1.isEmpty() || days2.isEmpty()) return 0;

        Set<Integer> intersection = new HashSet<>(days1);
        intersection.retainAll(days2);
        Set<Integer> union = new HashSet<>(days1);
        union.addAll(days2);

        if (intersection.isEmpty()) return 0;
        return (int) ((double) intersection.size() / union.size() * 100);
    }

    /**
     * 解析星期信息，返回 1-7 代表周一到周日
     */
    private Set<Integer> parseDays(String text) {
        Set<Integer> days = new HashSet<>();
        String lower = text.toLowerCase();

        // "每天" / "全天"
        if (lower.contains("每天") || lower.contains("全天")) {
            for (int i = 1; i <= 7; i++) days.add(i);
            return days;
        }

        // "周末" / "周六周日"
        if (lower.contains("周末")) {
            days.add(6); days.add(7);
        }
        if (lower.contains("周六") || lower.contains("星期六") || lower.contains("礼拜六")) days.add(6);
        if (lower.contains("周日") || lower.contains("星期日") || lower.contains("礼拜日") || lower.contains("星期天") || lower.contains("周天")) days.add(7);

        // "周一至周五" / "工作日"
        if (lower.contains("工作日") || lower.contains("周一至周五") || lower.contains("星期一到星期五")) {
            for (int i = 1; i <= 5; i++) days.add(i);
        }

        // 单独的星期
        if (lower.contains("周一") || lower.contains("星期一")) days.add(1);
        if (lower.contains("周二") || lower.contains("星期二")) days.add(2);
        if (lower.contains("周三") || lower.contains("星期三")) days.add(3);
        if (lower.contains("周四") || lower.contains("星期四")) days.add(4);
        if (lower.contains("周五") || lower.contains("星期五")) days.add(5);

        return days;
    }

    /**
     * 解析时间字符串中的小时范围，返回 [startHour, endHour]（24h制）
     * 支持格式："晚上7-9点" → [19, 21]，"上午9-12点" → [9, 12]
     */
    private int[] parseTimeRange(String schedule) {
        Pattern p = Pattern.compile("(\\d{1,2})\\s*[-~到至]\\s*(\\d{1,2})\\s*点?");
        Matcher m = p.matcher(schedule);
        if (m.find()) {
            int start = Integer.parseInt(m.group(1));
            int end = Integer.parseInt(m.group(2));
            if (schedule.contains("晚上") || schedule.contains("晚") || schedule.contains("pm") || schedule.contains("PM")) {
                if (start < 12) start += 12;
                if (end < 12) end += 12;
            } else if (schedule.contains("上午") || schedule.contains("早上") || schedule.contains("am") || schedule.contains("AM")) {
                // 上午保持不变
            }
            if (start >= 0 && end >= start && end <= 24) {
                return new int[]{start, end};
            }
        }
        return null;
    }

    /**
     * 位置匹配度
     * 同一楼/地点 = 100，同一分组（如图书馆-自习室）= 70，不同 = 30，未知 = 50
     */
    private double calculateLocationScore(String loc1, String loc2) {
        if (loc1 == null || loc2 == null || loc1.isEmpty() || loc2.isEmpty()) return 50;
        if (loc1.equals(loc2)) return 100;

        for (Set<String> group : LOCATION_GROUPS) {
            boolean in1 = false, in2 = false;
            for (String loc : group) {
                if (loc1.contains(loc)) in1 = true;
                if (loc2.contains(loc)) in2 = true;
            }
            if (in1 && in2) return 70;
        }

        return 30;
    }

    /**
     * 学习方式匹配度
     * 相同方式 = 100，相近方式 = 50，不同 = 20，未知 = 50
     */
    private double calculateMethodScore(String method1, String method2) {
        if (method1 == null || method2 == null || method1.isEmpty() || method2.isEmpty()) return 50;
        if (method1.equals(method2)) return 100;

        // 相近学习方式分组
        List<Set<String>> methodGroups = List.of(
            Set.of("线下", "面对面", "线下讨论"),
            Set.of("线上", "远程", "视频", "网课"),
            Set.of("自习", "独立学习", "自己看书"),
            Set.of("讨论", "小组讨论", "互助学习", "互相讲解"),
            Set.of("刷题", "做题", "练习")
        );

        String m1 = method1.toLowerCase();
        String m2 = method2.toLowerCase();

        for (Set<String> group : methodGroups) {
            boolean in1 = false, in2 = false;
            for (String kw : group) {
                if (m1.contains(kw)) in1 = true;
                if (m2.contains(kw)) in2 = true;
            }
            if (in1 && in2) return 50;
        }

        return 20;
    }

    /**
     * 分类加分
     * 同分类 = 100，不同 = 0
     */
    private double calculateCategoryBonus(String cat1, String cat2) {
        if (cat1 == null || cat2 == null || cat1.isEmpty() || cat2.isEmpty()) return 0;
        return cat1.equals(cat2) ? 100 : 0;
    }

    public static class MatchResult {
        private User user;
        private double score;
        private double subjectScore;
        private double timeScore;
        private double locationScore;
        private double reputationScore;
        private double methodScore;
        private double categoryScore;

        public MatchResult(User user, double score) {
            this.user = user;
            this.score = score;
        }

        public User getUser() { return user; }
        public double getScore() { return score; }
        public double getSubjectScore() { return subjectScore; }
        public void setSubjectScore(double s) { this.subjectScore = s; }
        public double getTimeScore() { return timeScore; }
        public void setTimeScore(double s) { this.timeScore = s; }
        public double getLocationScore() { return locationScore; }
        public void setLocationScore(double s) { this.locationScore = s; }
        public double getReputationScore() { return reputationScore; }
        public void setReputationScore(double s) { this.reputationScore = s; }
        public double getMethodScore() { return methodScore; }
        public void setMethodScore(double s) { this.methodScore = s; }
        public double getCategoryScore() { return categoryScore; }
        public void setCategoryScore(double s) { this.categoryScore = s; }
    }
}
