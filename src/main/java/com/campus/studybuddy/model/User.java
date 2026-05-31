package com.campus.studybuddy.model;

import java.io.Serializable;
import java.util.Date;

public class User implements Serializable {

    private static final long serialVersionUID = 1L;

    private int userId;
    private String username;
    private String password;
    private String name;
    private String gender;
    private String department;
    private String grade;
    private String phone;
    private String subjectTags;
    private String studyPreference;
    private double reputation;
    private Date createTime;
    // AI相关字段（可选）
    private String aiApiType;      // API类型：openai/baidu/ali/tencent
    private String aiApiKey;       // API密钥（加密存储）
    private String aiApiEndpoint;  // 自定义端点

    public User() {
        this.reputation = 5.0;
        this.createTime = new Date();
    }

    public User(String username, String password, String name) {
        this();
        this.username = username;
        this.password = password;
        this.name = name;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getGender() {
        return gender;
    }

    public void setGender(String gender) {
        this.gender = gender;
    }

    public String getDepartment() {
        return department;
    }

    public void setDepartment(String department) {
        this.department = department;
    }

    public String getGrade() {
        return grade;
    }

    public void setGrade(String grade) {
        this.grade = grade;
    }

    public String getPhone() {
        return phone;
    }

    public void setPhone(String phone) {
        this.phone = phone;
    }

    public String getSubjectTags() {
        return subjectTags;
    }

    public void setSubjectTags(String subjectTags) {
        this.subjectTags = subjectTags;
    }

    public String getStudyPreference() {
        return studyPreference;
    }

    public void setStudyPreference(String studyPreference) {
        this.studyPreference = studyPreference;
    }

    public double getReputation() {
        return reputation;
    }

    public void setReputation(double reputation) {
        this.reputation = reputation;
    }

    public Date getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Date createTime) {
        this.createTime = createTime;
    }

    // AI相关方法
    public String getAiApiType() {
        return aiApiType;
    }

    public void setAiApiType(String aiApiType) {
        this.aiApiType = aiApiType;
    }

    public String getAiApiKey() {
        return aiApiKey;
    }

    public void setAiApiKey(String aiApiKey) {
        this.aiApiKey = aiApiKey;
    }

    public String getAiApiEndpoint() {
        return aiApiEndpoint;
    }

    public void setAiApiEndpoint(String aiApiEndpoint) {
        this.aiApiEndpoint = aiApiEndpoint;
    }

    // 判断是否配置了AI
    public boolean hasAIConfigured() {
        return aiApiType != null && !aiApiType.isEmpty() && aiApiKey != null && !aiApiKey.isEmpty();
    }
}
