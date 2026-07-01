package com.campus.studybuddy.controller;

import com.campus.studybuddy.dao.DemandDAO;
import com.campus.studybuddy.dao.MatchRecordDAO;
import com.campus.studybuddy.dao.MatchRequestDAO;
import com.campus.studybuddy.dao.UserDAO;
import com.campus.studybuddy.model.MatchRecord;
import com.campus.studybuddy.model.MatchRequest;
import com.campus.studybuddy.model.StudyDemand;
import com.campus.studybuddy.model.User;
import com.campus.studybuddy.service.MatchingService;
import com.google.gson.Gson;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/match")
public class MatchServlet extends BaseServlet {
    private final MatchingService matchingService = new MatchingService();
    private final MatchRequestDAO matchRequestDAO = new MatchRequestDAO();
    private final MatchRecordDAO matchRecordDAO = new MatchRecordDAO();
    private final DemandDAO demandDAO = new DemandDAO();
    private final UserDAO userDAO = new UserDAO();
    private final Gson gson = new Gson();

    /** 清除敏感字段 */
    private User sanitize(User user) {
        if (user == null) return null;
        user.setPassword(null);
        return user;
    }

    public String recommend(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        List<MatchingService.MatchResult> recommendations = matchingService.getRecommendations(user, 10);

        // 清除匹配结果中的敏感字段
        for (MatchingService.MatchResult r : recommendations) {
            sanitize(r.getUser());
        }

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", recommendations);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    public String sendRequest(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String receiverIdStr = req.getParameter("receiverId");
        String demandIdStr = req.getParameter("demandId");
        String message = req.getParameter("message");

        Map<String, Object> map = new HashMap<>();

        int receiverId;
        try {
            receiverId = Integer.parseInt(receiverIdStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 不能给自己发匹配请求
        if (receiverId == user.getUserId()) {
            map.put("code", 400);
            map.put("message", "不能给自己发匹配请求");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 检查是否已经是学习搭子（已有活跃匹配记录）
        int userA = Math.min(user.getUserId(), receiverId);
        int userB = Math.max(user.getUserId(), receiverId);
        MatchRecord existingMatch = matchRecordDAO.findActiveByUsers(userA, userB);
        if (existingMatch != null) {
            map.put("code", 400);
            map.put("message", "你们已经是学习搭子了，无需重复匹配");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        // 检查是否已有 pending 请求（双向检查）
        List<MatchRequest> sent = matchRequestDAO.findSentByUserId(user.getUserId());
        for (MatchRequest r : sent) {
            if (r.getReceiverId() == receiverId && "pending".equals(r.getStatus())) {
                map.put("code", 400);
                map.put("message", "已经向该用户发送过匹配请求，请等待对方处理");
                resp.getWriter().write(gson.toJson(map));
                return null;
            }
        }
        // 也检查对方是否已向我发过请求
        List<MatchRequest> received = matchRequestDAO.findReceivedByUserId(user.getUserId());
        for (MatchRequest r : received) {
            if (r.getSenderId() == receiverId && "pending".equals(r.getStatus())) {
                map.put("code", 400);
                map.put("message", "该用户已向你发送了匹配请求，请到个人中心处理");
                resp.getWriter().write(gson.toJson(map));
                return null;
            }
        }

        // 确定关联的需求ID：优先用前端传入（需验证归属），否则取用户最新需求
        int demandId = 0;
        if (demandIdStr != null && !demandIdStr.isEmpty()) {
            try {
                int requestedId = Integer.parseInt(demandIdStr);
                // 验证需求是否属于当前用户
                StudyDemand d = demandDAO.findById(requestedId);
                if (d != null && d.getUserId() == user.getUserId()) {
                    demandId = requestedId;
                }
            } catch (NumberFormatException e) {
                // ignore, will use latest demand
            }
        }
        if (demandId == 0) {
            StudyDemand latestDemand = demandDAO.findLatestByUserId(user.getUserId());
            if (latestDemand != null) {
                demandId = latestDemand.getDemandId();
            }
        }

        if (demandId == 0) {
            map.put("code", 400);
            map.put("message", "请先发布一条学习需求再发起匹配");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        MatchRequest request = new MatchRequest();
        request.setSenderId(user.getUserId());
        request.setReceiverId(receiverId);
        request.setDemandId(demandId);
        request.setMessage(message != null ? message : "");
        request.setStatus("pending");

        int requestId = matchRequestDAO.insert(request);

        if (requestId > 0) {
            map.put("code", 200);
            map.put("message", "请求已发送");
            map.put("data", requestId);
        } else {
            map.put("code", 400);
            map.put("message", "发送失败");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 接受匹配请求
     * 流程：更新请求状态 → 创建匹配记录 → 更新需求状态为 matched
     */
    public String accept(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String requestIdStr = req.getParameter("requestId");
        Map<String, Object> map = new HashMap<>();

        int requestId;
        try {
            requestId = Integer.parseInt(requestIdStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        MatchRequest matchRequest = matchRequestDAO.findById(requestId);

        if (matchRequest == null) {
            map.put("code", 404);
            map.put("message", "请求不存在");
        } else if (matchRequest.getReceiverId() != user.getUserId()) {
            map.put("code", 403);
            map.put("message", "无权操作");
        } else if (!"pending".equals(matchRequest.getStatus())) {
            map.put("code", 400);
            map.put("message", "该请求已处理");
        } else {
            // 检查是否已有活跃匹配记录
            int userA = Math.min(matchRequest.getSenderId(), matchRequest.getReceiverId());
            int userB = Math.max(matchRequest.getSenderId(), matchRequest.getReceiverId());
            MatchRecord existing = matchRecordDAO.findActiveByUsers(userA, userB);
            if (existing != null) {
                map.put("code", 400);
                map.put("message", "你们已经是学习搭子了");
            } else {
                // 1. 更新请求状态
                matchRequestDAO.updateStatus(requestId, "accepted");

                // 2. 创建匹配记录
                MatchRecord record = new MatchRecord();
                record.setUserAId(userA);
                record.setUserBId(userB);
                record.setDemandId(matchRequest.getDemandId());
                matchRecordDAO.insert(record);

                // 3. 标记双方的需求为 matched
                demandDAO.updateStatus(matchRequest.getDemandId(), "matched");
                // 也标记接收方的最新 pending 需求
                StudyDemand receiverDemand = demandDAO.findLatestByUserId(matchRequest.getReceiverId());
                if (receiverDemand != null) {
                    demandDAO.updateStatus(receiverDemand.getDemandId(), "matched");
                }

                // 4. 拒绝其他 pending 请求（同一对用户之间的）
                List<MatchRequest> otherSent = matchRequestDAO.findSentByUserId(matchRequest.getSenderId());
                for (MatchRequest r : otherSent) {
                    if (r.getReceiverId() == matchRequest.getReceiverId() && r.getRequestId() != requestId && "pending".equals(r.getStatus())) {
                        matchRequestDAO.updateStatus(r.getRequestId(), "rejected");
                    }
                }

                map.put("code", 200);
                map.put("message", "已接受匹配");
            }
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 拒绝匹配请求
     */
    public String reject(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        String requestIdStr = req.getParameter("requestId");
        Map<String, Object> map = new HashMap<>();

        int requestId;
        try {
            requestId = Integer.parseInt(requestIdStr);
        } catch (NumberFormatException e) {
            map.put("code", 400);
            map.put("message", "参数错误");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        MatchRequest matchRequest = matchRequestDAO.findById(requestId);

        if (matchRequest == null) {
            map.put("code", 404);
            map.put("message", "请求不存在");
        } else if (matchRequest.getReceiverId() != user.getUserId()) {
            map.put("code", 403);
            map.put("message", "无权操作");
        } else if (!"pending".equals(matchRequest.getStatus())) {
            map.put("code", 400);
            map.put("message", "该请求已处理");
        } else {
            matchRequestDAO.updateStatus(requestId, "rejected");
            map.put("code", 200);
            map.put("message", "已拒绝");
        }

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    /**
     * 获取匹配请求列表（批量查询用户，解决 N+1）
     */
    public String myRequests(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            Map<String, Object> map = new HashMap<>();
            map.put("code", 401);
            map.put("message", "请先登录");
            resp.getWriter().write(gson.toJson(map));
            return null;
        }

        List<MatchRequest> sentRaw = matchRequestDAO.findSentByUserId(user.getUserId());
        List<MatchRequest> receivedRaw = matchRequestDAO.findReceivedByUserId(user.getUserId());

        // 收集所有需要查询的用户 ID（批量查询，解决 N+1）
        List<Integer> allUserIds = new ArrayList<>();
        for (MatchRequest r : sentRaw) {
            if (!allUserIds.contains(r.getReceiverId())) allUserIds.add(r.getReceiverId());
        }
        for (MatchRequest r : receivedRaw) {
            if (!allUserIds.contains(r.getSenderId())) allUserIds.add(r.getSenderId());
        }
        Map<Integer, User> userMap = userDAO.findByIds(allUserIds);

        // 填充发送者/接收者信息
        List<Map<String, Object>> sent = new ArrayList<>();
        for (MatchRequest r : sentRaw) {
            Map<String, Object> item = requestToMap(r);
            User receiver = userMap.get(r.getReceiverId());
            item.put("receiverName", receiver != null ? receiver.getName() : "未知");
            item.put("receiverDept", receiver != null ? receiver.getDepartment() : "");
            sent.add(item);
        }

        List<Map<String, Object>> received = new ArrayList<>();
        for (MatchRequest r : receivedRaw) {
            Map<String, Object> item = requestToMap(r);
            User sender = userMap.get(r.getSenderId());
            item.put("senderName", sender != null ? sender.getName() : "未知");
            item.put("senderDept", sender != null ? sender.getDepartment() : "");
            received.add(item);
        }

        Map<String, Object> result = new HashMap<>();
        result.put("sent", sent);
        result.put("received", received);

        Map<String, Object> map = new HashMap<>();
        map.put("code", 200);
        map.put("message", "获取成功");
        map.put("data", result);

        resp.getWriter().write(gson.toJson(map));
        return null;
    }

    private Map<String, Object> requestToMap(MatchRequest r) {
        Map<String, Object> item = new HashMap<>();
        item.put("requestId", r.getRequestId());
        item.put("senderId", r.getSenderId());
        item.put("receiverId", r.getReceiverId());
        item.put("demandId", r.getDemandId());
        item.put("message", r.getMessage());
        item.put("status", r.getStatus());
        item.put("createTime", r.getCreateTime());
        return item;
    }
}
