package com.campus.studybuddy.model;

import java.io.Serializable;
import java.sql.Timestamp;
import java.util.List;

public class StudyGroup implements Serializable {
    private static final long serialVersionUID = 1L;

    private int groupId;
    private String name;
    private int creatorId;
    private String description;
    private int maxMembers;
    private Timestamp createTime;

    // 关联
    private User creator;
    private int memberCount;
    private List<User> members;

    public StudyGroup() {
        this.maxMembers = 10;
    }

    public int getGroupId() { return groupId; }
    public void setGroupId(int groupId) { this.groupId = groupId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public int getCreatorId() { return creatorId; }
    public void setCreatorId(int creatorId) { this.creatorId = creatorId; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getMaxMembers() { return maxMembers; }
    public void setMaxMembers(int maxMembers) { this.maxMembers = maxMembers; }

    public Timestamp getCreateTime() { return createTime; }
    public void setCreateTime(Timestamp createTime) { this.createTime = createTime; }

    public User getCreator() { return creator; }
    public void setCreator(User creator) { this.creator = creator; }

    public int getMemberCount() { return memberCount; }
    public void setMemberCount(int memberCount) { this.memberCount = memberCount; }

    public List<User> getMembers() { return members; }
    public void setMembers(List<User> members) { this.members = members; }
}
