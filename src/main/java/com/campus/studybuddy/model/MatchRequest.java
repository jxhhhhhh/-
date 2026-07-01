package com.campus.studybuddy.model;

import java.sql.Timestamp;

/**
 * 匹配请求实体类
 */
public class MatchRequest {
    private int requestId;
    private int senderId;
    private int receiverId;
    private int demandId;
    private String message;
    private String status;
    private Timestamp createTime;
    
    // 关联对象
    private User sender;
    private User receiver;
    private StudyDemand demand;

    public MatchRequest() {}

    public int getRequestId() {
        return requestId;
    }

    public void setRequestId(int requestId) {
        this.requestId = requestId;
    }

    public int getSenderId() {
        return senderId;
    }

    public void setSenderId(int senderId) {
        this.senderId = senderId;
    }

    public int getReceiverId() {
        return receiverId;
    }

    public void setReceiverId(int receiverId) {
        this.receiverId = receiverId;
    }

    public int getDemandId() {
        return demandId;
    }

    public void setDemandId(int demandId) {
        this.demandId = demandId;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getCreateTime() {
        return createTime;
    }

    public void setCreateTime(Timestamp createTime) {
        this.createTime = createTime;
    }

    public User getSender() {
        return sender;
    }

    public void setSender(User sender) {
        this.sender = sender;
    }

    public User getReceiver() {
        return receiver;
    }

    public void setReceiver(User receiver) {
        this.receiver = receiver;
    }

    public StudyDemand getDemand() {
        return demand;
    }

    public void setDemand(StudyDemand demand) {
        this.demand = demand;
    }
}
