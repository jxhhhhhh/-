package com.campus.studybuddy.model;

import java.sql.Timestamp;

/**
 * 匹配记录实体类
 */
public class MatchRecord {
    private int matchId;
    private int userAId;
    private int userBId;
    private int demandId;
    private Timestamp matchTime;
    private Timestamp endTime;
    private String status; // active / completed / cancelled
    private double matchScore; // 匹配分数

    // 关联对象
    private User userA;
    private User userB;

    public MatchRecord() {
        this.status = "active";
    }

    public int getMatchId() { return matchId; }
    public void setMatchId(int matchId) { this.matchId = matchId; }

    public int getUserAId() { return userAId; }
    public void setUserAId(int userAId) { this.userAId = userAId; }

    public int getUserBId() { return userBId; }
    public void setUserBId(int userBId) { this.userBId = userBId; }

    public int getDemandId() { return demandId; }
    public void setDemandId(int demandId) { this.demandId = demandId; }

    public Timestamp getMatchTime() { return matchTime; }
    public void setMatchTime(Timestamp matchTime) { this.matchTime = matchTime; }

    public Timestamp getEndTime() { return endTime; }
    public void setEndTime(Timestamp endTime) { this.endTime = endTime; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public double getMatchScore() { return matchScore; }
    public void setMatchScore(double matchScore) { this.matchScore = matchScore; }

    public User getUserA() { return userA; }
    public void setUserA(User userA) { this.userA = userA; }

    public User getUserB() { return userB; }
    public void setUserB(User userB) { this.userB = userB; }
}
