package com.campus.studybuddy.model;

import java.io.Serializable;
import java.util.Date;

public class StudyDemand implements Serializable {

    private static final long serialVersionUID = 1L;

    private int demandId;
    private int userId;
    private String category;      // 新增：分类（学习、运动、竞赛等）
    private String subjectTag;
    private String goal;
    private String schedule;
    private String locationPref;
    private String studyMethod;
    private String status;
    private Date createTime;
    private Date expireTime;

    private User user;

    public StudyDemand() {
        this.status = "pending";
        this.createTime = new Date();
    }

    public int getDemandId() {
        return demandId;
    }

    public void setDemandId(int demandId) {
        this.demandId = demandId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getSubjectTag() {
        return subjectTag;
    }

    public void setSubjectTag(String subjectTag) {
        this.subjectTag = subjectTag;
    }

    public String getGoal() {
        return goal;
    }

    public void setGoal(String goal) {
        this.goal = goal;
    }

    public String getSchedule() {
        return schedule;
    }

    public void setSchedule(String schedule) {
        this.schedule = schedule;
    }

    public String getLocationPref() {
        return locationPref;
    }

    public void setLocationPref(String locationPref) {
        this.locationPref = locationPref;
    }

    public String getStudyMethod() {
        return studyMethod;
    }

    public void setStudyMethod(String studyMethod) {
        this.studyMethod = studyMethod;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    public Date getExpireTime() {
        return expireTime;
    }

    public void setExpireTime(Date expireTime) {
        this.expireTime = expireTime;
    }

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }
}
