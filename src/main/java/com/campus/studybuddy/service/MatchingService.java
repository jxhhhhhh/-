package com.campus.studybuddy.service;

import com.campus.studybuddy.dao.DemandDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.StudyDemand;
import com.campus.studybuddy.model.User;

import java.util.ArrayList;
import java.util.List;

public class MatchingService {
    private UserDAO userDAO = new UserDAO();
    private DemandDAO demandDAO = new DemandDAO();

    /**
     * 智能匹配推荐算法
     * 匹配度计算：
     * - 学科匹配度 (30%)
     * - 时间匹配度 (30%)
     * - 位置匹配度 (20%)
     * - 信誉度 (20%)
     */
    public List<MatchResult> getRecommendations(User currentUser, int limit) {
        List<MatchResult> results = new ArrayList<>();

        StudyDemand currentDemand = demandDAO.findLatestByUserId(currentUser.getUserId());
        if (currentDemand == null) {
            return results;
        }

        List<User> candidates = userDAO.findCandidates(currentUser.getUserId());

        for (User candidate : candidates) {
            StudyDemand candidateDemand = demandDAO.findLatestByUserId(candidate.getUserId());
            if (candidateDemand == null) {
                continue;
            }

            double score = calculateMatchScore(currentUser, currentDemand, candidate, candidateDemand);
            results.add(new MatchResult(candidate, score));
        }

        results.sort((a, b) -> Double.compare(b.getScore(), a.getScore()));

        return results.subList(0, Math.min(limit, results.size()));
    }

    private double calculateMatchScore(User user1, StudyDemand demand1, User user2, StudyDemand demand2) {
        double score = 0.0;

        double subjectScore = calculateSubjectScore(demand1.getSubjectTag(), demand2.getSubjectTag());
        score += subjectScore * 0.3;

        double timeScore = calculateTimeScore(demand1.getSchedule(), demand2.getSchedule());
        score += timeScore * 0.3;

        double locationScore = calculateLocationScore(demand1.getLocationPref(), demand2.getLocationPref());
        score += locationScore * 0.2;

        double reputationScore = (user2.getReputation() / 5.0) * 100;
        score += reputationScore * 0.2;

        return Math.round(score * 100) / 100.0;
    }

    private double calculateSubjectScore(String tag1, String tag2) {
        if (tag1 == null || tag2 == null) return 0;
        if (tag1.equals(tag2)) return 100;
        return 0;
    }

    private double calculateTimeScore(String schedule1, String schedule2) {
        if (schedule1 == null || schedule2 == null) return 0;
        if (schedule1.equals(schedule2)) return 100;
        return 0;
    }

    private double calculateLocationScore(String loc1, String loc2) {
        if (loc1 == null || loc2 == null) return 50;
        if (loc1.equals(loc2)) return 100;
        return 50;
    }

    public static class MatchResult {
        private User user;
        private double score;

        public MatchResult(User user, double score) {
            this.user = user;
            this.score = score;
        }

        public User getUser() { return user; }
        public double getScore() { return score; }
    }
}
